'use client'

/**
 * Unit 1 · Level 2 — "Lapak Ikan Kenjeran" (Operasi Hitung, Pasar Ikan Kenjeran)
 * Indikator: hasil penjumlahan/pengurangan konkret & soal cerita bergambar.
 *
 * Ronde 1  Gabung Ikan  : pindahkan ikan dua keranjang ke tampah, lalu jawab totalnya.
 * Ronde 2  Ikan Terjual : berikan k ikan ke pembeli, lalu jawab sisanya.
 * Ronde 3  Cerita Kue   : soal cerita bergambar (klepon/lapis) tambah & kurang.
 */
import { useMemo, useState } from 'react'
import { Minus, Plus } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { Emo, Fish, Sprite } from '@/components/game/art'
import { DropZone, Draggable, NumberChoices, useDnd } from '@/components/game/mechanics'
import { MarketScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { numberChoices, numberWord, randInt } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

type FishItem = { id: string; color: 'red' | 'blue'; from: 'a' | 'b' }

function Equation({ parts }: { parts: (string | number)[] }) {
  return (
    <div className="flex items-center gap-2 rounded-2xl bg-white/95 px-4 py-1.5 text-3xl font-extrabold shadow-[0_5px_0_rgba(0,0,0,0.1)] sm:text-4xl">
      {parts.map((p, i) =>
        p === '+' ? <Plus key={i} className="h-7 w-7 text-[var(--g-accent)]" strokeWidth={4} /> :
        p === '-' ? <Minus key={i} className="h-7 w-7 text-[var(--g-accent)]" strokeWidth={4} /> :
        <span key={i} className={p === '?' ? 'grid h-11 w-11 place-items-center rounded-xl border-4 border-dashed border-[var(--g-accent)] text-2xl text-[var(--g-accent)]' : ''}>{p}</span>,
      )}
    </div>
  )
}

function Basket({ label, children, tone }: { label: string; children: React.ReactNode; tone: string }) {
  return (
    <div className="flex flex-col items-center">
      <div className="flex min-h-[118px] w-[104px] flex-wrap content-center items-center justify-center gap-1 rounded-b-[2.5rem] rounded-t-xl border-[5px] p-2 sm:w-[160px]" style={{ borderColor: tone, background: `repeating-linear-gradient(0deg, ${tone}22 0 8px, transparent 8px 14px), #fff8ec` }}>
        {children}
      </div>
      <span className="mt-1 rounded-full px-3 text-sm font-extrabold text-white" style={{ background: tone }}>{label}</span>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 1 — Gabung Ikan (penjumlahan)
// ---------------------------------------------------------------------------

function MergeRound({ api, a, b }: { api: RoundApi; a: number; b: number }) {
  const fish = useMemo<FishItem[]>(
    () => [
      ...Array.from({ length: a }, (_, i) => ({ id: `a${i}`, color: 'red' as const, from: 'a' as const })),
      ...Array.from({ length: b }, (_, i) => ({ id: `b${i}`, color: 'blue' as const, from: 'b' as const })),
    ],
    [a, b],
  )
  const [moved, setMoved] = useState<string[]>([])
  const total = a + b
  const allIn = moved.length === total

  useMount(() => void api.instruct(`Pak Darto punya ${numberWord(a)} ikan merah. Bu Sri punya ${numberWord(b)} ikan biru. Pindahkan semua ikan ke tampah!`))

  const move = (id: string) => {
    if (moved.includes(id)) return false
    const next = [...moved, id]
    setMoved(next)
    api.sfx('drop')
    if (next.length === total) void api.say(`${numberWord(next.length)}. Semua ikan sudah di tampah. Sekarang ada berapa ikan?`)
    else void api.say(numberWord(next.length))
    return true
  }
  const dnd = useDnd((item, zone) => (zone === 'tray' ? move(item) : false))
  const hintFish = api.hint && !allIn ? fish.find((f) => !moved.includes(f.id))?.id : undefined
  const choices = useMemo(() => numberChoices(total, 3, { min: 2, max: 12 }), [total])

  const renderSource = (from: 'a' | 'b') =>
    fish.filter((f) => f.from === from).map((f) =>
      moved.includes(f.id) ? (
        <div key={f.id} className="h-[38px] w-[48px] sm:w-[52px]" />
      ) : (
        <Draggable key={f.id} dnd={dnd} id={f.id} label="Ikan" hint={hintFish === f.id} onTap={() => move(f.id)} className="h-[38px] w-[48px] rounded-lg sm:w-[52px]">
          <Fish color={f.color} />
        </Draggable>
      ),
    )

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <Equation parts={[a, '+', b, '=', allIn ? '?' : '…']} />
      <div className="flex w-full max-w-3xl items-center justify-center gap-2 sm:gap-6">
        <Basket label="Pak Darto" tone="#e05a3a">{renderSource('a')}</Basket>
        <DropZone dnd={dnd} id="tray" label="Tampah" className="relative aspect-square w-[136px] shrink-0 rounded-full sm:w-[210px]" hint={api.hint && !allIn}>
          <Sprite src="/game/tray.webp" alt="Tampah" className="absolute inset-0 h-full w-full" />
          <div className="absolute inset-[17%] flex flex-wrap content-center items-center justify-center gap-0.5">
            {fish.filter((f) => moved.includes(f.id)).map((f) => (
              <Fish key={f.id} color={f.color} className="anim-pop-in h-[24px] w-[34px] object-contain sm:h-[30px] sm:w-[42px]" />
            ))}
          </div>
          <span className="absolute -right-1 -top-1 grid h-11 w-11 place-items-center rounded-full border-4 border-white bg-[var(--g-accent)] text-xl font-extrabold text-white shadow-lg">{moved.length}</span>
        </DropZone>
        <Basket label="Bu Sri" tone="#2f80ed">{renderSource('b')}</Basket>
      </div>
      <div className={`transition-opacity ${allIn ? 'opacity-100' : 'pointer-events-none opacity-0'}`}>
        <NumberChoices api={api} choices={choices} answer={total} onCorrect={() => api.complete(`Betul! ${numberWord(a)} tambah ${numberWord(b)} sama dengan ${numberWord(total)}.`)} />
      </div>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Ikan Terjual (pengurangan)
// ---------------------------------------------------------------------------

function SellRound({ api, n, k }: { api: RoundApi; n: number; k: number }) {
  const ids = useMemo(() => Array.from({ length: n }, (_, i) => `s${i}`), [n])
  const [sold, setSold] = useState<string[]>([])
  const done = sold.length === k
  const left = n - k

  useMount(() => void api.instruct(`Ada pembeli datang! Dia mau membeli ${numberWord(k)} ikan. Berikan ${numberWord(k)} ikan ke keranjang pembeli.`))

  const give = (id: string) => {
    if (sold.includes(id)) return false
    if (sold.length >= k) {
      api.mistake(`Pembeli hanya membeli ${numberWord(k)} ikan, ya.`)
      return false
    }
    const next = [...sold, id]
    setSold(next)
    api.sfx('drop')
    if (next.length === k) void api.say(`${numberWord(k)}. Terima kasih! Sekarang, sisa berapa ikan di tampah?`)
    else void api.say(numberWord(next.length))
    return true
  }
  const dnd = useDnd((item, zone) => (zone === 'buyer' ? give(item) : false))
  const hintFish = api.hint && !done ? ids.find((i) => !sold.includes(i)) : undefined
  const choices = useMemo(() => numberChoices(left, 3, { min: 0, max: 10 }), [left])

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <Equation parts={[n, '-', k, '=', done ? '?' : '…']} />
      <div className="flex w-full max-w-3xl items-center justify-center gap-4 sm:gap-10">
        <div className="relative aspect-square w-[170px] shrink-0 sm:w-[230px]">
          <Sprite src="/game/tray.webp" alt="Tampah" className="absolute inset-0 h-full w-full" />
          <div className="absolute inset-[16%] flex flex-wrap content-center items-center justify-center gap-0.5">
            {ids.map((id) =>
              sold.includes(id) ? (
                <div key={id} className="h-[30px] w-[42px] sm:h-[36px] sm:w-[50px]" />
              ) : (
                <Draggable key={id} dnd={dnd} id={id} label="Ikan" hint={hintFish === id} onTap={() => give(id)} className="h-[30px] w-[42px] rounded-lg sm:h-[36px] sm:w-[50px]">
                  <Fish />
                </Draggable>
              ),
            )}
          </div>
        </div>
        <DropZone dnd={dnd} id="buyer" label="Keranjang pembeli" hint={api.hint && !done} className="flex flex-col items-center rounded-3xl bg-white/80 p-2 shadow-[0_6px_0_rgba(0,0,0,0.08)]">
          <div className="h-16 w-16 sm:h-20 sm:w-20"><Emo>🧕</Emo></div>
          <div className="mt-1 flex min-h-[64px] w-[118px] flex-wrap content-center justify-center gap-0.5 rounded-b-3xl rounded-t-md border-[5px] border-[#b8743a] bg-[#fff2dc] p-1 sm:w-[140px]">
            {sold.map((id) => <Fish key={id} className="anim-pop-in h-[22px] w-[32px] object-contain" />)}
          </div>
          <span className="mt-1 text-sm font-extrabold">Pembeli · {sold.length}/{k}</span>
        </DropZone>
      </div>
      <div className={`transition-opacity ${done ? 'opacity-100' : 'pointer-events-none opacity-0'}`}>
        <NumberChoices api={api} choices={choices} answer={left} onCorrect={() => api.complete(`Betul! ${numberWord(n)} kurang ${numberWord(k)} sama dengan ${numberWord(left)}.`)} />
      </div>
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Cerita Kue (soal cerita bergambar)
// ---------------------------------------------------------------------------

type Story = { kind: 'add' | 'sub'; cake: 'klepon' | 'lapis'; x: number; y: number }

function storyText(s: Story) {
  const name = s.cake === 'klepon' ? 'kue klepon' : 'kue lapis'
  return s.kind === 'add'
    ? `Ning punya ${numberWord(s.x)} ${name}. Cak memberi ${numberWord(s.y)} lagi. Berapa ${name} Ning sekarang?`
    : `Di piring ada ${numberWord(s.x)} ${name}. Cak makan ${numberWord(s.y)}. Sisa berapa ${name}?`
}

function Cake({ cake, eaten }: { cake: Story['cake']; eaten?: boolean }) {
  return (
    <div className="relative h-11 w-11 sm:h-14 sm:w-14">
      <Sprite src={`/game/${cake}.webp`} alt={cake} className={`h-full w-full object-contain transition-all duration-500 ${eaten ? 'scale-75 opacity-25 grayscale' : ''}`} />
      {eaten && <span className="absolute inset-0 grid place-items-center text-xl font-extrabold text-[#b35d0a]">✕</span>}
    </div>
  )
}

function StoryRound({ api, stories }: { api: RoundApi; stories: Story[] }) {
  const [step, setStep] = useState(0)
  const s = stories[step]
  const answer = s.kind === 'add' ? s.x + s.y : s.x - s.y
  const choices = useMemo(() => numberChoices(answer, 3, { min: 0, max: 12 }), [answer])

  useMount(() => void api.instruct(storyText(stories[0])))

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3">
      <div key={step} className="anim-pop-in w-full max-w-2xl rounded-[2rem] border-4 border-white bg-[#fffaf1] p-4 shadow-[0_8px_0_rgba(0,0,0,0.1)]">
        <p className="mb-3 text-center text-lg font-bold leading-snug sm:text-xl">{storyText(s)}</p>
        <div className="flex flex-wrap items-center justify-center gap-3">
          {s.kind === 'add' ? (
            <>
              <div className="flex flex-wrap justify-center gap-1 rounded-2xl bg-white p-2">{Array.from({ length: s.x }, (_, i) => <Cake key={i} cake={s.cake} />)}</div>
              <Plus className="h-8 w-8 text-[var(--g-accent)]" strokeWidth={4} />
              <div className="flex flex-wrap justify-center gap-1 rounded-2xl bg-white p-2">{Array.from({ length: s.y }, (_, i) => <Cake key={i} cake={s.cake} />)}</div>
            </>
          ) : (
            <div className="flex flex-wrap justify-center gap-1 rounded-full bg-white px-4 py-3">
              {Array.from({ length: s.x }, (_, i) => <Cake key={i} cake={s.cake} eaten={i >= s.x - s.y} />)}
            </div>
          )}
        </div>
      </div>
      <NumberChoices
        key={`n${step}`}
        api={api}
        choices={choices}
        answer={answer}
        onCorrect={() => {
          const sentence = s.kind === 'add'
            ? `Betul! ${numberWord(s.x)} tambah ${numberWord(s.y)} sama dengan ${numberWord(answer)}.`
            : `Betul! ${numberWord(s.x)} kurang ${numberWord(s.y)} sama dengan ${numberWord(answer)}.`
          if (step < stories.length - 1) {
            void api.good(sentence).then(() =>
              api.after(300, () => {
                setStep(step + 1)
                void api.instruct(storyText(stories[step + 1]))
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
  const a = randInt(2, 5)
  const b = randInt(1, Math.min(5, 10 - a))
  const n = randInt(5, 9)
  const k = randInt(1, Math.min(4, n - 2))
  const firstCake = Math.random() < 0.5 ? 'klepon' : 'lapis'
  const x1 = randInt(2, 5)
  const sub = randInt(5, 8)
  const stories: Story[] = [
    { kind: 'add', cake: firstCake, x: x1, y: randInt(1, Math.min(4, 9 - x1)) },
    { kind: 'sub', cake: firstCake === 'klepon' ? 'lapis' : 'klepon', x: sub, y: randInt(1, Math.min(4, sub - 1)) },
  ]
  return [
    { id: 'merge', title: 'Gabung Ikan', render: (api) => <MergeRound api={api} a={a} b={b} /> },
    { id: 'sell', title: 'Ikan Terjual', render: (api) => <SellRound api={api} n={n} k={k} /> },
    { id: 'story', title: 'Cerita Kue', render: (api) => <StoryRound api={api} stories={stories} /> },
  ]
}

export default function Unit1Level2() {
  return (
    <GameShell
      levelId="u1-l2"
      mascot="ning"
      theme={THEMES.market}
      scenery={<MarketScenery />}
      cover={<Sprite src="/game/market.webp" alt="Pasar Ikan Kenjeran" className="h-full w-full object-cover" />}
      intro="Halo, aku Ning! Ayo ke Pasar Ikan Kenjeran. Kita bantu pedagang menggabungkan dan menjual ikan sambil berhitung."
      createRounds={createRounds}
    />
  )
}
