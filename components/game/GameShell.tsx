'use client'

/**
 * GameShell — mesin permainan bersama untuk 9 level NusAR.
 *
 * Alur: Layar Mulai → Ronde 1..n → Layar Hasil (1–3 bintang).
 * Menyediakan HUD (jeda, judul, titik ronde, bantuan, putar ulang instruksi),
 * maskot pemandu bersuara, menu jeda, transisi ronde, pencatatan progres
 * untuk guru, dan integrasi tombol kembali Android.
 *
 * Prinsip pedagogis (E-Modul bagian O): satu instruksi per layar, narasi
 * audio + ikon, umpan balik positif tanpa "salah" yang menonjol, tanpa
 * batas waktu, level tidak dikunci, pilihan "ulangi"/"lanjut" tanpa paksaan.
 */
import Link from 'next/link'
import { useRouter } from 'next/navigation'
import { useCallback, useEffect, useMemo, useRef, useState, type CSSProperties, type ReactNode } from 'react'
import {
  ChevronLeft, ChevronRight, Home, Lightbulb, Pause, Play, RotateCcw, Star, Volume2, VolumeX, Music, LogOut,
} from 'lucide-react'
import './game.css'
import { gameFont } from './font'
import { Confetti, StarBurst } from './effects'
import type { GameTheme, MascotName, RoundApi, RoundDef, Tone } from './types'
import { getLevel, getUnit, nextLevelInUnit, levelLabel, type LevelId } from '@/lib/catalog'
import { computeStars, HINT_AFTER_MISTAKES, praiseFor, type Stars } from '@/lib/game/scoring'
import { actions, useActiveProfile, useSettings } from '@/lib/store'
import { speech } from '@/lib/audio/speech'
import { sfx, type SfxName } from '@/lib/audio/sfx'
import { haptics } from '@/lib/haptics'
import { useBackHandler } from '@/lib/back'
import { useTimers } from '@/lib/hooks'

export interface GameShellProps {
  levelId: LevelId
  mascot: MascotName
  theme: GameTheme
  /** Cerita pembuka yang dibacakan di layar mulai. */
  intro: string
  /** Latar dunia permainan (dekorasi, tidak interaktif). */
  scenery?: ReactNode
  /** Ilustrasi di kartu layar mulai. */
  cover?: ReactNode
  /** Dipanggil setiap permainan dimulai → soal diacak ulang. */
  createRounds: () => RoundDef[]
}

type Phase = 'start' | 'play' | 'result'

const PRAISE = ['Hebat!', 'Pintar!', 'Bagus sekali!', 'Keren!', 'Mantap!']
const GENTLE = ['Hampir! Ayo coba lagi.', 'Coba lagi, kamu pasti bisa!', 'Yuk, lihat lagi pelan-pelan.', 'Tidak apa-apa, ayo coba lagi!']
const ROUND_DONE = ['Hebat! Ronde selesai!', 'Pintar sekali!', 'Kamu berhasil!']
const pick = <T,>(list: T[]) => list[Math.floor(Math.random() * list.length)]

const MASCOT_SRC: Record<MascotName, { src: string; name: string }> = {
  cak: { src: '/game/cak.webp', name: 'Cak' },
  ning: { src: '/game/ning.webp', name: 'Ning' },
}

