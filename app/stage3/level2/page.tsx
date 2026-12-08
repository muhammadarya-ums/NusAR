'use client'

/**
 * Unit 3 · Level 2 — "Jalur Aman Banjir Rob" (Kenjeran)
 * Indikator: menunjukkan titik berbahaya saat banjir rob & memilih jalur aman.
 * Merah hanya untuk penanda bahaya, hijau untuk aman (konsisten, E-Modul O.2).
 *
 * Ronde 1  Titik Bahaya : temukan 3 titik bahaya di jalan yang tergenang.
 * Ronde 2  Pilih Aman   : pilih jalan & tindakan yang aman.
 * Ronde 3  Ke Posko     : jalan ke posko pengungsian lewat jalan yang kering.
 */
import { useCallback, useMemo, useState } from 'react'
import GameShell from '@/components/game/GameShell'
import { Emo, House, MascotToken, Tree } from '@/components/game/art'
import { ChoiceGrid, GridMaze, HazardScene, type CellCheck, type Hotspot, type Pos } from '@/components/game/mechanics'
import { RainScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

// ---------------------------------------------------------------------------
// Ilustrasi
// ---------------------------------------------------------------------------

function FloodStreet() {
  return (
    <svg viewBox="0 0 160 100" preserveAspectRatio="none" className="h-full w-full" aria-hidden="true">
      <rect width="160" height="100" fill="#c9dbe8" />
      <g fill="#9fb7c9">
        <path d="M0 58 V30 L14 20 L28 30 V58 Z" />
        <rect x="30" y="34" width="24" height="24" />
        <path d="M96 58 V32 L110 22 L124 32 V58 Z" />
        <rect x="126" y="36" width="34" height="22" />
      </g>
      <rect y="54" width="160" height="46" fill="#5b9cc4" opacity=".85" />
      {[62, 72, 82, 92].map((y, i) => (
        <path key={y} d={`M${i % 2 ? -8 : 0} ${y} q8 -3 16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0 t16 0`} fill="none" stroke="rgba(255,255,255,.45)" strokeWidth="1.2" />
      ))}
    </svg>
  )
}

function FallenWire() {
  return (
    <svg viewBox="0 0 60 100" className="h-full w-full" aria-hidden="true">
      <rect x="22" y="4" width="7" height="92" rx="2" fill="#6b7280" />
      <rect x="10" y="10" width="32" height="5" rx="2" fill="#4b5563" />
      <path d="M40 13 Q52 40 44 70 Q40 84 50 92" fill="none" stroke="#111827" strokeWidth="3.5" strokeLinecap="round" />
      <path d="M44 74 l6 -8 l-2 7 l6 -2 l-8 10 l2 -7 z" fill="#facc15" stroke="#a16207" strokeWidth="1" />
    </svg>
  )
}

function Whirl() {
  return (
    <svg viewBox="0 0 100 60" className="h-full w-full" aria-hidden="true">
      <ellipse cx="50" cy="30" rx="44" ry="22" fill="#2f6f99" opacity=".8" />
      <path d="M50 30 m-30 0 a30 14 0 1 1 30 14 a20 9 0 1 1 -14 -9 a10 5 0 1 1 10 4" fill="none" stroke="#e0f2fe" strokeWidth="3" strokeLinecap="round" />
    </svg>
  )
}

function Current() {
  return (
    <svg viewBox="0 0 100 60" className="h-full w-full" aria-hidden="true">
      {[14, 30, 46].map((y) => (
        <g key={y} fill="none" stroke="#e0f2fe" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round">
          <path d={`M6 ${y} q12 -8 24 0 t24 0 t24 0`} />
          <path d={`M80 ${y - 6} l10 6 l-10 6`} />
        </g>
      ))}
    </svg>
  )
}

function StiltHouse() {
  return (
    <div className="flex h-full w-full flex-col">
      <div className="min-h-0 flex-[3]"><House roof="#0f766e" door="#b45309" /></div>
      <div className="flex flex-1 justify-around px-[22%]">
        {[0, 1, 2].map((i) => <span key={i} className="w-[10%] bg-[#7a4a1e]" />)}
      </div>
    </div>
  )
}

const SPOTS: Hotspot[] = [
  { id: 'kabel', hazard: true, label: 'Kabel listrik jatuh ke air', x: 4, y: 12, w: 14, h: 66, art: <FallenWire />, say: 'Betul! Kabel listrik di air sangat berbahaya. Jangan didekati, beri tahu orang dewasa.' },
  { id: 'got', hazard: true, label: 'Lubang got tertutup air', x: 40, y: 72, w: 18, h: 18, art: <Whirl />, say: 'Betul! Ada lubang got di bawah air. Kita bisa terperosok.' },
  { id: 'arus', hazard: true, label: 'Arus air yang deras', x: 66, y: 58, w: 20, h: 16, art: <Current />, say: 'Betul! Arus air yang deras bisa menyeret kita.' },
  { id: 'rumah', hazard: false, label: 'Rumah panggung', x: 78, y: 10, w: 18, h: 44, art: <StiltHouse />, say: 'Itu rumah panggung, aman dari air. Cari yang berbahaya, ya.' },
  { id: 'perahu', hazard: false, label: 'Perahu tim penolong', x: 22, y: 50, w: 14, h: 18, art: <Emo>🚣</Emo>, say: 'Itu perahu tim penolong. Mereka membantu kita. Cari yang lain, ya.' },
  { id: 'pohon', hazard: false, label: 'Pohon', x: 48, y: 14, w: 14, h: 40, art: <Tree />, say: 'Itu pohon. Coba cari yang berbahaya.' },
]

function HuntRound({ api }: { api: RoundApi }) {
  useMount(() => void api.instruct('Air laut naik ke jalan. Ini namanya banjir rob. Ketuk tiga hal yang berbahaya!'))
  return (
    <div className="flex w-full px-3 py-1">
      <HazardScene api={api} spots={SPOTS} required={3} background={<FloodStreet />} onDone={() => api.complete('Hebat! Kamu menemukan semua titik bahaya. Kita harus menjauhinya.')} />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Pilih yang Aman
// ---------------------------------------------------------------------------

function RoadPicture({ flooded }: { flooded: boolean }) {
  return (
    <svg viewBox="0 0 120 80" className="h-full w-full rounded-2xl" aria-hidden="true">
      <rect width="120" height="80" fill="#cfe3ef" />
      <path d={flooded ? 'M0 80 L40 34 L80 34 L120 80 Z' : 'M0 80 L44 30 L76 30 L120 80 Z'} fill={flooded ? '#8a8f98' : '#9ca3af'} />
      {flooded ? (
        <>
          <rect y="44" width="120" height="36" fill="#5b9cc4" opacity=".9" />
          <path d="M0 52 q10 -4 20 0 t20 0 t20 0 t20 0 t20 0 t20 0" fill="none" stroke="#e0f2fe" strokeWidth="2" />
          <path d="M0 64 q10 -4 20 0 t20 0 t20 0 t20 0 t20 0 t20 0" fill="none" stroke="#e0f2fe" strokeWidth="2" />
          <rect x="88" y="30" width="5" height="22" fill="#6b7280" />
          <rect x="82" y="22" width="18" height="10" rx="2" fill="#fff" stroke="#6b7280" />
        </>
      ) : (
        <>
          <path d="M60 32 L60 80" stroke="#fff" strokeWidth="2" strokeDasharray="5 5" />
          <rect x="0" y="66" width="120" height="14" fill="#5b9cc4" opacity=".5" />
          <circle cx="16" cy="44" r="10" fill="#4cb85a" />
          <circle cx="104" cy="44" r="10" fill="#4cb85a" />
        </>
      )}
    </svg>
  )
}

const ACTIONS = [
  { id: 'tinggi', safe: true, label: 'Pergi ke tempat tinggi bersama orang dewasa', emoji: '⛰️', why: '' },
  { id: 'main', safe: false, label: 'Bermain air banjir', emoji: '🤽', why: 'Air banjir kotor dan bisa ada arus. Jangan bermain di air banjir, ya.' },
  { id: 'mainan', safe: false, label: 'Berenang mengambil mainan', emoji: '🧸', why: 'Mainan bisa diambil nanti. Keselamatan kita lebih penting.' },
]

function ChooseRound({ api, dryFirst }: { api: RoundApi; dryFirst: boolean }) {
  const [step, setStep] = useState(0)
  const roads = dryFirst ? [{ id: 'kering', flooded: false }, { id: 'banjir', flooded: true }] : [{ id: 'banjir', flooded: true }, { id: 'kering', flooded: false }]
  const actions = useMemo(() => shuffle(ACTIONS), [])
  useMount(() => void api.instruct('Kita mau pulang. Jalan mana yang aman dilewati?'))

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      {step === 0 ? (
        <ChoiceGrid
          key="road"
          api={api}
          options={roads}
          getKey={(o) => o.id}
          isCorrect={(o) => !o.flooded}
          wrongText={() => 'Jalan itu tergenang air. Kita tidak tahu ada lubang atau tidak. Pilih jalan yang kering.'}
          ariaLabel={(o) => (o.flooded ? 'Jalan tergenang air' : 'Jalan yang lebih tinggi dan kering')}
          className="flex flex-wrap justify-center gap-4"
          optionClassName="aspect-[3/2] w-[min(42vw,240px)] p-1.5"
          renderOption={(o) => <RoadPicture flooded={o.flooded} />}
          onCorrect={() =>
            void api.good('Betul! Jalan yang lebih tinggi dan kering lebih aman.').then(() =>
              api.after(300, () => {
                setStep(1)
                void api.instruct('Air terus naik. Apa yang sebaiknya kita lakukan?')
              }),
            )
          }
        />
      ) : (
        <ChoiceGrid
          key="action"
          api={api}
          options={actions}
          getKey={(o) => o.id}
          isCorrect={(o) => o.safe}
          wrongText={(o) => o.why}
          ariaLabel={(o) => o.label}
          className="flex flex-wrap justify-center gap-3"
          optionClassName="flex w-[128px] flex-col items-center p-2 sm:w-[160px]"
          renderOption={(o) => (
            <>
              <div className="h-16 w-16 sm:h-20 sm:w-20"><Emo>{o.emoji}</Emo></div>
              <p className="mt-1 text-center text-xs font-extrabold leading-tight sm:text-sm">{o.label}</p>
            </>
          )}
          onCorrect={() => api.complete('Betul! Pergi ke tempat yang tinggi bersama orang dewasa.')}
        />
      )}
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Ke Posko
// ---------------------------------------------------------------------------

// '.' jalan kering · '~' air dalam (bahaya) · 'H' rumah · 'T' pohon · 'S' mulai · 'G' posko
const MAPS = [
  ['S.~~TH', 'H.~.HT', 'T...~~', 'H~~.~H', 'TH~..G'],
  ['HT~~.G', 'S.~T.H', 'H..~.T', 'T~...~', 'HT~~~H'],
]

function find(map: string[], ch: string): Pos {
  const r = map.findIndex((row) => row.includes(ch))
  return { r, c: map[r].indexOf(ch) }
}

function FloodTile({ ch }: { ch: string }) {
  if (ch === '~') return <div className="h-full w-full bg-[#4f93bd]" style={{ backgroundImage: 'radial-gradient(ellipse at 50% 120%, rgba(255,255,255,.4) 20%, transparent 22%)', backgroundSize: '20px 12px' }} />
  if (ch === 'H') return <div className="h-full w-full bg-[#9cc8a0] p-[6%]"><House roof="#475569" /></div>
  if (ch === 'T') return <div className="h-full w-full bg-[#9cc8a0] p-[6%]"><Tree /></div>
  return <div className="h-full w-full bg-[#d6d0c4]" style={{ boxShadow: 'inset 0 0 0 2px rgba(255,255,255,.4)' }} />
}

function PoskoRound({ api, map }: { api: RoundApi; map: string[] }) {
  const start = useMemo(() => find(map, 'S'), [map])
  const goal = useMemo(() => find(map, 'G'), [map])
  useMount(() => void api.instruct('Ayo ke posko pengungsian! Lewati jalan yang kering saja, jangan masuk ke air yang dalam.'))
  const check = useCallback(
    (p: Pos): CellCheck => {
      const ch = map[p.r][p.c]
      if (ch === '~') return { ok: false, reason: 'danger', message: 'Airnya dalam di sana. Cari jalan yang kering, ya.' }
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
        renderCell={(p) => <FloodTile ch={map[p.r][p.c]} />}
        goalNode={
          <div className="relative h-full w-full">
            <Emo>⛺</Emo>
            <span className="absolute -top-1 left-1/2 -translate-x-1/2 rounded bg-[#16a34a] px-1 text-[9px] font-extrabold text-white">POSKO</span>
          </div>
        }
        player={<MascotToken who="cak" ring="#2f80ed" />}
        onArrive={() => api.complete('Sampai di posko! Di sini kita aman dan kering.')}
      />
    </div>
  )
}

function createRounds(): RoundDef[] {
  const map = MAPS[Math.floor(Math.random() * MAPS.length)]
  const dryFirst = Math.random() < 0.5
  return [
    { id: 'hunt', title: 'Titik Bahaya', render: (api) => <HuntRound api={api} /> },
    { id: 'choose', title: 'Pilih yang Aman', render: (api) => <ChooseRound api={api} dryFirst={dryFirst} /> },
    { id: 'posko', title: 'Ke Posko', render: (api) => <PoskoRound api={api} map={map} /> },
  ]
}

export default function Unit3Level2() {
  return (
    <GameShell
      levelId="u3-l2"
      mascot="cak"
      theme={THEMES.flood}
      scenery={<RainScenery />}
      cover={<FloodStreet />}
      intro="Di pesisir Kenjeran, air laut kadang naik ke jalan. Namanya banjir rob. Ayo belajar mengenali bahaya dan memilih jalur yang aman!"
      createRounds={createRounds}
    />
  )
}
