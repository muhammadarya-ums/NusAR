'use client'

/**
 * Unit 2 · Level 3 — "Kisah Hari Pahlawan" (Mengurutkan Peristiwa)
 * Indikator: menyusun 3–4 kartu peristiwa berurutan & menceritakan ulang.
 *
 * Ronde 1  Pagi Cak       : urutkan 3 kegiatan pagi (pemanasan).
 * Ronde 2  10 November    : urutkan 4 peristiwa perjuangan Surabaya.
 * Ronde 3  Ceritakan Lagi : ketuk kartu 1→4 untuk bercerita, lalu jawab "setelah itu apa?".
 */
import { useMemo, useState } from 'react'
import { Check } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { Emo, MerahPutih, Tugu } from '@/components/game/art'
import { ChoiceGrid, SequenceBoard, type SeqCard } from '@/components/game/mechanics'
import { HeroScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

function TornFlag() {
  return (
    <svg viewBox="0 0 100 100" className="h-full w-full" aria-hidden="true">
      <rect x="8" y="58" width="84" height="38" rx="3" fill="#eadbc2" stroke="#8a6d4a" strokeWidth="2.5" />
      <path d="M4 60 L50 46 L96 60 Z" fill="#b45309" stroke="#7c2d12" strokeWidth="2" />
      {[18, 38, 58, 74].map((x) => <rect key={x} x={x} y="68" width="9" height="11" rx="1.5" fill="#93c5fd" stroke="#8a6d4a" strokeWidth="1.5" />)}
      <rect x="47" y="6" width="3.5" height="44" rx="1.5" fill="#57534e" />
      <g className="anim-flag" style={{ transformOrigin: '50px 10px' }}>
        <rect x="50.5" y="8" width="36" height="10" fill="#e11d2a" />
        <rect x="50.5" y="18" width="36" height="10" fill="#fff" stroke="#e5e7eb" strokeWidth=".8" />
      </g>
      <path d="M62 36 L92 31 L94 38 L90 37 L88 41 L84 38 L80 42 L76 39 L72 43 L68 40 L64 43 Z" fill="#1d4ed8" transform="rotate(14 78 38)" />
    </svg>
  )
}

function Speech() {
  return (
    <div className="relative h-full w-full">
      <Emo>🎙️</Emo>
      <span className="absolute right-0 top-0 rounded-full bg-[#e11d2a] px-1.5 text-[10px] font-extrabold text-white">MERDEKA!</span>
    </div>
  )
}

function Battle() {
  return (
    <div className="relative h-full w-full">
      <div className="absolute inset-[4%]"><MerahPutih /></div>
      <div className="absolute bottom-0 right-0 h-[48%] w-[48%]"><Emo>✊</Emo></div>
    </div>
  )
}

const HISTORY: { id: string; label: string; story: string; art: React.ReactNode }[] = [
  { id: 'yamato', label: 'Bendera dirobek', story: 'Arek-arek Suroboyo merobek warna biru bendera Belanda di Hotel Yamato, sehingga menjadi Merah Putih.', art: <TornFlag /> },
  { id: 'tomo', label: 'Bung Tomo berpidato', story: 'Bung Tomo berpidato lewat radio dan membakar semangat arek-arek Suroboyo.', art: <Speech /> },
  { id: 'perang', label: '10 November berjuang', story: 'Pada tanggal sepuluh November, rakyat Surabaya berjuang dengan gagah berani.', art: <Battle /> },
  { id: 'tugu', label: 'Tugu Pahlawan dibangun', story: 'Tugu Pahlawan dibangun untuk mengenang jasa para pahlawan.', art: <div className="mx-auto h-full w-[42%]"><Tugu /></div> },
]

const ROUTINE: { id: string; label: string; emoji: string }[] = [
  { id: 'bangun', label: 'Bangun tidur', emoji: '⏰' },
  { id: 'mandi', label: 'Mandi', emoji: '🚿' },
  { id: 'berangkat', label: 'Berangkat sekolah', emoji: '🎒' },
]

function RoutineRound({ api }: { api: RoundApi }) {
  const cards = useMemo<SeqCard[]>(() => shuffle(ROUTINE.map((r, i) => ({ id: r.id, order: i, label: r.label, art: <Emo>{r.emoji}</Emo> }))), [])
  useMount(() => void api.instruct('Ayo pemanasan! Susun kegiatan pagi Cak. Apa yang Cak lakukan pertama kali?'))
  return (
    <div className="flex w-full items-center justify-center px-2">
      <SequenceBoard api={api} cards={cards} onSolved={() => api.complete('Betul! Bangun tidur, mandi, lalu berangkat sekolah.')} />
    </div>
  )
}

function HistoryRound({ api }: { api: RoundApi }) {
  const cards = useMemo<SeqCard[]>(() => shuffle(HISTORY.map((h, i) => ({ id: h.id, order: i, label: h.label, art: h.art }))), [])
  useMount(() => void api.instruct('Sekarang kisah Hari Pahlawan di Surabaya. Susun kartunya dari peristiwa yang terjadi paling awal!'))
  return (
    <div className="flex w-full items-center justify-center px-2">
      <SequenceBoard api={api} cards={cards} onSolved={() => api.complete('Hebat! Kamu sudah menyusun kisah Hari Pahlawan dengan urut.')} />
    </div>
  )
}

function RetellRound({ api, askAfter }: { api: RoundApi; askAfter: number }) {
  const [told, setTold] = useState(0)
  const [asking, setAsking] = useState(false)
  const question = `Apa yang terjadi SETELAH ${HISTORY[askAfter].label.toLowerCase()}?`

  useMount(() => void api.instruct('Ayo ceritakan lagi! Ketuk kartu nomor satu sampai empat, berurutan.'))

  const ask = () => {
    setAsking(true)
    void api.instruct(question)
  }

  const tell = async (i: number) => {
    if (asking) return
    // Semua kartu sudah diceritakan (mis. narasi terakhir disela ketukan lain):
    // langsung lanjut ke pertanyaan agar ronde tidak macet.
    if (told === HISTORY.length) {
      ask()
      return
    }
    if (i < told) {
      void api.say(HISTORY[i].story)
      return
    }
    if (i > told) {
      void api.say(`Mulai dari kartu nomor ${told + 1} dulu, ya.`, 'gentle')
      return
    }
    api.sfx('pop')
    setTold(i + 1)
    await api.say(HISTORY[i].story, 'good')
    if (i === HISTORY.length - 1) ask()
  }

  const options = useMemo(() => shuffle(HISTORY.filter((_, i) => i !== askAfter)), [askAfter])

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3">
      {!asking ? (
        <div className="flex flex-wrap items-stretch justify-center gap-2 sm:gap-3">
          {HISTORY.map((h, i) => (
            <button
              key={h.id}
              type="button"
              onClick={() => void tell(i)}
              className={`g-card flex w-[150px] flex-col items-center p-2 text-center sm:w-[170px] ${i < told ? 'is-correct' : ''} ${api.hint && i === told ? 'hint-ring hint-glow' : ''}`}
            >
              <span className={`grid h-8 w-8 place-items-center rounded-full font-extrabold text-white ${i < told ? 'bg-[#34c26b]' : 'bg-[var(--g-accent)]'}`}>
                {i < told ? <Check className="h-5 w-5" strokeWidth={4} /> : i + 1}
              </span>
              <div className="my-1 h-20 w-20">{h.art}</div>
              <p className="text-sm font-extrabold leading-tight">{h.label}</p>
            </button>
          ))}
        </div>
      ) : (
        <>
          <div className="rounded-full bg-white/90 px-5 py-2 text-center text-lg font-extrabold shadow">{question}</div>
          <ChoiceGrid
            api={api}
            options={options}
            getKey={(h) => h.id}
            isCorrect={(h) => h.id === HISTORY[askAfter + 1].id}
            ariaLabel={(h) => h.label}
            className="flex flex-wrap justify-center gap-3"
            optionClassName="flex w-[150px] flex-col items-center p-2"
            renderOption={(h) => (
              <>
                <div className="h-20 w-20">{h.art}</div>
                <p className="mt-1 text-sm font-extrabold leading-tight">{h.label}</p>
              </>
            )}
            onCorrect={(h) => api.complete(`Betul! Setelah ${HISTORY[askAfter].label.toLowerCase()}, ${h.label.toLowerCase()}.`)}
          />
        </>
      )}
    </div>
  )
}

function createRounds(): RoundDef[] {
  const askAfter = Math.floor(Math.random() * (HISTORY.length - 1))
  return [
    { id: 'routine', title: 'Pagi Cak', render: (api) => <RoutineRound api={api} /> },
    { id: 'history', title: '10 November', render: (api) => <HistoryRound api={api} /> },
    { id: 'retell', title: 'Ceritakan Lagi', render: (api) => <RetellRound api={api} askAfter={askAfter} /> },
  ]
}

export default function Unit2Level3() {
  return (
    <GameShell
      levelId="u2-l3"
      mascot="cak"
      theme={THEMES.hero}
      scenery={<HeroScenery />}
      cover={
        <div className="grid h-full w-full grid-cols-[1fr_auto] items-end gap-2 p-4">
          <div className="h-[80%]"><MerahPutih /></div>
          <div className="h-full w-16"><Tugu /></div>
        </div>
      }
      intro="Surabaya disebut Kota Pahlawan. Setiap tanggal sepuluh November kita memperingati Hari Pahlawan. Ayo susun kisahnya dengan urut!"
      createRounds={createRounds}
    />
  )
}