export default function GameShell({ levelId, mascot, theme, intro, scenery, cover, createRounds }: GameShellProps) {
  const level = getLevel(levelId)
  const unit = getUnit(level.unit)
  const next = nextLevelInUnit(levelId)
  const router = useRouter()
  const profile = useActiveProfile()
  const settings = useSettings()
  const timers = useTimers()
  const record = profile.levels[levelId]

  const [phase, setPhase] = useState<Phase>('start')
  const [rounds, setRounds] = useState<RoundDef[]>([])
  const [roundIndex, setRoundIndex] = useState(0)
  const [playKey, setPlayKey] = useState(0)
  const [paused, setPaused] = useState(false)
  const [hint, setHint] = useState(false)
  const [bubble, setBubble] = useState<{ text: string; tone: Tone; key: number }>({ text: intro, tone: 'info', key: 0 })
  const [speaking, setSpeaking] = useState(false)
  const [cheer, setCheer] = useState(0)
  const [banner, setBanner] = useState<{ text: string; key: number } | null>(null)
  const [stars, setStars] = useState<Stars>(1)

  // State yang dibaca callback async → disimpan di ref agar tidak basi.
  const stats = useRef({ mistakes: 0, hints: 0, roundMistakes: 0, roundHint: false, roundDone: false, startedAt: 0 })
  const roundsRef = useRef<RoundDef[]>([])
  const roundIndexRef = useRef(0)
  const pausedRef = useRef(false)
  const pendingRef = useRef<(() => void) | null>(null)
  const tokenRef = useRef(0)
  const instructionRef = useRef(intro)
  const bubbleKey = useRef(0)

  useEffect(() => speech.onSpeakingChange(setSpeaking), [])
  useEffect(() => () => speech.stop(), [])

  // Bacakan cerita pembuka bila browser sudah mengizinkan audio (navigasi dari menu).
  useEffect(() => {
    const activation = (navigator as Navigator & { userActivation?: { hasBeenActive: boolean } }).userActivation
    if (!activation || activation.hasBeenActive) {
      const id = window.setTimeout(() => void speech.speak(intro), 450)
      return () => window.clearTimeout(id)
    }
  }, [intro])

  const runWhenActive = useCallback((fn: () => void) => {
    if (pausedRef.current) pendingRef.current = fn
    else fn()
  }, [])

  // ---------------- API untuk ronde (stabil; hanya `hint` yang berubah) ----------------
  const core = useMemo(() => {
    const say = (text: string, tone: Tone = 'info') => {
      bubbleKey.current += 1
      setBubble({ text, tone, key: bubbleKey.current })
      return speech.speak(text)
    }
    const playSfx = (name: SfxName) => sfx.play(name)
    const tap = () => {
      sfx.play('tap')
      haptics.tap()
    }
    const instruct = (text: string) => {
      instructionRef.current = text
      return say(text, 'info')
    }
    const good = (text?: string) => {
      sfx.play('correct')
      haptics.tap()
      setCheer((c) => c + 1)
      return say(text ?? pick(PRAISE), 'good')
    }
    const activateHint = () => {
      if (!stats.current.roundHint) {
        stats.current.roundHint = true
        stats.current.hints += 1
      }
      setHint(true)
    }
    const mistake = (text?: string) => {
      const s = stats.current
      if (s.roundDone) return
      s.mistakes += 1
      s.roundMistakes += 1
      sfx.play('tryAgain')
      haptics.soft()
      if (s.roundMistakes >= HINT_AFTER_MISTAKES && !s.roundHint) {
        activateHint()
        void say(text ? `${text} Lihat yang bersinar kuning, ya!` : 'Ayo lihat yang bersinar kuning, ya!', 'gentle')
      } else {
        void say(text ?? pick(GENTLE), 'gentle')
      }
    }
    const finish = () => {
      const s = stats.current
      const earned = computeStars({ mistakes: s.mistakes, hints: s.hints })
      const lvl = getLevel(levelId)
      actions.levelCompleted(
        levelId,
        { stars: earned, mistakes: s.mistakes, hints: s.hints, durationMs: Date.now() - s.startedAt },
        `${levelLabel(lvl)} — ${earned} bintang`,
      )
      setStars(earned)
      setPhase('result')
      sfx.play('win')
      haptics.success()
      void say(`${praiseFor(earned)} Kamu mendapat ${earned} bintang.`, 'good')
    }
    const complete = (text?: string) => {
      const s = stats.current
      if (s.roundDone) return
      s.roundDone = true
      const token = tokenRef.current
      sfx.play('star')
      haptics.success()
      setCheer((c) => c + 1)
      const isLast = roundIndexRef.current >= roundsRef.current.length - 1
      setBanner({ text: isLast ? 'Semua ronde selesai!' : `Ronde ${roundIndexRef.current + 1} selesai!`, key: Date.now() })
      const spoken = say(text ?? pick(ROUND_DONE), 'good')
      const minDelay = new Promise<void>((r) => timers.after(1500, r))
      void Promise.all([spoken, minDelay]).then(() => {
        if (token !== tokenRef.current) return
        runWhenActive(() => {
          if (token !== tokenRef.current) return
          setBanner(null)
          if (isLast) {
            finish()
            return
          }
          s.roundDone = false
          s.roundMistakes = 0
          s.roundHint = false
          setHint(false)
          roundIndexRef.current += 1
          setRoundIndex(roundIndexRef.current)
        })
      })
    }
    return { say, instruct, good, mistake, complete, activateHint, sfx: playSfx, tap }
  }, [levelId, runWhenActive, timers])

  // ---------------- Kontrol permainan ----------------
  const startGame = useCallback(() => {
    sfx.unlock()
    sfx.play('select')
    haptics.tap()
    speech.stop()
    tokenRef.current += 1
    const fresh = createRounds()
    roundsRef.current = fresh
    roundIndexRef.current = 0
    stats.current = { mistakes: 0, hints: 0, roundMistakes: 0, roundHint: false, roundDone: false, startedAt: Date.now() }
    pendingRef.current = null
    pausedRef.current = false
    setRounds(fresh)
    setRoundIndex(0)
    setHint(false)
    setBanner(null)
    setPaused(false)
    setPlayKey((k) => k + 1)
    setPhase('play')
    actions.levelStarted(levelId)
  }, [createRounds, levelId])

  const openPause = useCallback(() => {
    speech.stop()
    sfx.play('open')
    pausedRef.current = true
    setPaused(true)
  }, [])

  const resume = useCallback(() => {
    sfx.play('tap')
    pausedRef.current = false
    setPaused(false)
    const pending = pendingRef.current
    pendingRef.current = null
    if (pending) pending()
    else void speech.speak(instructionRef.current)
  }, [])

  const replayInstruction = useCallback(() => {
    sfx.play('tap')
    const text = phase === 'start' ? intro : phase === 'result' ? bubble.text : instructionRef.current
    void core.say(text, phase === 'result' ? 'good' : 'info')
  }, [core, intro, phase, bubble.text])

  const askHint = useCallback(() => {
    if (stats.current.roundDone) return
    sfx.play('select')
    core.activateHint()
    void core.say('Ini bantuannya. Lihat yang bersinar kuning, ya!', 'info')
  }, [core])

  const exitToHub = useCallback(() => {
    speech.stop()
    router.push(unit.hub)
  }, [router, unit.hub])

  useBackHandler(() => {
    if (phase !== 'play') return false
    if (pausedRef.current) resume()
    else openPause()
    return true
  })

  const mascotInfo = MASCOT_SRC[mascot]
  const rootStyle = {
    '--g-accent': theme.accent,
    '--g-accent-dark': theme.accentDark,
    '--g-ink': theme.ink,
    background: theme.background,
  } as CSSProperties

  const currentRound = phase === 'play' ? rounds[roundIndex] : undefined

  return (
    <div className={`game-root ${gameFont.variable}`} style={rootStyle}>
      <div className="game-scenery">{scenery}</div>

      {/* ---------------- HUD ---------------- */}
      <header className="game-hud flex items-center gap-2 px-3 pt-3 sm:gap-3 sm:px-5">
        {phase === 'play' ? (
          <button type="button" className="g-icon-btn" onClick={openPause} aria-label="Jeda permainan">
            <Pause className="h-6 w-6" strokeWidth={3} />
          </button>
        ) : (
          <Link href={unit.hub} className="g-icon-btn" aria-label="Kembali ke menu unit" onClick={() => speech.stop()}>
            <ChevronLeft className="h-7 w-7" strokeWidth={3} />
          </Link>
        )}

        <div className="flex min-w-0 flex-1 justify-center">
          <div className="flex min-w-0 max-w-full items-center gap-3 rounded-full bg-white/90 px-4 py-1.5 shadow-[0_4px_0_rgba(0,0,0,0.08)] backdrop-blur">
            <div className="min-w-0 leading-tight">
              <p className="truncate text-[11px] font-bold uppercase tracking-wider opacity-60">
                Unit {level.unit} · Level {level.number}
              </p>
              <p className="truncate text-sm font-extrabold sm:text-base">{level.game}</p>
            </div>
            {phase === 'play' && rounds.length > 0 && (
              <div className="flex shrink-0 items-center gap-1.5" aria-label={`Ronde ${roundIndex + 1} dari ${rounds.length}`}>
                {rounds.map((r, i) => (
                  <span
                    key={r.id}
                    className={`grid h-6 w-6 place-items-center rounded-full border-2 transition-all ${
                      i < roundIndex || (i === roundIndex && banner)
                        ? 'border-[#f5b50a] bg-[#ffd640]'
                        : i === roundIndex
                          ? 'border-[var(--g-accent)] bg-white scale-110'
                          : 'border-slate-300 bg-slate-100'
                    }`}
                  >
                    {i < roundIndex || (i === roundIndex && banner) ? (
                      <Star className="h-3.5 w-3.5 fill-white text-white" />
                    ) : (
                      <span className="text-[11px] font-extrabold opacity-70">{i + 1}</span>
                    )}
                  </span>
                ))}
              </div>
            )}
          </div>
        </div>

        {phase === 'play' && (
          <button
            type="button"
            className={`g-icon-btn ${hint ? 'bg-[#fff4c2]' : ''}`}
            onClick={askHint}
            aria-label="Minta bantuan"
          >
            <Lightbulb className={`h-6 w-6 ${hint ? 'fill-[#ffd640] text-[#c48600]' : ''}`} strokeWidth={2.6} />
          </button>
        )}
        {phase !== 'play' && (
          <button type="button" className="g-icon-btn" onClick={replayInstruction} aria-label="Dengarkan lagi">
            <Volume2 className={`h-6 w-6 ${speaking ? 'text-[var(--g-accent)]' : ''}`} strokeWidth={2.6} />
          </button>
        )}
      </header>

      {/* ---------------- Panggung ---------------- */}
      <main className="game-stage">
        {phase === 'play' && currentRound && (
          <RoundHost key={`${playKey}-${roundIndex}`} round={currentRound} core={core} hint={hint} />
        )}
        {banner && (
          <div key={banner.key} className="g-banner">
            <div className="relative flex items-center gap-2 rounded-full bg-[#ffd640] px-6 py-3 text-lg font-extrabold text-[#5b3b00] shadow-[0_6px_0_#c48600]">
              <Star className="h-6 w-6 fill-white text-white" />
              {banner.text}
              <StarBurst />
            </div>
          </div>
        )}
      </main>

      {/* ---------------- Maskot pemandu ---------------- */}
      {phase === 'play' && (
        <footer className="game-dock g-dock flex items-end gap-2 px-3 pb-3 sm:px-5">
          <MascotAvatar src={mascotInfo.src} name={mascotInfo.name} speaking={speaking} cheer={cheer} />
          <SpeechBubble text={bubble.text} tone={bubble.tone} bubbleKey={bubble.key} speaking={speaking} onReplay={replayInstruction} />
        </footer>
      )}

      {phase === 'start' && (
        <StartScreen
          title={level.game}
          subtitle={`${level.title} · ${level.place}`}
          badge={`Unit ${level.unit} · Level ${level.number}`}
          intro={intro}
          cover={cover}
          bestStars={record?.bestStars ?? 0}
          plays={record?.completions ?? 0}
          mascot={mascotInfo}
          speaking={speaking}
          onPlay={startGame}
          onListen={replayInstruction}
        />
      )}

      {phase === 'result' && (
        <ResultScreen
          stars={stars}
          best={Math.max(stars, record?.bestStars ?? 0)}
          mascot={mascotInfo}
          nextLabel={next ? `Lanjut ke Level ${next.number}` : 'Selesai Unit'}
          onReplay={startGame}
          onNext={() => {
            speech.stop()
            router.push(next ? next.path : unit.hub)
          }}
          onMenu={exitToHub}
        />
      )}

      {paused && phase === 'play' && (
        <PauseMenu
          voice={settings.voice}
          sound={settings.sfx}
          onResume={resume}
          onRestart={startGame}
          onExit={exitToHub}
          onToggleVoice={() => actions.updateSettings({ voice: !settings.voice })}
          onToggleSound={() => actions.updateSettings({ sfx: !settings.sfx })}
        />
      )}
    </div>
  )
}

