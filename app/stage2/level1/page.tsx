'use client'

/**
 * Unit 2 · Level 1 — "Pak Pos Peneleh" (Konsep Ruang, Kampung Peneleh)
 * Indikator: mengikuti instruksi arah sederhana & menemukan rumah sesuai penanda.
 *
 * Ronde 1  Ikuti Panah  : berjalan mengikuti panah kuning + suara arah.
 * Ronde 2  Antar Surat  : berjalan hanya dengan instruksi suara (panah = bantuan).
 * Ronde 3  Rumah Mana?  : pilih rumah di kiri/kanan/atas/bawah penanda.
 */
import { useCallback, useMemo, useState } from 'react'
import { Star } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { Envelope, House, MascotToken, Tree } from '@/components/game/art'
import { ChoiceGrid, DIR_WORD, GridMaze, dirBetween, shortestPath, type CellCheck, type Dir, type Pos } from '@/components/game/mechanics'
import { KampungScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { numberWord, shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

// '.' jalan · 'S' mulai · 'G' rumah tujuan · 'H' rumah · 'T' pohon
const MAPS_EASY = [
  ['S..TH', 'HT.HT', 'TH..G', 'HTTHT'],
  ['HT..G', 'TH.TH', 'S..HT', 'THTHT'],
]
const MAPS_HARD = [
  ['HTHTHT', 'S..H.G', 'HT.T.H', 'TH...T', 'HTHTHT'],
  ['THTHTH', 'S...TH', 'HTH.HT', 'G...TH', 'THTHTH'],
]

const mirror = (map: string[]) => map.map((row) => row.split('').reverse().join(''))

function findChar(map: string[], ch: string): Pos {
  for (let r = 0; r < map.length; r++) {
    const c = map[r].indexOf(ch)
    if (c >= 0) return { r, c }
  }
  throw new Error(`Peta tanpa ${ch}`)
}

const ROOFS = ['#c2410c', '#0f766e', '#7c3aed', '#b91c1c', '#1d4ed8']

function Tile({ ch, r, c }: { ch: string; r: number; c: number }) {
  if (ch === 'H' || ch === 'T') {
    return (
      <div className="h-full w-full bg-[#8fd16a] p-[6%]" style={{ backgroundImage: 'radial-gradient(rgba(255,255,255,.25) 1px, transparent 1.5px)', backgroundSize: '10px 10px' }}>
        {ch === 'H' ? <House roof={ROOFS[(r * 3 + c) % ROOFS.length]} /> : <Tree />}
      </div>
    )
  }
  return (
    <div className="relative h-full w-full bg-[#c9c2b6]" style={{ boxShadow: 'inset 0 0 0 2px rgba(255,255,255,.35)' }}>
      <span className="absolute inset-[42%] rounded-full bg-white/50" />
    </div>
  )
}

function routeFor(map: string[]): Dir[] {
  const start = findChar(map, 'S')
  const goal = findChar(map, 'G')
  const path = shortestPath(map.length, map[0].length, start, goal, (p) => '.SG'.includes(map[p.r][p.c]))
  const dirs: Dir[] = []
  let cur = start
  for (const p of path) {
    dirs.push(dirBetween(cur, p))
    cur = p
  }
  return dirs
}

function MazeRound({ api, map, guided }: { api: RoundApi; map: string[]; guided: boolean }) {
  const route = useMemo(() => routeFor(map), [map])
  const start = useMemo(() => findChar(map, 'S'), [map])
  const goal = useMemo(() => findChar(map, 'G'), [map])
  const [first, setFirst] = useState(true)

  const check = useCallback((p: Pos): CellCheck => ('.SG'.includes(map[p.r][p.c]) ? { ok: true } : { ok: false, reason: 'wall' }), [map])

  const onRouteStep = useCallback(
    (dir: Dir, steps: number) => {
      const step = `Ayo jalan ke ${DIR_WORD[dir].toUpperCase()}, ${numberWord(steps)} langkah.`
      if (first) {
        setFirst(false)
        void api.instruct(
          guided
            ? `Antar surat ke rumah berbintang! Tekan tombol panah yang bersinar. ${step}`
            : `Sekarang dengarkan baik-baik, tanpa panah ya! ${step}`,
        )
      } else void api.instruct(step)
    },
    [api, first, guided],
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
        route={route}
        showGuide={guided}
        onRouteStep={onRouteStep}
        wrongDirText={(want) => `Hmm, coba dengarkan lagi. Ke ${DIR_WORD[want]}, ya.`}
        renderCell={(p) => <Tile ch={map[p.r][p.c]} r={p.r} c={p.c} />}
        goalNode={
          <div className="relative h-full w-full">
            <House roof="#f59e0b" door="#16a34a" flower />
            <Star className="anim-twinkle absolute -right-1 -top-1 h-[40%] w-[40%] fill-[#ffd640] text-[#c48600]" />
          </div>
        }
        player={<MascotToken who="cak" ring="#3b82f6" badge={<Envelope />} />}
        onArrive={() => api.complete('Surat sampai! Terima kasih, Pak Pos cilik!')}
      />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Rumah Mana? (kiri/kanan/atas/bawah)
// ---------------------------------------------------------------------------

type Spot = Dir
const HOUSE_LOOK: Record<Spot, { roof: string; door: string; name: string }> = {
  up: { roof: '#7c3aed', door: '#f59e0b', name: 'Bu Sri' },
  down: { roof: '#0f766e', door: '#ef4444', name: 'Pak Darto' },
  left: { roof: '#b91c1c', door: '#2563eb', name: 'Mbak Tari' },
  right: { roof: '#1d4ed8', door: '#16a34a', name: 'Mas Yudi' },
}
const SPOT_PHRASE: Record<Spot, string> = { up: 'di ATAS', down: 'di BAWAH', left: 'di sebelah KIRI', right: 'di sebelah KANAN' }

function WhereRound({ api, asks }: { api: RoundApi; asks: Spot[] }) {
  const [step, setStep] = useState(0)
  const want = asks[step]
  const question = (s: Spot) => `Antar surat ke rumah yang ada ${SPOT_PHRASE[s].toLowerCase()} pohon beringin.`

  useMount(() => void api.instruct(question(asks[0])))

  const options: Spot[] = ['up', 'left', 'right', 'down']

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <div className="rounded-full bg-white/90 px-5 py-2 text-center text-lg font-extrabold shadow">
        Rumah {SPOT_PHRASE[want]} pohon
      </div>
      <ChoiceGrid
        key={step}
        api={api}
        options={options}
        getKey={(o) => o}
        isCorrect={(o) => o === want}
        ariaLabel={(o) => `Rumah ${HOUSE_LOOK[o].name}`}
        className="grid gap-2 sm:gap-3"
        style={{ gridTemplateAreas: '". up ." "left tree right" ". down ."' }}
        optionStyle={(o) => ({ gridArea: o })}
        optionClassName="h-[92px] w-[92px] p-1 sm:h-[118px] sm:w-[118px]"
        extra={
          <div className="grid h-[92px] w-[92px] place-items-center sm:h-[118px] sm:w-[118px]" style={{ gridArea: 'tree' }}>
            <div className="h-[90%] w-[90%] rounded-full bg-[#8fd16a]/70 p-1"><Tree /></div>
          </div>
        }
        renderOption={(o) => (
          <div className="flex h-full w-full flex-col items-center">
            <div className="min-h-0 w-full flex-1"><House roof={HOUSE_LOOK[o].roof} door={HOUSE_LOOK[o].door} /></div>
            <span className="text-[11px] font-extrabold leading-none">{HOUSE_LOOK[o].name}</span>
          </div>
        )}
        onCorrect={(o) => {
          const sentence = `Betul! Rumah ${HOUSE_LOOK[o].name} ada ${SPOT_PHRASE[o].toLowerCase()} pohon.`
          if (step < asks.length - 1) {
            void api.good(sentence).then(() =>
              api.after(300, () => {
                setStep(step + 1)
                void api.instruct(question(asks[step + 1]))
              }),
            )
          } else api.complete(sentence)
        }}
      />
    </div>
  )
}

// ---------------------------------------------------------------------------

function createRounds(): RoundDef[] {
  const flip = (m: string[]) => (Math.random() < 0.5 ? mirror(m) : m)
  const easy = flip(MAPS_EASY[Math.floor(Math.random() * MAPS_EASY.length)])
  const hard = flip(MAPS_HARD[Math.floor(Math.random() * MAPS_HARD.length)])
  const asks = shuffle<Spot>(['up', 'down', 'left', 'right']).slice(0, 2)
  return [
    { id: 'guided', title: 'Ikuti Panah', render: (api) => <MazeRound api={api} map={easy} guided /> },
    { id: 'voice', title: 'Antar Surat', render: (api) => <MazeRound api={api} map={hard} guided={false} /> },
    { id: 'where', title: 'Rumah Mana?', render: (api) => <WhereRound api={api} asks={asks} /> },
  ]
}

export default function Unit2Level1() {
  return (
    <GameShell
      levelId="u2-l1"
      mascot="cak"
      theme={THEMES.kampung}
      scenery={<KampungScenery />}
      cover={
        <div className="grid h-full w-full grid-cols-3 items-end gap-1 p-4">
          <House roof="#c2410c" />
          <div className="anim-bob"><MascotToken who="cak" ring="#3b82f6" badge={<Envelope />} /></div>
          <House roof="#1d4ed8" flower />
        </div>
      }
      intro="Selamat datang di Kampung Peneleh! Hari ini kamu jadi Pak Pos cilik. Dengarkan arah dengan baik dan antar surat ke rumah yang benar."
      createRounds={createRounds}
    />
  )
}
