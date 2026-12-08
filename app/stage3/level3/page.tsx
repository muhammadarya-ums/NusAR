'use client'

/**
 * Unit 3 · Level 3 — "Detektif Api & Tas Siaga" (Respon Preventif)
 * Indikator: menunjukkan minimal 2 sumber bahaya kebakaran & menyusun tas siaga.
 *
 * Catatan keselamatan konten: anak TIDAK diajak memegang kabel/kompor atau
 * memadamkan api sendiri. Tindakan anak = melapor ke orang dewasa, keluar,
 * dan menuju titik kumpul; pemadaman dicontohkan oleh orang dewasa.
 *
 * Ronde 1  Detektif Api : temukan 3 sumber bahaya di dapur.
 * Ronde 2  Kalau Ada Api: pilih tindakan aman (lapor → keluar → titik kumpul).
 * Ronde 3  Tas Siaga    : masukkan 4 barang penting ke tas siaga.
 */
import { useMemo, useState } from 'react'
import { Backpack } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { AssemblyFlag, Emo } from '@/components/game/art'
import { ChoiceGrid, DropZone, Draggable, HazardScene, useDnd, type Hotspot } from '@/components/game/mechanics'
import { HomeScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

// ---------------------------------------------------------------------------
// Ilustrasi dapur
// ---------------------------------------------------------------------------

function Kitchen() {
  return (
    <svg viewBox="0 0 160 100" preserveAspectRatio="none" className="h-full w-full" aria-hidden="true">
      <rect width="160" height="100" fill="#f6eddc" />
      <g stroke="#e7dcc6" strokeWidth=".6">
        {Array.from({ length: 16 }, (_, i) => <line key={i} x1={i * 10} y1="0" x2={i * 10} y2="62" />)}
      </g>
      <rect x="20" y="8" width="26" height="20" rx="2" fill="#bfe6ff" stroke="#8a6d4a" strokeWidth="1.6" />
      <line x1="33" y1="8" x2="33" y2="28" stroke="#8a6d4a" strokeWidth="1.2" />
      <rect x="0" y="52" width="62" height="10" fill="#c08a55" />
      <rect x="0" y="62" width="62" height="16" fill="#a06d3c" />
      <rect y="78" width="160" height="22" fill="#d8c3a0" />
      <g stroke="#c7ae86" strokeWidth=".6">
        {Array.from({ length: 9 }, (_, i) => <line key={i} x1={i * 20} y1="78" x2={i * 20 - 8} y2="100" />)}
      </g>
    </svg>
  )
}

function Stove() {
  return (
    <svg viewBox="0 0 100 80" className="h-full w-full" aria-hidden="true">
      <rect x="6" y="40" width="88" height="20" rx="4" fill="#374151" />
      <rect x="18" y="34" width="26" height="7" rx="2" fill="#6b7280" />
      <rect x="56" y="34" width="26" height="7" rx="2" fill="#6b7280" />
      <g className="anim-bob">
        <path d="M31 34 C22 22 30 12 31 4 C36 14 44 18 38 30 C42 26 42 22 41 18 C48 26 44 34 38 34 Z" fill="#f97316" />
        <path d="M32 34 C28 28 32 22 33 16 C36 24 40 28 36 34 Z" fill="#fde047" />
      </g>
      <circle cx="24" cy="50" r="4" fill="#d1d5db" />
      <circle cx="76" cy="50" r="4" fill="#d1d5db" />
    </svg>
  )
}

function Socket() {
  return (
    <svg viewBox="0 0 80 80" className="h-full w-full" aria-hidden="true">
      <rect x="18" y="8" width="44" height="34" rx="5" fill="#f9fafb" stroke="#9ca3af" strokeWidth="2.5" />
      <circle cx="32" cy="25" r="5" fill="#6b7280" />
      <circle cx="48" cy="25" r="5" fill="#6b7280" />
      {[[14, 46], [30, 50], [46, 48], [62, 46]].map(([x, y], i) => (
        <g key={i}>
          <rect x={x} y={y} width="12" height="14" rx="3" fill={['#ef4444', '#f59e0b', '#3b82f6', '#10b981'][i]} />
          <path d={`M${x + 6} ${y + 14} q${i % 2 ? 8 : -8} 10 0 18`} fill="none" stroke="#111827" strokeWidth="2" />
        </g>
      ))}
      <path d="M36 0 l6 8 l-4 0 l6 8" fill="none" stroke="#facc15" strokeWidth="3" strokeLinejoin="round" />
    </svg>
  )
}

function FrayedCable() {
  return (
    <svg viewBox="0 0 100 50" className="h-full w-full" aria-hidden="true">
      <path d="M2 30 Q30 14 46 28" fill="none" stroke="#111827" strokeWidth="6" strokeLinecap="round" />
      <path d="M58 28 Q76 40 98 24" fill="none" stroke="#111827" strokeWidth="6" strokeLinecap="round" />
      <path d="M46 28 L52 22 M46 28 L53 30 M58 28 L52 24 M58 28 L51 33" stroke="#d97706" strokeWidth="2.5" strokeLinecap="round" />
      <path d="M50 8 l5 8 h-4 l5 9" fill="none" stroke="#facc15" strokeWidth="3" strokeLinejoin="round" />
    </svg>
  )
}

function Matches() {
  return (
    <svg viewBox="0 0 80 60" className="h-full w-full" aria-hidden="true">
      <rect x="10" y="22" width="52" height="30" rx="3" fill="#dc2626" stroke="#7f1d1d" strokeWidth="2" />
      <rect x="16" y="28" width="40" height="18" rx="2" fill="#fde68a" />
      {[0, 1, 2].map((i) => (
        <g key={i} transform={`rotate(${-20 + i * 14} 40 20)`}>
          <rect x="38" y="2" width="4" height="26" fill="#f5deb3" />
          <circle cx="40" cy="3" r="3.5" fill="#b91c1c" />
        </g>
      ))}
    </svg>
  )
}

function Fridge() {
  return (
    <svg viewBox="0 0 50 100" className="h-full w-full" aria-hidden="true">
      <rect x="4" y="2" width="42" height="96" rx="6" fill="#e5f2f9" stroke="#94a3b8" strokeWidth="2.5" />
      <line x1="4" y1="38" x2="46" y2="38" stroke="#94a3b8" strokeWidth="2.5" />
      <rect x="36" y="14" width="4" height="16" rx="2" fill="#64748b" />
      <rect x="36" y="46" width="4" height="22" rx="2" fill="#64748b" />
    </svg>
  )
}

const SPOTS: Hotspot[] = [
  { id: 'kompor', hazard: true, label: 'Kompor menyala ditinggal', x: 4, y: 31, w: 26, h: 30, art: <Stove />, say: 'Betul! Kompor menyala tidak boleh ditinggal. Beri tahu orang dewasa, ya.' },
  { id: 'stopkontak', hazard: true, label: 'Stopkontak penuh colokan', x: 44, y: 18, w: 14, h: 26, art: <Socket />, say: 'Betul! Terlalu banyak colokan bisa panas dan terbakar.' },
  { id: 'kabel', hazard: true, label: 'Kabel terkelupas', x: 56, y: 76, w: 22, h: 14, art: <FrayedCable />, say: 'Betul! Kabel terkelupas berbahaya. Jangan disentuh, panggil orang dewasa.' },
  { id: 'korek', hazard: true, label: 'Korek api di lantai', x: 30, y: 80, w: 12, h: 14, art: <Matches />, say: 'Betul! Korek api bukan mainan. Berikan pada orang dewasa.' },
  { id: 'kulkas', hazard: false, label: 'Kulkas', x: 72, y: 14, w: 13, h: 62, art: <Fridge />, say: 'Itu kulkas, aman. Cari sumber bahaya yang lain, ya.' },
  { id: 'apar', hazard: false, label: 'Alat pemadam api', x: 88, y: 50, w: 9, h: 26, art: <Emo>🧯</Emo>, say: 'Itu alat pemadam api untuk orang dewasa. Bukan bahaya. Cari yang lain, ya.' },
  { id: 'tanaman', hazard: false, label: 'Tanaman', x: 2, y: 78, w: 10, h: 16, art: <Emo>🪴</Emo>, say: 'Itu tanaman, aman. Coba cari lagi.' },
  { id: 'jam', hazard: false, label: 'Jam dinding', x: 56, y: 2, w: 10, h: 16, art: <Emo>🕰️</Emo>, say: 'Itu jam dinding, aman. Cari yang berbahaya.' },
]

function DetectiveRound({ api }: { api: RoundApi }) {
  useMount(() => void api.instruct('Ayo jadi detektif api! Temukan tiga sumber bahaya kebakaran di dapur ini.'))
  return (
    <div className="flex w-full px-3 py-1">
      <HazardScene api={api} spots={SPOTS} required={3} background={<Kitchen />} onDone={() => api.complete('Hebat, detektif! Kalau melihat bahaya seperti itu, segera beri tahu orang dewasa.')} />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Kalau Ada Api
// ---------------------------------------------------------------------------

const QUESTIONS = [
  {
    ask: 'Kalau kamu melihat api, apa yang kamu lakukan?',
    options: [
      { id: 'lapor', ok: true, label: 'Teriak "Api!" dan beri tahu orang dewasa', art: <Emo>📣</Emo>, why: '' },
      { id: 'sembunyi', ok: false, label: 'Bersembunyi di bawah kasur', art: <Emo>🛏️</Emo>, why: 'Bersembunyi membuat kita sulit ditemukan. Lebih baik beri tahu orang dewasa.' },
      { id: 'sendiri', ok: false, label: 'Memadamkan api sendiri', art: <Emo>🪣</Emo>, why: 'Memadamkan api itu tugas orang dewasa. Tugas kita memberi tahu mereka.' },
    ],
    praise: 'Betul! Teriak "Api!" dan beri tahu orang dewasa.',
  },
  {
    ask: 'Orang dewasa mengurus apinya. Lalu ke mana kita pergi?',
    options: [
      { id: 'kumpul', ok: true, label: 'Keluar ke titik kumpul', art: <AssemblyFlag />, why: '' },
      { id: 'mainan', ok: false, label: 'Kembali mengambil mainan', art: <Emo>🧸</Emo>, why: 'Mainan bisa diganti, kamu tidak. Jangan kembali ke dalam, ya.' },
      { id: 'lemari', ok: false, label: 'Masuk ke dalam lemari', art: <Emo>🚪</Emo>, why: 'Di dalam lemari tidak aman. Ayo keluar rumah ke titik kumpul.' },
    ],
    praise: 'Betul! Keluar dengan tenang dan tunggu di titik kumpul.',
  },
]

function FireRound({ api }: { api: RoundApi }) {
  const [step, setStep] = useState(0)
  const q = QUESTIONS[step]
  const options = useMemo(() => shuffle(QUESTIONS[step].options), [step])
  useMount(() => void api.instruct(QUESTIONS[0].ask))
  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <div className="rounded-full bg-white/90 px-5 py-2 text-center text-lg font-extrabold shadow">{q.ask}</div>
      <ChoiceGrid
        key={step}
        api={api}
        options={options}
        getKey={(o) => o.id}
        isCorrect={(o) => o.ok}
        wrongText={(o) => o.why}
        ariaLabel={(o) => o.label}
        className="flex flex-wrap justify-center gap-3"
        optionClassName="flex w-[128px] flex-col items-center p-2 sm:w-[160px]"
        renderOption={(o) => (
          <>
            <div className="h-16 w-16 sm:h-20 sm:w-20">{o.art}</div>
            <p className="mt-1 text-center text-xs font-extrabold leading-tight sm:text-sm">{o.label}</p>
          </>
        )}
        onCorrect={() => {
          if (step === 0) {
            void api.good(q.praise).then(() =>
              api.after(300, () => {
                setStep(1)
                void api.instruct(QUESTIONS[1].ask)
              }),
            )
          } else api.complete(`${q.praise} Api dipadamkan oleh orang dewasa atau petugas pemadam kebakaran.`)
        }}
      />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Tas Siaga
// ---------------------------------------------------------------------------

interface Item { id: string; label: string; emoji: string; need: boolean; why?: string }
const NEEDED: Item[] = [
  { id: 'senter', label: 'Senter', emoji: '🔦', need: true },
  { id: 'air', label: 'Air minum', emoji: '💧', need: true },
  { id: 'obat', label: 'Obat & plester', emoji: '🩹', need: true },
  { id: 'biskuit', label: 'Makanan ringan', emoji: '🍪', need: true },
  { id: 'jaket', label: 'Jaket', emoji: '🧥', need: true },
]
const EXTRA: Item[] = [
  { id: 'bola', label: 'Bola', emoji: '⚽', need: false, why: 'Bola tidak penting saat bencana.' },
  { id: 'tv', label: 'Televisi', emoji: '📺', need: false, why: 'Televisi terlalu berat dan tidak perlu dibawa.' },
  { id: 'gitar', label: 'Gitar', emoji: '🎸', need: false, why: 'Gitar besar dan tidak penting saat bencana.' },
  { id: 'game', label: 'Mainan game', emoji: '🎮', need: false, why: 'Mainan game tidak kita perlukan di pengungsian.' },
]

function BagRound({ api, items, goal }: { api: RoundApi; items: Item[]; goal: number }) {
  const [packed, setPacked] = useState<string[]>([])
  const [bump, setBump] = useState<string | null>(null)
  useMount(() => void api.instruct(`Siapkan tas siaga bencana! Masukkan ${goal} barang yang penting ke dalam tas.`))

  const pack = (id: string) => {
    const item = items.find((i) => i.id === id)
    if (!item || packed.includes(id)) return false
    if (!item.need) {
      setBump(id)
      api.after(600, () => setBump(null))
      api.mistake(`${item.why} Pilih barang yang penting, ya.`)
      return false
    }
    const next = [...packed, id]
    setPacked(next)
    api.sfx('drop')
    if (next.length >= goal) api.complete('Tas siaga siap! Senter, air, obat, dan makanan sangat berguna saat bencana.')
    else void api.good(`${item.label}, betul! Itu penting.`)
    return true
  }
  const dnd = useDnd((item, zone) => (zone === 'tas' ? pack(item) : false))
  const hintId = api.hint ? items.find((i) => i.need && !packed.includes(i.id))?.id : undefined

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3 sm:flex-row sm:gap-8">
      <DropZone dnd={dnd} id="tas" label="Tas siaga" className="flex shrink-0 flex-col items-center rounded-[2rem] bg-white/80 p-3 shadow-[0_6px_0_rgba(0,0,0,0.1)]">
        <div className="relative grid h-[130px] w-[130px] place-items-center rounded-[2rem] bg-[#f08a24] text-white shadow-inner sm:h-[160px] sm:w-[160px]">
          <Backpack className="h-[70%] w-[70%]" strokeWidth={1.6} />
          <span className="absolute -right-2 -top-2 grid h-11 w-11 place-items-center rounded-full border-4 border-white bg-[#16a34a] text-lg font-extrabold">{packed.length}/{goal}</span>
        </div>
        <div className="mt-2 flex min-h-[40px] max-w-[170px] flex-wrap justify-center gap-1">
          {packed.map((id) => <span key={id} className="anim-pop-in h-9 w-9"><Emo>{items.find((i) => i.id === id)!.emoji}</Emo></span>)}
        </div>
        <span className="text-sm font-extrabold">Tas Siaga</span>
      </DropZone>
      <div className="grid grid-cols-4 gap-2 sm:grid-cols-4 sm:gap-3">
        {items.map((item) =>
          packed.includes(item.id) ? (
            <div key={item.id} className="h-[92px] w-[76px] rounded-3xl border-4 border-dashed border-white/70 sm:h-[104px] sm:w-[90px]" />
          ) : (
            <Draggable
              key={item.id}
              dnd={dnd}
              id={item.id}
              label={item.label}
              hint={hintId === item.id}
              onTap={() => pack(item.id)}
              className={`g-card flex h-[92px] w-[76px] flex-col items-center justify-center p-1 sm:h-[104px] sm:w-[90px] ${bump === item.id ? 'anim-wobble' : ''}`}
            >
              <div className="h-12 w-12 sm:h-14 sm:w-14"><Emo>{item.emoji}</Emo></div>
              <p className="text-center text-[11px] font-extrabold leading-tight sm:text-xs">{item.label}</p>
            </Draggable>
          ),
        )}
      </div>
    </div>
  )
}

function createRounds(): RoundDef[] {
  const needed = shuffle(NEEDED).slice(0, 4)
  const extra = shuffle(EXTRA).slice(0, 4)
  const items = shuffle([...needed, ...extra])
  return [
    { id: 'detective', title: 'Detektif Api', render: (api) => <DetectiveRound api={api} /> },
    { id: 'fire', title: 'Kalau Ada Api', render: (api) => <FireRound api={api} /> },
    { id: 'bag', title: 'Tas Siaga', render: (api) => <BagRound api={api} items={items} goal={4} /> },
  ]
}

export default function Unit3Level3() {
  return (
    <GameShell
      levelId="u3-l3"
      mascot="ning"
      theme={THEMES.home}
      scenery={<HomeScenery />}
      cover={
        <div className="grid h-full w-full grid-cols-2 items-center gap-3 p-5">
          <Stove />
          <div className="grid aspect-square place-items-center rounded-3xl bg-[#f08a24] text-white"><Backpack className="h-2/3 w-2/3" strokeWidth={1.6} /></div>
        </div>
      }
      intro="Ayo jadi detektif api! Kita cari benda yang bisa menyebabkan kebakaran, belajar apa yang harus dilakukan, dan menyiapkan tas siaga."
      createRounds={createRounds}
    />
  )
}