// ======================================================================
// Komponen pendukung
// ======================================================================

function RoundHost({ round, core, hint }: { round: RoundDef; core: Omit<RoundApi, 'hint' | 'after'> & { activateHint: () => void }; hint: boolean }) {
  const timers = useTimers()
  const api = useMemo<RoundApi>(
    () => ({
      say: core.say,
      instruct: core.instruct,
      good: core.good,
      mistake: core.mistake,
      complete: core.complete,
      sfx: core.sfx,
      tap: core.tap,
      hint,
      after: (ms, fn) => void timers.after(ms, fn),
    }),
    [core, hint, timers],
  )
  return <div className="g-round anim-fade-up flex min-h-0 w-full flex-1 overflow-y-auto overflow-x-hidden">{round.render(api)}</div>
}

function MascotAvatar({ src, name, speaking, cheer }: { src: string; name: string; speaking: boolean; cheer: number }) {
  return (
    <div className="g-dock-mascot relative shrink-0">
      <div key={cheer} className={cheer ? 'anim-pop' : ''}>
        <div className={`overflow-hidden rounded-full border-4 border-white bg-[#fff4d6] shadow-[0_6px_0_rgba(0,0,0,0.12)] ${speaking ? 'anim-talk' : 'anim-bob'}`}>
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={src} alt={name} width={240} height={240} className="h-full w-full object-cover" />
        </div>
      </div>
      <span className="absolute -bottom-1 left-1/2 -translate-x-1/2 rounded-full bg-[var(--g-accent)] px-2 text-[11px] font-extrabold text-white shadow">
        {name}
      </span>
    </div>
  )
}

