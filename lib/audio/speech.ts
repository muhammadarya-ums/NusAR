'use client'

/**
 * Layanan narasi (text-to-speech) lintas platform.
 *
 * - Android (Capacitor): plugin native @capacitor-community/text-to-speech,
 *   karena Web Speech API tidak andal di Android WebView.
 * - Browser: Web Speech API dengan suara Bahasa Indonesia bila tersedia.
 * - Tanpa TTS / suara dimatikan: menunggu perkiraan waktu baca agar alur
 *   permainan & teks balon tetap berjalan wajar.
 *
 * `speak()` selalu resolve (tidak pernah reject) dan resolve lebih cepat bila
 * disela ucapan berikutnya atau `stop()`, sehingga aman dipakai berurutan.
 */
import { Capacitor } from '@capacitor/core'
import { estimateSpeechMs } from '../game/scoring'

type Backend = 'native' | 'web' | 'none'

// Plugin dimuat malas: modul web-nya mengakses `window` saat dievaluasi (merusak prerender).
type TtsModule = typeof import('@capacitor-community/text-to-speech')
let ttsModule: Promise<TtsModule> | null = null
const loadTts = () => (ttsModule ??= import('@capacitor-community/text-to-speech'))

const EMOJI = /[\p{Extended_Pictographic}\u{FE0F}\u{200D}]/gu

function wait(ms: number) {
  return new Promise<void>((resolve) => setTimeout(resolve, ms))
}

class SpeechService {
  private enabled = true
  private slow = false
  private backend: Backend | null = null
  private voice: SpeechSynthesisVoice | null = null
  private utterance: SpeechSynthesisUtterance | null = null
  private cancelCurrent: (() => void) | null = null
  private generation = 0
  private speakingListeners = new Set<(speaking: boolean) => void>()
  speaking = false

  configure({ enabled, slow }: { enabled: boolean; slow: boolean }) {
    this.enabled = enabled
    this.slow = slow
    if (!enabled) this.stop()
  }

  get backendName(): Backend {
    return this.detect()
  }

  get hasIndonesianVoice(): boolean {
    const backend = this.detect()
    return backend === 'native' || (backend === 'web' && this.voice !== null)
  }

  onSpeakingChange(listener: (speaking: boolean) => void) {
    this.speakingListeners.add(listener)
    return () => {
      this.speakingListeners.delete(listener)
    }
  }

  private setSpeaking(value: boolean) {
    if (this.speaking === value) return
    this.speaking = value
    this.speakingListeners.forEach((l) => l(value))
  }

  private detect(): Backend {
    if (this.backend) return this.backend
    if (typeof window === 'undefined') return 'none'
    if (Capacitor.isNativePlatform() && Capacitor.isPluginAvailable('TextToSpeech')) {
      this.backend = 'native'
    } else if ('speechSynthesis' in window && typeof window.SpeechSynthesisUtterance !== 'undefined') {
      this.backend = 'web'
      this.loadWebVoices()
    } else {
      this.backend = 'none'
    }
    return this.backend
  }

  private loadWebVoices() {
    const pick = () => {
      const voices = window.speechSynthesis.getVoices()
      this.voice =
        voices.find((v) => /^id([-_]|$)/i.test(v.lang) && /google/i.test(v.name)) ??
        voices.find((v) => /^id([-_]|$)/i.test(v.lang)) ??
        null
    }
    pick()
    window.speechSynthesis.addEventListener?.('voiceschanged', pick)
  }

  private rate(multiplier = 1) {
    return (this.slow ? 0.72 : 0.9) * multiplier
  }

  async speak(text: string, opts: { rate?: number } = {}): Promise<boolean> {
    this.cancelCurrent?.()
    const gen = ++this.generation
    const clean = text.replace(EMOJI, '').replace(/\s+/g, ' ').trim()
    if (!clean) return true

    let cancel!: () => void
    const cancelled = new Promise<void>((resolve) => (cancel = resolve))
    this.cancelCurrent = cancel

    const rate = this.rate(opts.rate)
    const estimate = estimateSpeechMs(clean, rate)
    const backend = this.detect()
    this.setSpeaking(true)

    const work = (async () => {
      if (!this.enabled || backend === 'none') return wait(estimate)
      if (backend === 'native') {
        try {
          const { TextToSpeech, QueueStrategy } = await loadTts()
          await TextToSpeech.speak({
            text: clean, lang: 'id-ID', rate, pitch: 1.05, volume: 1.0,
            category: 'ambient', queueStrategy: QueueStrategy.Flush,
          })
          return
        } catch {
          // Plugin belum ter-sync / mesin TTS tidak ada → pakai Web Speech bila ada.
          this.backend = 'speechSynthesis' in window ? 'web' : 'none'
          if (this.backend === 'web') this.loadWebVoices()
          else return wait(estimate)
        }
      }
      return this.speakWeb(clean, rate, estimate)
    })()

    // Batas aman: jangan pernah menggantung bila event onend tidak terpanggil.
    await Promise.race([work, cancelled, wait(estimate * 2 + 2500)])
    const finished = gen === this.generation
    if (finished) {
      this.cancelCurrent = null
      this.setSpeaking(false)
    }
    return finished
  }

  /** Jumlah kegagalan beruntun Web Speech (tidak pernah mulai bicara). */
  private webFailures = 0

  private speakWeb(text: string, rate: number, estimate: number): Promise<void> {
    return new Promise((resolve) => {
      const synth = window.speechSynthesis
      synth.cancel()
      const u = new window.SpeechSynthesisUtterance(text)
      u.lang = 'id-ID'
      if (this.voice) u.voice = this.voice
      u.rate = rate
      u.pitch = 1.05
      let started = false
      // Sebagian perangkat punya speechSynthesis tetapi tanpa mesin suara:
      // bila tidak mulai bicara dalam 2 detik, lanjutkan dengan perkiraan waktu.
      const watchdog = window.setTimeout(() => {
        if (started) return
        this.webFailures += 1
        if (this.webFailures >= 2) this.backend = 'none'
        synth.cancel()
        window.setTimeout(resolve, Math.max(0, estimate - 2000))
      }, 2000)
      u.onstart = () => {
        started = true
        this.webFailures = 0
      }
      u.onend = () => {
        window.clearTimeout(watchdog)
        resolve()
      }
      u.onerror = () => {
        window.clearTimeout(watchdog)
        resolve()
      }
      this.utterance = u // cegah utterance dibersihkan GC sebelum selesai (bug Chrome)
      synth.speak(u)
      if (synth.paused) synth.resume()
    })
  }

  stop() {
    this.generation++
    this.cancelCurrent?.()
    this.cancelCurrent = null
    const backend = this.backend
    if (backend === 'native') loadTts().then(({ TextToSpeech }) => TextToSpeech.stop()).catch(() => undefined)
    if (backend === 'web') {
      try {
        window.speechSynthesis.cancel()
      } catch {
        /* abaikan */
      }
    }
    this.utterance = null
    this.setSpeaking(false)
  }
}

export const speech = new SpeechService()
