'use client'

/**
 * Unit 3 · Level 1 — "Siaga Gempa" (Evakuasi Virtual, Gempa & Tsunami)
 * Indikator: sikap aman saat simulasi gempa & memilih jalur ke titik kumpul.
 * Audio & animasi dibuat tenang (tanpa efek menakutkan) sesuai E-Modul O.4.
 *
 * Ronde 1  Bumi Bergoyang : pilih sikap paling aman saat gempa.
 * Ronde 2  3 Langkah Aman : susun Merunduk → Berlindung → Berpegangan.
 * Ronde 3  Ke Titik Kumpul: jalan ke bendera di bukit, menjauhi pantai.
 */
import { useCallback, useMemo, useState } from 'react'
import GameShell from '@/components/game/GameShell'
import { AssemblyFlag, Emo, House, MascotToken, Tree } from '@/components/game/art'
import { ChoiceGrid, GridMaze, SequenceBoard, type CellCheck, type Pos, type SeqCard } from '@/components/game/mechanics'
import { CoastScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

/** Anak berlindung di bawah meja sambil melindungi kepala. */
function TableShelter() {
  return (
    <svg viewBox="0 0 100 100" className="h-full w-full" aria-hidden="true">
      <rect x="8" y="34" width="84" height="9" rx="3" fill="#b7793f" stroke="#7a4a1e" strokeWidth="2.5" />
      <rect x="14" y="43" width="7" height="48" rx="2" fill="#9a6230" />
      <rect x="79" y="43" width="7" height="48" rx="2" fill="#9a6230" />
      <circle cx="50" cy="62" r="11" fill="#f2c79b" stroke="#7a4a1e" strokeWidth="2" />
      <path d="M38 58 Q50 44 62 58" fill="none" stroke="#2563eb" strokeWidth="6" strokeLinecap="round" />
      <path d="M36 90 Q38 72 50 72 Q62 72 64 90 Z" fill="#16a39b" />
    </svg>
  )
}

function Room({ shaking }: { shaking: boolean }) {
  return (
    <div className={`relative h-full w-full overflow-hidden rounded-[1.6rem] bg-[#fdf6ea] ${shaking ? 'anim-quake' : ''}`}>
      <div className="absolute left-[8%] top-[10%] h-[34%] w-[26%] rounded-lg border-[5px] border-[#8a6d4a] bg-[#bfe6ff]" />
      <div className="absolute left-[44%] top-0 h-[22%] w-[2px] bg-[#57534e]">
        <div className={`absolute -left-4 top-full h-6 w-9 rounded-b-full bg-[#ffd640] ${shaking ? 'anim-swing' : ''}`} />
      </div>
      <div className="absolute right-[8%] top-[18%] h-[50%] w-[18%] rounded-md border-4 border-[#7a4a1e] bg-[#c08a55]">
        {[0, 1, 2].map((i) => <div key={i} className="mx-1 mt-2 h-2 rounded bg-[#7a4a1e]/40" />)}
      </div>
      <div className="absolute bottom-0 left-0 right-0 h-[24%] bg-[#e2cfae]" />
      <svg viewBox="0 0 100 60" className="absolute bottom-[12%] left-[30%] h-[36%] w-[40%]" aria-hidden="true">
        <rect x="4" y="4" width="92" height="10" rx="3" fill="#b7793f" stroke="#7a4a1e" strokeWidth="2.5" />
        <rect x="10" y="14" width="8" height="44" rx="2" fill="#9a6230" />
        <rect x="82" y="14" width="8" height="44" rx="2" fill="#9a6230" />
      </svg>
      {shaking && (
        <span className="absolute right-3 top-3 rounded-full bg-[#f08a24] px-3 py-1 text-sm font-extrabold text-white">Bumi bergoyang…</span>
      )}
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 1 — Bumi Bergoyang
// ---------------------------------------------------------------------------

const CHOICES = [
  { id: 'meja', safe: true, label: 'Berlindung di bawah meja', art: <TableShelter />, why: '' },
  { id: 'jendela', safe: false, label: 'Berdiri dekat jendela kaca', art: <Emo>🪟</Emo>, why: 'Kaca jendela bisa pecah. Lebih aman berlindung di bawah meja.' },
  { id: 'lari', safe: false, label: 'Berlari sambil mendorong teman', art: <Emo>🏃</Emo>, why: 'Berlari dan mendorong bisa membuat jatuh. Tetap tenang, ya.' },
]

function QuakeRound({ api }: { api: RoundApi }) {
  const options = useMemo(() => shuffle(CHOICES), [])
  const [calm, setCalm] = useState(false)
  useMount(() => void api.instruct('Tenang ya. Bumi bergoyang, ada gempa. Apa yang paling aman kita lakukan?'))
  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <div className="aspect-[16/9] w-[min(88vw,430px)] border-[5px] border-white shadow-[0_8px_0_rgba(0,0,0,0.12)] rounded-[2rem]">
        <Room shaking={!calm} />
      </div>
      <ChoiceGrid
        api={api}
        options={options}
        getKey={(o) => o.id}
        isCorrect={(o) => o.safe}
        wrongText={(o) => o.why}
        ariaLabel={(o) => o.label}
        className="flex flex-wrap justify-center gap-2 sm:gap-3"
        optionClassName="flex w-[118px] flex-col items-center p-2 sm:w-[150px]"
        renderOption={(o) => (
          <>
            <div className="h-16 w-16 sm:h-20 sm:w-20">{o.art}</div>
            <p className="mt-1 text-center text-xs font-extrabold leading-tight sm:text-sm">{o.label}</p>
          </>
        )}
        onCorrect={() => {
          setCalm(true)
          api.complete('Betul! Berlindung di bawah meja yang kuat dan lindungi kepala.')
        }}
      />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Merunduk, Berlindung, Berpegangan
// ---------------------------------------------------------------------------

function StepsRound({ api }: { api: RoundApi }) {
  // Label kartu tidak memuat nomor urut agar jawaban tidak terbocorkan.
  const cards = useMemo<SeqCard[]>(
    () =>
      shuffle([
        { id: 'merunduk', order: 0, label: 'Merunduk', art: <Emo>🧎</Emo> },
        { id: 'berlindung', order: 1, label: 'Berlindung', art: <TableShelter /> },
        { id: 'berpegangan', order: 2, label: 'Berpegangan', art: <Emo>✊</Emo> },
      ]),
    [],
  )
  useMount(() => void api.instruct('Ada tiga langkah aman saat gempa. Susun urutannya! Apa yang kita lakukan pertama?'))
  return (
    <div className="flex w-full items-center justify-center px-2">
      <SequenceBoard api={api} cards={cards} onSolved={() => api.complete('Hebat! Merunduk, berlindung, lalu berpegangan sampai gempa berhenti.')} />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Ke Titik Kumpul
// ---------------------------------------------------------------------------

// '.' jalan · '^' bukit · '~' laut (bahaya) · 'H' rumah · 'T' pohon · 'S' mulai · 'G' titik kumpul
const MAPS = [
  ['TT^^^^G', 'H.H.H.^', '..T....', 'H...H.H', '~~S~~~~'],
  ['G^^^^TT', '^.H.H.H', '....T..', 'H.H...H', '~~~~S~~'],
]

function find(map: string[], ch: string): Pos {
  const r = map.findIndex((row) => row.includes(ch))
  return { r, c: map[r].indexOf(ch) }
}

function CoastTile({ ch }: { ch: string }) {
  if (ch === '~') return <div className="h-full w-full bg-[#5fb6dc]" style={{ backgroundImage: 'radial-gradient(ellipse at 50% 120%, rgba(255,255,255,.45) 20%, transparent 22%)', backgroundSize: '22px 14px' }} />
  if (ch === '^' || ch === 'G') return <div className="h-full w-full bg-[#7cc47a]" style={{ backgroundImage: 'linear-gradient(135deg, rgba(255,255,255,.18) 25%, transparent 25%)', backgroundSize: '16px 16px' }} />
  if (ch === 'H') return <div className="h-full w-full bg-[#a8d5a2] p-[6%]"><House roof="#b45309" /></div>
  if (ch === 'T') return <div className="h-full w-full bg-[#a8d5a2] p-[6%]"><Tree /></div>
  return <div className="h-full w-full bg-[#e9dcc0]" style={{ boxShadow: 'inset 0 0 0 2px rgba(255,255,255,.35)' }} />
}

function EvacRound({ api, map }: { api: RoundApi; map: string[] }) {
  const start = useMemo(() => find(map, 'S'), [map])
  const goal = useMemo(() => find(map, 'G'), [map])
  useMount(() => void api.instruct('Gempa sudah berhenti. Ayo keluar dengan tenang menuju bendera hijau di bukit. Jauhi pantai, ya!'))
  const check = useCallback(
    (p: Pos): CellCheck => {
      const ch = map[p.r][p.c]
      if (ch === '~') return { ok: false, reason: 'danger', message: 'Itu ke arah laut. Setelah gempa, jauhi pantai dan cari tempat yang tinggi.' }
      if (ch === 'H' || ch === 'T') return { ok: false, reason: 'wall' }
      return { ok: true }
    },
    [map],
  )
  return (
    <div className="flex w-full items-center justify-center px-3 py-1">
      <GridMaze
        api={api}
        rows={map.length}
        cols={map[0].length}
        start={start}
        goal={goal}
        check={check}
        renderCell={(p) => <CoastTile ch={map[p.r][p.c]} />}
        goalNode={<AssemblyFlag />}
        player={<MascotToken who="ning" ring="#f08a24" />}
        onArrive={() => api.complete('Kita sampai di titik kumpul! Di sini aman. Tunggu bersama guru dan orang dewasa, ya.')}
      />
    </div>
  )
}

function createRounds(): RoundDef[] {
  const map = MAPS[Math.floor(Math.random() * MAPS.length)]
  return [
    { id: 'quake', title: 'Bumi Bergoyang', render: (api) => <QuakeRound api={api} /> },
    { id: 'steps', title: '3 Langkah Aman', render: (api) => <StepsRound api={api} /> },
    { id: 'evac', title: 'Ke Titik Kumpul', render: (api) => <EvacRound api={api} map={map} /> },
  ]
}

export default function Unit3Level1() {
  return (
    <GameShell
      levelId="u3-l1"
      mascot="ning"
      theme={THEMES.quake}
      scenery={<CoastScenery />}
      cover={
        <div className="grid h-full w-full grid-cols-2 items-end gap-2 p-4">
          <TableShelter />
          <div className="h-[80%]"><AssemblyFlag /></div>
        </div>
      }
      intro="Kita belajar siaga gempa, yuk! Kalau bumi bergoyang, kita tetap tenang. Ingat langkah aman dan cari bendera hijau titik kumpul."
      createRounds={createRounds}
    />
  )
}