function SpeechBubble({ text, tone, bubbleKey, speaking, onReplay }: { text: string; tone: Tone; bubbleKey: number; speaking: boolean; onReplay: () => void }) {
  const toneClass =
    tone === 'good' ? 'border-[#34c26b] bg-[#f0fff4]' : tone === 'gentle' ? 'border-[#f4b63f] bg-[#fffaf0]' : 'border-white bg-white'
  return (
    <div key={bubbleKey} className={`g-bubble anim-pop-in relative mb-2 flex min-w-0 flex-1 items-center gap-2 rounded-3xl border-4 px-4 py-2.5 shadow-[0_6px_0_rgba(0,0,0,0.1)] ${toneClass}`} aria-live="polite">
      <span className={`absolute -left-2.5 bottom-4 h-5 w-5 rotate-45 border-b-4 border-l-4 border-r-0 border-t-0 ${toneClass}`} aria-hidden="true" />
      <p className="relative min-w-0 flex-1 text-base font-bold leading-snug sm:text-lg">{text}</p>
      <button type="button" onClick={onReplay} className="relative grid h-12 w-12 shrink-0 place-items-center rounded-full bg-[var(--g-accent)] text-white shadow-[0_4px_0_var(--g-accent-dark)] active:translate-y-1 active:shadow-none" aria-label="Dengarkan lagi">
        <Volume2 className={`h-6 w-6 ${speaking ? 'anim-talk' : ''}`} />
      </button>
    </div>
  )
}

