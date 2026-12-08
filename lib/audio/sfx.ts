'use client'

/**
 * Efek suara game yang disintesis dengan Web Audio API: tanpa file aset,
 * ringan, dan bekerja offline. Nada dibuat lembut dan tenang (spesifikasi
 * E-Modul bagian O.4: audio tenang, tanpa efek menakutkan).
 */

export type SfxName =
  | 'tap' | 'select' | 'pop' | 'correct' | 'tryAgain' | 'star' | 'win'
  | 'step' | 'bump' | 'whoosh' | 'splash' | 'stamp' | 'drop' | 'open'

type Wave = OscillatorType

class SfxEngine {
  private ctx: AudioContext | null = null
  private master: GainNode | null = null
  private noiseBuffer: AudioBuffer | null = null
  enabled = true

  private ensure(): AudioContext | null {
    if (typeof window === 'undefined') return null
    if (this.ctx) return this.ctx
    const AC: typeof AudioContext | undefined =
      window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext
    if (!AC) return null
    try {
      this.ctx = new AC()
      this.master = this.ctx.createGain()
      this.master.gain.value = 0.55
      this.master.connect(this.ctx.destination)
    } catch {
      this.ctx = null
    }
    return this.ctx
  }

  /** Panggil dari gestur pengguna (mis. tombol Mainkan) agar audio diizinkan browser. */
  unlock() {
    const ctx = this.ensure()
    if (ctx && ctx.state === 'suspended') ctx.resume().catch(() => undefined)
  }

  private tone(freq: number, start: number, dur: number, opts: { type?: Wave; gain?: number; slideTo?: number } = {}) {
    const ctx = this.ctx!
    const osc = ctx.createOscillator()
    const g = ctx.createGain()
    osc.type = opts.type ?? 'sine'
    osc.frequency.setValueAtTime(freq, start)
    if (opts.slideTo) osc.frequency.exponentialRampToValueAtTime(opts.slideTo, start + dur)
    const peak = opts.gain ?? 0.25
    g.gain.setValueAtTime(0.0001, start)
    g.gain.exponentialRampToValueAtTime(peak, start + 0.012)
    g.gain.exponentialRampToValueAtTime(0.0001, start + dur)
    osc.connect(g).connect(this.master!)
    osc.start(start)
    osc.stop(start + dur + 0.05)
  }

  private noise(start: number, dur: number, opts: { from: number; to: number; gain?: number; type?: BiquadFilterType }) {
    const ctx = this.ctx!
    if (!this.noiseBuffer) {
      const buffer = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate)
      const data = buffer.getChannelData(0)
      for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1
      this.noiseBuffer = buffer
    }
    const src = ctx.createBufferSource()
    src.buffer = this.noiseBuffer
    const filter = ctx.createBiquadFilter()
    filter.type = opts.type ?? 'bandpass'
    filter.Q.value = 1.2
    filter.frequency.setValueAtTime(opts.from, start)
    filter.frequency.exponentialRampToValueAtTime(opts.to, start + dur)
    const g = ctx.createGain()
    g.gain.setValueAtTime(0.0001, start)
    g.gain.exponentialRampToValueAtTime(opts.gain ?? 0.2, start + 0.03)
    g.gain.exponentialRampToValueAtTime(0.0001, start + dur)
    src.connect(filter).connect(g).connect(this.master!)
    src.start(start)
    src.stop(start + dur + 0.05)
  }

  play(name: SfxName) {
    if (!this.enabled) return
    const ctx = this.ensure()
    if (!ctx) return
    if (ctx.state === 'suspended') ctx.resume().catch(() => undefined)
    const t = ctx.currentTime + 0.01
    switch (name) {
      case 'tap':
        this.tone(700, t, 0.07, { type: 'triangle', gain: 0.12 })
        break
      case 'select':
        this.tone(520, t, 0.1, { type: 'triangle', gain: 0.14, slideTo: 820 })
        break
      case 'pop':
        this.tone(420, t, 0.12, { gain: 0.26, slideTo: 980 })
        break
      case 'correct':
        ;[523.25, 659.25, 783.99].forEach((f, i) => this.tone(f, t + i * 0.075, 0.16, { type: 'triangle', gain: 0.18 }))
        this.tone(1046.5, t + 0.24, 0.32, { type: 'sine', gain: 0.16 })
        break
      case 'tryAgain':
        this.tone(440, t, 0.18, { gain: 0.12 })
        this.tone(392, t + 0.16, 0.24, { gain: 0.1 })
        break
      case 'star':
        ;[1318.5, 1568, 2093].forEach((f, i) => this.tone(f, t + i * 0.06, 0.22, { gain: 0.09 }))
        break
      case 'win':
        ;[392, 523.25, 659.25, 783.99].forEach((f, i) => this.tone(f, t + i * 0.12, 0.2, { type: 'triangle', gain: 0.2 }))
        this.tone(1046.5, t + 0.5, 0.6, { type: 'triangle', gain: 0.2 })
        this.tone(1318.5, t + 0.5, 0.6, { gain: 0.1 })
        break
      case 'step':
        this.tone(330, t, 0.05, { type: 'triangle', gain: 0.08 })
        break
      case 'bump':
        this.tone(140, t, 0.16, { gain: 0.3, slideTo: 80 })
        break
      case 'whoosh':
        this.noise(t, 0.35, { from: 400, to: 2400, gain: 0.12 })
        break
      case 'splash':
        this.noise(t, 0.45, { from: 1800, to: 300, gain: 0.18, type: 'lowpass' })
        break
      case 'stamp':
        this.tone(160, t, 0.12, { gain: 0.32, slideTo: 90 })
        this.noise(t, 0.08, { from: 2000, to: 800, gain: 0.08 })
        break
      case 'drop':
        this.tone(760, t, 0.14, { gain: 0.18, slideTo: 380 })
        break
      case 'open':
        this.tone(300, t, 0.2, { type: 'triangle', gain: 0.14, slideTo: 600 })
        break
    }
  }
}

export const sfx = new SfxEngine()
