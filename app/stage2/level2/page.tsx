'use client'

/**
 * Unit 2 · Level 2 — "Sehari di Tugu Pahlawan" (Konsep Waktu)
 * Indikator: mengenali bagian hari & mencocokkan aktivitas dengan waktunya.
 *
 * Ronde 1  Waktu Apa?      : tebak bagian hari dari langit di Tugu Pahlawan.
 * Ronde 2  Kegiatan Sehari : seret kartu kegiatan ke waktu yang cocok.
 * Ronde 3  Urutan Hari     : susun pagi → siang → sore → malam.
 */
import { useMemo, useState } from 'react'
import { Moon, Sun, Sunrise, Sunset, type LucideIcon } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { DAY_INFO, Emo, SkyPanel, type DayPart } from '@/components/game/art'
import { ChoiceGrid, DropZone, Draggable, SequenceBoard, useDnd } from '@/components/game/mechanics'
import { HeroScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

const PARTS: DayPart[] = ['pagi', 'siang', 'sore', 'malam']
const PART_ICON: Record<DayPart, LucideIcon> = { pagi: Sunrise, siang: Sun, sore: Sunset, malam: Moon }
const PART_CLUE: Record<DayPart, string> = {
  pagi: 'Matahari baru terbit dan ayam berkokok.',
  siang: 'Matahari tinggi di atas kepala dan terasa panas.',
  sore: 'Matahari mulai terbenam, langit berwarna jingga.',
  malam: 'Langit gelap, ada bulan dan bintang.',
}
const PART_EMOJI: Record<DayPart, string> = { pagi: '🐓', siang: '🌴', sore: '🪁', malam: '🦉' }

// ---------------------------------------------------------------------------
// Ronde 1 — Waktu Apa?
// ---------------------------------------------------------------------------

function GuessRound({ api, asks }: { api: RoundApi; asks: DayPart[] }) {
  const [step, setStep] = useState(0)
  const part = asks[step]

  useMount(() => void api.instruct('Lihat langit di Tugu Pahlawan. Sekarang waktu apa?'))

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3 sm:flex-row sm:gap-6">
      <div key={step} className="anim-pop-in relative aspect-[4/3] w-[min(86vw,380px)] overflow-hidden rounded-[2rem] border-[5px] border-white shadow-[0_8px_0_rgba(0,0,0,0.12)]">
        <SkyPanel part={part}>
          <div className="absolute bottom-[6%] left-[8%] h-[22%] w-[22%]"><Emo>{PART_EMOJI[part]}</Emo></div>
        </SkyPanel>
      </div>
      <ChoiceGrid
        key={`c${step}`}
        api={api}
        options={PARTS}
        getKey={(p) => p}
        isCorrect={(p) => p === part}
        ariaLabel={(p) => DAY_INFO[p].label}
        className="grid grid-cols-2 gap-3"
        optionClassName="flex h-[84px] w-[128px] flex-col items-center justify-center gap-1 sm:h-[96px] sm:w-[140px]"
        wrongText={() => `Coba lihat lagi. ${PART_CLUE[part]}`}
        renderOption={(p) => {
          const Icon = PART_ICON[p]
          return (
            <>
              <Icon className="h-9 w-9" style={{ color: p === 'malam' ? '#4338ca' : '#f59e0b' }} strokeWidth={2.5} />
              <span className="text-lg font-extrabold">{DAY_INFO[p].label}</span>
            </>
          )
        }}
        onCorrect={(p) => {
          const sentence = `Betul, ini waktu ${p}! ${PART_CLUE[p]}`
          if (step < asks.length - 1) {
            void api.good(sentence).then(() =>
              api.after(300, () => {
                setStep(step + 1)
                void api.instruct('Sekarang waktu apa?')
              }),
            )
          } else api.complete(sentence)
        }}
      />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Kegiatan Sehari (cocokkan)
// ---------------------------------------------------------------------------

interface Activity { id: string; part: DayPart; label: string; emoji: string }
const ACTIVITIES: Activity[] = [
  { id: 'sarapan', part: 'pagi', label: 'Sarapan', emoji: '🍳' },
  { id: 'berangkat', part: 'pagi', label: 'Berangkat sekolah', emoji: '🎒' },
  { id: 'makan-siang', part: 'siang', label: 'Makan siang', emoji: '🍛' },
  { id: 'pulang', part: 'siang', label: 'Pulang sekolah', emoji: '🏫' },
  { id: 'layangan', part: 'sore', label: 'Main layang-layang', emoji: '🪁' },
  { id: 'mandi-sore', part: 'sore', label: 'Mandi sore', emoji: '🛁' },
  { id: 'tidur', part: 'malam', label: 'Tidur nyenyak', emoji: '😴' },
  { id: 'bintang', part: 'malam', label: 'Melihat bintang', emoji: '🔭' },
]

function MatchRound({ api, cards }: { api: RoundApi; cards: Activity[] }) {
  const [index, setIndex] = useState(0)
  const [placed, setPlaced] = useState<Record<DayPart, Activity[]>>({ pagi: [], siang: [], sore: [], malam: [] })
  const [bump, setBump] = useState(0)
  const card = cards[index]

  useMount(() => void api.instruct(`Kapan Cak ${cards[0].label.toLowerCase()}? Seret kartunya ke waktu yang cocok.`))

  const drop = (itemId: string, zone: string) => {
    const act = cards.find((c) => c.id === itemId)
    if (!act || act !== card) return false
    if (zone !== act.part) {
      setBump((b) => b + 1)
      api.mistake(`Hmm, ${act.label.toLowerCase()} biasanya bukan waktu ${zone}. Coba lagi!`)
      return false
    }
    setPlaced((p) => ({ ...p, [zone]: [...p[zone as DayPart], act] }))
    api.sfx('pop')
    const next = index + 1
    if (next >= cards.length) {
      api.complete('Hebat! Semua kegiatan sudah di waktu yang tepat.')
    } else {
      setIndex(next)
      void api.good(`Betul, ${act.label.toLowerCase()} waktu ${zone}.`).then((finished) => {
        if (finished) void api.instruct(`Kapan Cak ${cards[next].label.toLowerCase()}?`)
      })
    }
    return true
  }
  const dnd = useDnd(drop)

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3">
      <div className="grid w-full max-w-3xl grid-cols-4 gap-2 sm:gap-3">
        {PARTS.map((p) => (
          <DropZone key={p} dnd={dnd} id={p} label={DAY_INFO[p].label} hint={api.hint && card?.part === p} className="overflow-hidden rounded-3xl border-4 border-white shadow-[0_6px_0_rgba(0,0,0,0.1)]">
            <SkyPanel part={p} showTugu={false} className="h-[118px] w-full sm:h-[150px]">
              <span className="absolute left-1/2 top-1.5 -translate-x-1/2 rounded-full bg-white/90 px-2.5 text-sm font-extrabold">{DAY_INFO[p].label}</span>
              <div className="absolute inset-x-1 bottom-1 flex flex-wrap justify-center gap-0.5">
                {placed[p].map((a) => <span key={a.id} className="anim-pop-in h-9 w-9 rounded-xl bg-white/90 p-0.5"><Emo>{a.emoji}</Emo></span>)}
              </div>
            </SkyPanel>
          </DropZone>
        ))}
      </div>
      <div className="min-h-[150px]">
        {card && (
          <Draggable key={`${card.id}-${bump}`} dnd={dnd} id={card.id} label={card.label} className={`g-card anim-pop-in flex w-[150px] flex-col items-center p-3 ${bump ? 'anim-wobble' : ''}`}>
            <div className="h-20 w-20"><Emo>{card.emoji}</Emo></div>
            <p className="text-center text-base font-extrabold leading-tight">{card.label}</p>
          </Draggable>
        )}
      </div>
      <p className="-mt-2 text-sm font-bold opacity-60">Seret kartu, atau ketuk kartu lalu ketuk waktunya.</p>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Urutan Hari
// ---------------------------------------------------------------------------

function OrderRound({ api }: { api: RoundApi }) {
  const cards = useMemo(
    () =>
      shuffle(PARTS.map((p, i) => ({
        id: p, order: i, label: DAY_INFO[p].label,
        art: <SkyPanel part={p} showTugu={false} className="h-full w-full rounded-2xl" />,
      }))),
    [],
  )
  useMount(() => void api.instruct('Susun waktu dalam sehari. Mulai dari yang paling awal!'))
  return (
    <div className="flex w-full items-center justify-center px-2">
      <SequenceBoard api={api} cards={cards} onSolved={() => api.complete('Betul! Pagi, siang, sore, lalu malam.')} />
    </div>
  )
}

// ---------------------------------------------------------------------------

function createRounds(): RoundDef[] {
  const asks = shuffle(PARTS).slice(0, 2)
  const cards = shuffle(PARTS.map((p) => shuffle(ACTIVITIES.filter((a) => a.part === p))[0]))
  return [
    { id: 'guess', title: 'Waktu Apa?', render: (api) => <GuessRound api={api} asks={asks} /> },
    { id: 'match', title: 'Kegiatan Sehari', render: (api) => <MatchRound api={api} cards={cards} /> },
    { id: 'order', title: 'Urutan Hari', render: (api) => <OrderRound api={api} /> },
  ]
}

export default function Unit2Level2() {
  return (
    <GameShell
      levelId="u2-l2"
      mascot="ning"
      theme={THEMES.time}
      scenery={<HeroScenery />}
      cover={
        <div className="grid h-full w-full grid-cols-2 grid-rows-2 gap-1 p-2">
          {PARTS.map((p) => <SkyPanel key={p} part={p} className="h-full w-full rounded-xl" />)}
        </div>
      }
      intro="Ini Tugu Pahlawan, kebanggaan Surabaya! Langitnya berubah dari pagi sampai malam. Ayo kenali waktu dan kegiatan kita sehari-hari."
      createRounds={createRounds}
    />
  )
}
