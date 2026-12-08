'use client'

/**
 * Unit 1 · Level 1 — "Nelayan Cilik" (Bilangan, Kampung Nelayan Kenjeran)
 * Indikator: membilang benda konkret hingga 15 & membandingkan dua kuantitas.
 *
 * Ronde 1  Isi Perahu   : muat N ikan ke perahu (3–6), lalu berangkat.
 * Ronde 2  Hitung Jaring: hitung ikan di jaring (7–15, tersusun per lima).
 * Ronde 3  Banyak Mana  : pilih tampah yang lebih banyak / lebih sedikit.
 */
import { useEffect, useMemo, useState } from 'react'
import { Sailboat } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { Fish, Sprite } from '@/components/game/art'
import { ChoiceGrid, DropZone, Draggable, NumberChoices, useDnd } from '@/components/game/mechanics'
import { SeaScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { numberChoices, numberWord, randInt, shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

// ---------------------------------------------------------------------------
// Ronde 1 — Isi Perahu
// ---------------------------------------------------------------------------

function BoatRound({ api, target }: { api: RoundApi; target: number }) {
  const total = target + 3
  const fishIds = useMemo(() => Array.from({ length: total }, (_, i) => `f${i}`), [total])
  const swim = useMemo(() => fishIds.map(() => ({ dist: 20 + Math.random() * 40, dur: 3 + Math.random() * 3, delay: -Math.random() * 4 })), [fishIds])
  const [inBoat, setInBoat] = useState<string[]>([])
  const [sailing, setSailing] = useState(false)

  useMount(() => void api.instruct(`Bantu Pak Nelayan! Masukkan ${numberWord(target)} ikan ke perahu, lalu tekan tombol Berangkat.`))

  const load = (id: string) => {
    if (sailing || inBoat.includes(id)) return false
    const next = [...inBoat, id]
    setInBoat(next)
    api.sfx('splash')
    void api.say(numberWord(next.length))
    return true
  }
  const unload = (id: string) => {
    if (sailing) return
    const next = inBoat.filter((f) => f !== id)
    setInBoat(next)
    api.sfx('drop')
    void api.say(`Ikan kembali ke laut. Sekarang ${numberWord(next.length)}.`)
  }
  const dnd = useDnd((item, zone) => (zone === 'boat' ? load(item) : false))

  const depart = () => {
    if (sailing) return
    api.tap()
    if (inBoat.length === target) {
      setSailing(true)
      api.sfx('whoosh')
      api.complete(`Hebat! Ada ${numberWord(target)} ikan. Perahu berangkat!`)
    } else if (inBoat.length < target) {
      api.mistake(`Baru ${numberWord(inBoat.length)} ikan. Masih kurang, tambah lagi ya.`)
    } else {
      api.mistake(`Ada ${numberWord(inBoat.length)} ikan, kebanyakan. Ketuk ikan di perahu untuk mengeluarkannya.`)
    }
  }

  const sea = fishIds.filter((f) => !inBoat.includes(f))
  const needMore = inBoat.length < target
  const hintSeaFish = api.hint && needMore ? sea[0] : undefined
  const hintBoatFish = api.hint && inBoat.length > target ? inBoat[inBoat.length - 1] : undefined

  return (
    <div className="flex w-full flex-col items-center justify-between gap-3 px-3 py-2">
      <div className="flex items-center gap-2 rounded-2xl border-4 border-[#8a5a2b] bg-[#f7deb0] px-4 py-1.5 shadow-[0_5px_0_#6f4520]">
        <span className="text-sm font-extrabold uppercase tracking-wide text-[#6f4520]">Muat</span>
        <span className="text-3xl font-extrabold text-[#40240a]">{target}</span>
        <Fish className="h-7 w-10 object-contain" />
      </div>

      <div className="relative flex w-full max-w-3xl flex-1 flex-wrap content-center items-center justify-center gap-x-4 gap-y-3 rounded-[2rem] border-4 border-white/60 bg-[#2aa6cf]/30 p-3" style={{ minHeight: 140 }}>
        {fishIds.map((id, idx) => {
          const s = swim[idx]
          if (inBoat.includes(id)) return <div key={id} className="h-[60px] w-[86px] sm:h-[70px] sm:w-[100px]" aria-hidden="true" />
          return (
            <Draggable key={id} dnd={dnd} id={id} label="Ikan" hint={hintSeaFish === id} onTap={() => load(id)} className="h-[60px] w-[86px] rounded-2xl sm:h-[70px] sm:w-[100px]">
              <div className="h-full w-full" style={{ animation: `g-swim ${s.dur}s ease-in-out ${s.delay}s infinite`, ['--swim' as string]: `${s.dist * 0.3}px` }}>
                <Fish />
              </div>
            </Draggable>
          )
        })}
      </div>

      <div className="flex w-full max-w-3xl items-end justify-center gap-4">
        <DropZone dnd={dnd} id="boat" label="Perahu" className="relative w-[230px] rounded-3xl sm:w-[280px]">
          <div className={sailing ? 'transition-transform duration-[1600ms] ease-in translate-x-[120vw]' : 'anim-float'}>
            <div className="relative">
              <Sprite src="/game/boat.webp" alt="Perahu nelayan" className="w-full" />
              <div className="absolute inset-x-[18%] top-[44%] flex flex-wrap justify-center gap-0.5">
                {inBoat.map((id) => (
                  <button
                    key={id}
                    type="button"
                    aria-label="Keluarkan ikan"
                    onClick={(e) => {
                      e.stopPropagation()
                      unload(id)
                    }}
                    className={`anim-pop-in relative h-[34px] w-[46px] rounded-lg ${hintBoatFish === id ? 'hint-ring' : ''}`}
                  >
                    <Fish />
                  </button>
                ))}
              </div>
              <span className="absolute -right-2 -top-2 grid h-12 w-12 place-items-center rounded-full border-4 border-white bg-[var(--g-accent)] text-2xl font-extrabold text-white shadow-lg">
                {inBoat.length}
              </span>
            </div>
          </div>
        </DropZone>
        <button
          type="button"
          className={`g-btn g-btn-gold mb-4 text-lg ${api.hint && inBoat.length === target ? 'hint-glow' : ''}`}
          onClick={depart}
          disabled={sailing}
        >
          <Sailboat className="h-6 w-6" /> Berangkat
        </button>
      </div>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Hitung Jaring
// ---------------------------------------------------------------------------

function NetRound({ api, count, choices }: { api: RoundApi; count: number; choices: number[] }) {
  const [tapped, setTapped] = useState<number[]>([])

  useMount(() => void api.instruct('Wah, jaringnya penuh ikan! Ada berapa ikan? Ketuk ikannya satu per satu untuk menghitung.'))

  useEffect(() => {
    if (api.hint) setTapped(Array.from({ length: count }, (_, i) => i))
  }, [api.hint, count])

  const tapFish = (i: number) => {
    if (tapped.includes(i)) return
    const next = [...tapped, i]
    setTapped(next)
    api.sfx('pop')
    void api.say(numberWord(next.length))
  }

  const groups: number[][] = []
  for (let i = 0; i < count; i += 5) groups.push(Array.from({ length: Math.min(5, count - i) }, (_, k) => i + k))

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3 py-2">
      <div
        className="relative w-full max-w-2xl rounded-[2rem] border-[6px] border-[#8a5a2b] p-3 shadow-[0_8px_0_rgba(0,0,0,0.15)] sm:p-4"
        style={{ background: 'repeating-linear-gradient(45deg, rgba(255,255,255,.5) 0 2px, transparent 2px 22px), repeating-linear-gradient(-45deg, rgba(255,255,255,.5) 0 2px, transparent 2px 22px), #5bbfd9' }}
      >
        <div className="flex flex-col gap-2">
          {groups.map((g, gi) => (
            <div key={gi} className="flex justify-center gap-1.5 rounded-2xl bg-white/25 p-1.5 sm:gap-2">
              {g.map((i) => {
                const order = tapped.indexOf(i)
                return (
                  <button key={i} type="button" aria-label="Hitung ikan" onClick={() => tapFish(i)} className="relative h-[46px] w-[62px] rounded-xl active:scale-95 sm:h-[54px] sm:w-[74px]">
                    <Fish style={{ opacity: order >= 0 ? 0.55 : 1 }} />
                    {order >= 0 && (
                      <span className="anim-pop-in absolute inset-0 m-auto grid h-8 w-8 place-items-center rounded-full bg-[#ffd640] text-base font-extrabold text-[#5b3b00] shadow">
                        {order + 1}
                      </span>
                    )}
                  </button>
                )
              })}
            </div>
          ))}
        </div>
      </div>
      <NumberChoices api={api} choices={choices} answer={count} onCorrect={() => api.complete(`Betul! Ada ${numberWord(count)} ikan di jaring.`)} />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Banyak Mana?
// ---------------------------------------------------------------------------

function Tray({ count, label }: { count: number; label: string }) {
  return (
    <div className="flex flex-col items-center p-2">
      <div className="relative aspect-square w-[150px] sm:w-[190px]">
        <Sprite src="/game/tray.webp" alt="Tampah" className="absolute inset-0 h-full w-full" />
        <div className="absolute inset-[18%] flex flex-wrap content-center items-center justify-center gap-0.5">
          {Array.from({ length: count }, (_, i) => (
            <Fish key={i} className="h-[24px] w-[34px] object-contain sm:h-[28px] sm:w-[40px]" />
          ))}
        </div>
      </div>
      <span className="mt-1 rounded-full bg-[#f7deb0] px-3 text-sm font-extrabold text-[#6f4520]">{label}</span>
    </div>
  )
}

function pair(): [number, number] {
  const a = randInt(2, 9)
  let b = randInt(2, 9)
  while (Math.abs(a - b) < 2) b = randInt(2, 9)
  return [a, b]
}

function CompareRound({ api }: { api: RoundApi }) {
  const [step, setStep] = useState(0)
  const questions = useMemo(() => {
    const firstMore = Math.random() < 0.5
    return [
      { more: firstMore, counts: pair() },
      { more: !firstMore, counts: pair() },
    ]
  }, [])
  const q = questions[step]
  const word = q.more ? 'LEBIH BANYAK' : 'LEBIH SEDIKIT'

  useEffect(() => {
    void api.instruct(`Lihat dua tampah ini. Tampah mana yang ikannya ${q.more ? 'lebih banyak' : 'lebih sedikit'}?`)
  }, [step]) // eslint-disable-line react-hooks/exhaustive-deps

  const [a, b] = q.counts
  const answer = q.more ? (a > b ? 0 : 1) : a < b ? 0 : 1
  const options = [
    { side: 0, count: a, label: 'Tampah Cak' },
    { side: 1, count: b, label: 'Tampah Ning' },
  ]

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <div className="rounded-full bg-white/90 px-5 py-2 text-lg font-extrabold shadow">
        Mana yang <span className={q.more ? 'text-[#16a39b]' : 'text-[#f08a24]'}>{word}</span>?
      </div>
      <ChoiceGrid
        key={step}
        api={api}
        options={options}
        getKey={(o) => o.side}
        isCorrect={(o) => o.side === answer}
        ariaLabel={(o) => o.label}
        className="flex flex-wrap justify-center gap-4 sm:gap-8"
        renderOption={(o) => <Tray count={o.count} label={o.label} />}
        onCorrect={(o) => {
          const other = options[1 - o.side].count
          const sentence = q.more
            ? `Betul! ${numberWord(o.count)} lebih banyak dari ${numberWord(other)}.`
            : `Betul! ${numberWord(o.count)} lebih sedikit dari ${numberWord(other)}.`
          if (step === 0) {
            void api.good(sentence).then(() => api.after(300, () => setStep(1)))
          } else {
            api.complete(sentence)
          }
        }}
      />
    </div>
  )
}

// ---------------------------------------------------------------------------

function createRounds(): RoundDef[] {
  const target = randInt(3, 6)
  const net = randInt(7, 15)
  const netChoices = shuffle(numberChoices(net, 3, { min: 5, max: 18, spread: 2 })).sort((x, y) => x - y)
  return [
    { id: 'boat', title: 'Isi Perahu', render: (api) => <BoatRound api={api} target={target} /> },
    { id: 'net', title: 'Hitung Jaring', render: (api) => <NetRound api={api} count={net} choices={netChoices} /> },
    { id: 'compare', title: 'Banyak Mana?', render: (api) => <CompareRound api={api} /> },
  ]
}

export default function Unit1Level1() {
  return (
    <GameShell
      levelId="u1-l1"
      mascot="cak"
      theme={THEMES.sea}
      scenery={<SeaScenery />}
      cover={<Sprite src="/game/boat.webp" alt="Perahu nelayan Kenjeran" className="anim-float h-full w-full object-contain p-3" />}
      intro="Halo! Aku Cak. Hari ini kita jadi nelayan cilik di Pantai Kenjeran. Ayo bantu Pak Nelayan menghitung ikan!"
      createRounds={createRounds}
    />
  )
}
