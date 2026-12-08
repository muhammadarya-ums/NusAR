"""Bangun efek suara NusAR (WAV) dengan resep yang sama seperti versi web
(lib/audio/sfx.ts, Web Audio API). Jalankan: python tool/gen_sfx.py

Hasil: assets/sfx/<nama>.wav (mono, 44.1 kHz, 16-bit).
"""
import math
import os
import random
import struct
import wave

RATE = 44100
MASTER = 0.55
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sfx')


def osc(kind, phase):
    p = phase % 1.0
    if kind == 'sine':
        return math.sin(2 * math.pi * p)
    if kind == 'triangle':
        return 4 * abs(p - 0.5) - 1
    raise ValueError(kind)


def exp_ramp(v0, v1, t, dur):
    if dur <= 0:
        return v1
    t = min(max(t, 0.0), dur)
    return v0 * (v1 / v0) ** (t / dur)


def envelope(t, dur, peak, attack):
    """Setara gain: 0.0001 -> peak (attack) -> 0.0001 (pada dur), eksponensial."""
    if t < 0 or t > dur:
        return 0.0
    if t < attack:
        return exp_ramp(0.0001, peak, t, attack)
    return exp_ramp(peak, 0.0001, t - attack, dur - attack)


def tone(buf, freq, start, dur, kind='sine', gain=0.25, slide_to=None):
    n0 = int(start * RATE)
    n = int((dur + 0.05) * RATE)
    phase = 0.0
    for i in range(n):
        t = i / RATE
        f = exp_ramp(freq, slide_to, t, dur) if slide_to else freq
        phase += f / RATE
        idx = n0 + i
        if idx >= len(buf):
            break
        buf[idx] += osc(kind, phase) * envelope(t, dur, gain, 0.012)


def biquad(kind, f0, q):
    w0 = 2 * math.pi * f0 / RATE
    alpha = math.sin(w0) / (2 * q)
    cos = math.cos(w0)
    if kind == 'bandpass':
        b0, b1, b2 = alpha, 0.0, -alpha
    else:  # lowpass
        b0 = (1 - cos) / 2
        b1 = 1 - cos
        b2 = (1 - cos) / 2
    a0, a1, a2 = 1 + alpha, -2 * cos, 1 - alpha
    return b0 / a0, b1 / a0, b2 / a0, a1 / a0, a2 / a0


def noise(buf, start, dur, f_from, f_to, gain=0.2, kind='bandpass'):
    rnd = random.Random(7)
    n0 = int(start * RATE)
    n = int((dur + 0.05) * RATE)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(n):
        t = i / RATE
        f = exp_ramp(f_from, f_to, t, dur)
        b0, b1, b2, a1, a2 = biquad(kind, f, 1.2)
        x0 = rnd.random() * 2 - 1
        y0 = b0 * x0 + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x0, y1, y0
        idx = n0 + i
        if idx >= len(buf):
            break
        buf[idx] += y0 * envelope(t, dur, gain, 0.03)


RECIPES = {
    'tap': lambda b: tone(b, 700, 0, 0.07, 'triangle', 0.12),
    'select': lambda b: tone(b, 520, 0, 0.1, 'triangle', 0.14, 820),
    'pop': lambda b: tone(b, 420, 0, 0.12, 'sine', 0.26, 980),
    'correct': lambda b: ([tone(b, f, i * 0.075, 0.16, 'triangle', 0.18) for i, f in enumerate([523.25, 659.25, 783.99])],
                          tone(b, 1046.5, 0.24, 0.32, 'sine', 0.16)),
    'try_again': lambda b: (tone(b, 440, 0, 0.18, 'sine', 0.12), tone(b, 392, 0.16, 0.24, 'sine', 0.1)),
    'star': lambda b: [tone(b, f, i * 0.06, 0.22, 'sine', 0.09) for i, f in enumerate([1318.5, 1568, 2093])],
    'win': lambda b: ([tone(b, f, i * 0.12, 0.2, 'triangle', 0.2) for i, f in enumerate([392, 523.25, 659.25, 783.99])],
                      tone(b, 1046.5, 0.5, 0.6, 'triangle', 0.2), tone(b, 1318.5, 0.5, 0.6, 'sine', 0.1)),
    'step': lambda b: tone(b, 330, 0, 0.05, 'triangle', 0.08),
    'bump': lambda b: tone(b, 140, 0, 0.16, 'sine', 0.3, 80),
    'whoosh': lambda b: noise(b, 0, 0.35, 400, 2400, 0.12),
    'splash': lambda b: noise(b, 0, 0.45, 1800, 300, 0.18, 'lowpass'),
    'stamp': lambda b: (tone(b, 160, 0, 0.12, 'sine', 0.32, 90), noise(b, 0, 0.08, 2000, 800, 0.08)),
    'drop': lambda b: tone(b, 760, 0, 0.14, 'sine', 0.18, 380),
    'open': lambda b: tone(b, 300, 0, 0.2, 'triangle', 0.14, 600),
}


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, recipe in RECIPES.items():
        buf = [0.0] * int(1.3 * RATE)
        recipe(buf)
        last = max((i for i, v in enumerate(buf) if abs(v) > 1e-5), default=0)
        buf = buf[: last + int(0.02 * RATE)]
        frames = b''.join(struct.pack('<h', int(max(-1.0, min(1.0, v * MASTER)) * 32767)) for v in buf)
        with wave.open(os.path.join(OUT, f'{name}.wav'), 'wb') as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes(frames)
        print(f'{name:10s} {len(buf) / RATE:.2f}s')


if __name__ == '__main__':
    main()