function StarRow({ value, size = 'h-9 w-9', animate = false }: { value: number; size?: string; animate?: boolean }) {
  return (
    <div className="flex items-end justify-center gap-1.5">
      {[1, 2, 3].map((n) => (
        <Star
          key={n}
          className={`${size} ${n === 2 ? '-translate-y-2' : ''} ${n <= value ? 'fill-[#ffd640] text-[#e8a400]' : 'fill-slate-200 text-slate-300'}`}
          style={animate && n <= value ? { animation: `g-star-in .6s cubic-bezier(.2,.9,.3,1.4) ${0.35 + n * 0.35}s both` } : undefined}
          strokeWidth={1.6}
        />
      ))}
    </div>
  )
}

interface MascotInfo { src: string; name: string }

function StartScreen(props: {
  title: string; subtitle: string; badge: string; intro: string; cover?: ReactNode; bestStars: number; plays: number
  mascot: MascotInfo; speaking: boolean; onPlay: () => void; onListen: () => void
}) {
  return (
    <div className="absolute inset-0 z-20 flex items-center justify-center overflow-y-auto px-4 pb-4 pt-20">
      <div className="g-start-card anim-pop-in relative flex w-full max-w-3xl flex-col items-center gap-4 rounded-[2rem] border-4 border-white bg-white/95 p-5 shadow-[0_10px_0_rgba(0,0,0,0.1),0_24px_48px_rgba(0,0,0,0.18)] sm:flex-row sm:p-7">
        <div className="relative grid w-full max-w-[300px] shrink-0 place-items-center overflow-hidden rounded-[1.5rem] bg-[color-mix(in_srgb,var(--g-accent)_14%,white)] sm:w-[42%]">
          <div className="aspect-[4/3] w-full">{props.cover}</div>
        </div>
        <div className="flex w-full flex-col items-center text-center sm:items-start sm:text-left">
          <span className="rounded-full bg-[var(--g-accent)] px-3 py-1 text-xs font-extrabold uppercase tracking-wider text-white">{props.badge}</span>
          <h1 className="mt-2 text-3xl font-extrabold leading-none sm:text-4xl">{props.title}</h1>
          <p className="mt-1 text-sm font-bold opacity-70">{props.subtitle}</p>

          <div className="mt-3 flex items-start gap-2 text-left">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={props.mascot.src} alt={props.mascot.name} width={56} height={56} className={`h-14 w-14 shrink-0 rounded-full border-[3px] border-white bg-[#fff4d6] object-cover shadow ${props.speaking ? 'anim-talk' : ''}`} />
            <button type="button" onClick={props.onListen} className="flex flex-1 items-start gap-2 rounded-2xl bg-[#f4f8fb] px-3 py-2 text-left text-sm font-semibold leading-snug sm:text-base">
              <span className="flex-1">{props.intro}</span>
              <Volume2 className="mt-0.5 h-5 w-5 shrink-0 text-[var(--g-accent)]" />
            </button>
          </div>

          <div className="mt-4 flex w-full flex-wrap items-center justify-center gap-4 sm:justify-start">
            <button type="button" className="g-btn g-btn-gold px-9 text-xl" onClick={props.onPlay}>
              <Play className="h-6 w-6 fill-current" />
              {props.plays > 0 ? 'MAIN LAGI' : 'MAINKAN'}
            </button>
            {props.plays > 0 && (
              <div className="flex flex-col items-center">
                <StarRow value={props.bestStars} size="h-7 w-7" />
                <span className="text-[11px] font-bold uppercase tracking-wide opacity-60">Bintang terbaik</span>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

function ResultScreen(props: {
  stars: Stars; best: number; mascot: MascotInfo; nextLabel: string
  onReplay: () => void; onNext: () => void; onMenu: () => void
}) {
  const timers = useTimers()
  useEffect(() => {
    for (let i = 1; i <= props.stars; i++) timers.after(350 + i * 350 + 380, () => sfx.play('star'))
  }, [props.stars, timers])

  return (
    <div className="absolute inset-0 z-[60] flex items-center justify-center overflow-y-auto bg-[rgba(10,30,50,0.45)] px-4 py-6 backdrop-blur-[2px]">
      <Confetti />
      <div className="anim-pop-in relative w-full max-w-md rounded-[2rem] border-4 border-white bg-white p-6 text-center [@media(max-height:520px)]:p-4 shadow-[0_10px_0_rgba(0,0,0,0.12),0_30px_60px_rgba(0,0,0,0.3)]">
        <div className="absolute -top-12 left-1/2 -translate-x-1/2 [@media(max-height:520px)]:hidden">
          {/* eslint-disable-next-line @next/next/no-img-element */}
          <img src={props.mascot.src} alt={props.mascot.name} width={96} height={96} className="anim-bob h-24 w-24 rounded-full border-4 border-white bg-[#fff4d6] object-cover shadow-lg" />
        </div>
        <p className="mt-10 text-sm font-extrabold uppercase tracking-widest text-[var(--g-accent)] [@media(max-height:520px)]:mt-0">Level Selesai!</p>
        <h2 className="mt-1 text-3xl font-extrabold [@media(max-height:520px)]:text-2xl">{praiseFor(props.stars)}</h2>
        <div className="my-5 [@media(max-height:520px)]:my-2">
          <StarRow value={props.stars} size="h-16 w-16 [@media(max-height:520px)]:h-12 [@media(max-height:520px)]:w-12" animate />
        </div>
        {props.best > props.stars && <p className="-mt-2 mb-3 text-sm font-bold opacity-60">Bintang terbaikmu: {props.best}</p>}
        <div className="flex flex-col gap-3">
          <button type="button" className="g-btn w-full text-lg" onClick={props.onNext}>
            {props.nextLabel}
            <ChevronRight className="h-6 w-6" strokeWidth={3} />
          </button>
          <div className="grid grid-cols-2 gap-3">
            <button type="button" className="g-btn g-btn-white" onClick={props.onReplay}>
              <RotateCcw className="h-5 w-5" strokeWidth={3} />
              Ulangi
            </button>
            <button type="button" className="g-btn g-btn-white" onClick={props.onMenu}>
              <Home className="h-5 w-5" strokeWidth={3} />
              Menu
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

function PauseMenu(props: {
  voice: boolean; sound: boolean
  onResume: () => void; onRestart: () => void; onExit: () => void; onToggleVoice: () => void; onToggleSound: () => void
}) {
  return (
    <div className="absolute inset-0 z-[80] flex items-center justify-center bg-[rgba(10,30,50,0.55)] px-4 backdrop-blur-sm" role="dialog" aria-modal="true" aria-label="Menu jeda">
      <div className="anim-pop-in w-full max-w-sm rounded-[2rem] border-4 border-white bg-white p-6 text-center shadow-2xl">
        <h2 className="text-3xl font-extrabold">Istirahat dulu</h2>
        <p className="mt-1 text-sm font-bold opacity-60">Tekan Lanjutkan kalau sudah siap.</p>
        <div className="mt-5 flex flex-col gap-3">
          <button type="button" className="g-btn g-btn-gold w-full text-lg" onClick={props.onResume}>
            <Play className="h-6 w-6 fill-current" /> Lanjutkan
          </button>
          <button type="button" className="g-btn g-btn-white w-full" onClick={props.onRestart}>
            <RotateCcw className="h-5 w-5" strokeWidth={3} /> Ulangi Level
          </button>
          <div className="grid grid-cols-2 gap-3">
            <button type="button" className="g-btn g-btn-white px-3" onClick={props.onToggleVoice} aria-pressed={props.voice}>
              {props.voice ? <Volume2 className="h-5 w-5" /> : <VolumeX className="h-5 w-5" />}
              Narasi {props.voice ? 'On' : 'Off'}
            </button>
            <button type="button" className="g-btn g-btn-white px-3" onClick={props.onToggleSound} aria-pressed={props.sound}>
              <Music className={`h-5 w-5 ${props.sound ? '' : 'opacity-40'}`} />
              Efek {props.sound ? 'On' : 'Off'}
            </button>
          </div>
          <button type="button" className="g-btn g-btn-white w-full" onClick={props.onExit}>
            <LogOut className="h-5 w-5" strokeWidth={3} /> Keluar ke Menu
          </button>
        </div>
      </div>
    </div>
  )
}
