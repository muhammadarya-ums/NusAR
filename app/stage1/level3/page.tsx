'use client'

/**
 * Unit 1 · Level 3 — "Pengrajin Batik Semanggi" (Berhitung Berkelompok)
 * Indikator: total dua kelompok isi 4 & menyusun kain sesuai jumlah yang diminta.
 *
 * Ronde 1  Cap Daun    : cap 4 daun menjadi satu motif semanggi.
 * Ronde 2  Hitung Daun : hitung daun 2–3 motif dengan lompat empat.
 * Ronde 3  Susun Kain  : cap motif sampai jumlah daun sesuai pesanan (8/12/16).
 */
import { useMemo, useState, type ReactNode } from 'react'
import { CheckCircle2, Stamp } from 'lucide-react'
import GameShell from '@/components/game/GameShell'
import { Semanggi, Sprite } from '@/components/game/art'
import { NumberChoices } from '@/components/game/mechanics'
import { BatikScenery, THEMES } from '@/components/game/scenery'
import type { RoundApi, RoundDef } from '@/components/game/types'
import { numberWord, randInt, shuffle } from '@/lib/game/scoring'
import { useMount } from '@/lib/hooks'

function Cloth({ children, className }: { children: ReactNode; className?: string }) {
  return (
    <div
      className={`relative rounded-[1.6rem] border-[6px] border-[#7a3f0c] p-3 shadow-[0_8px_0_rgba(0,0,0,0.15)] ${className ?? ''}`}
      style={{
        background:
          'repeating-linear-gradient(45deg, rgba(122,63,12,.10) 0 6px, transparent 6px 16px), linear-gradient(#fff6e3, #fbe8c6)',
      }}
    >
      <div className="pointer-events-none absolute inset-1.5 rounded-[1.1rem] border-2 border-dashed border-[#b5651d]/50" />
      {children}
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 1 — Cap Daun
// ---------------------------------------------------------------------------

function StampRound({ api }: { api: RoundApi }) {
  const [leaves, setLeaves] = useState(0)
  const full = leaves === 4

  useMount(() => void api.instruct('Ayo membatik! Ketuk tombol cap untuk mengecap daun semanggi satu per satu.'))

  const stamp = () => {
    if (full) return
    const next = leaves + 1
    setLeaves(next)
    api.sfx('stamp')
    if (next === 4) void api.say('Empat. Motif semanggi jadi! Satu motif punya berapa daun?')
    else void api.say(numberWord(next))
  }

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3">
      <Cloth className="grid aspect-square w-[min(62vw,260px)] place-items-center">
        <div key={leaves} className={leaves ? 'anim-pop h-[85%] w-[85%]' : 'h-[85%] w-[85%]'}>
          <Semanggi leaves={leaves} />
        </div>
      </Cloth>
      {!full ? (
        <button type="button" onClick={stamp} className={`g-btn g-btn-gold text-xl ${api.hint ? 'hint-glow' : ''}`}>
          <Stamp className="h-7 w-7" /> Cap Daun ({leaves}/4)
        </button>
      ) : (
        <NumberChoices api={api} choices={[3, 4, 5]} answer={4} onCorrect={() => api.complete('Betul! Satu motif semanggi punya empat daun.')} />
      )}
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 2 — Hitung Daun (lompat empat)
// ---------------------------------------------------------------------------

function CountRound({ api, motifs }: { api: RoundApi; motifs: number }) {
  const [counted, setCounted] = useState<number[]>([])
  const total = motifs * 4
  const choices = useMemo(() => shuffle([total - 4, total, total + 4]).sort((a, b) => a - b), [total])

  useMount(() =>
    void api.instruct(`Ada ${numberWord(motifs)} motif semanggi. Setiap motif punya empat daun. Ketuk motifnya untuk menghitung empat-empat, lalu pilih jumlah semua daunnya.`),
  )

  const tap = (i: number) => {
    if (counted.includes(i)) return
    const next = [...counted, i]
    setCounted(next)
    api.sfx('pop')
    void api.say(numberWord(next.length * 4))
  }

  return (
    <div className="flex w-full flex-col items-center justify-center gap-4 px-3">
      <Cloth className="flex flex-wrap justify-center gap-3 sm:gap-5">
        {Array.from({ length: motifs }, (_, i) => {
          const order = counted.indexOf(i)
          return (
            <button key={i} type="button" onClick={() => tap(i)} aria-label={`Motif ${i + 1}`} className={`relative h-[104px] w-[104px] rounded-full active:scale-95 sm:h-[130px] sm:w-[130px] ${api.hint && order < 0 ? 'hint-ring' : ''}`}>
              <Semanggi highlight={order >= 0} />
              {order >= 0 && (
                <span className="anim-pop-in absolute -right-1 -top-1 grid h-10 w-10 place-items-center rounded-full border-[3px] border-white bg-[#ffd640] text-lg font-extrabold text-[#5b3b00] shadow">
                  {(order + 1) * 4}
                </span>
              )}
            </button>
          )
        })}
      </Cloth>
      <NumberChoices api={api} choices={choices} answer={total} onCorrect={() => api.complete(`Betul! ${numberWord(motifs)} kelompok empat daun ada ${numberWord(total)} daun.`)} />
    </div>
  )
}

// ---------------------------------------------------------------------------
// Ronde 3 — Susun Kain sesuai pesanan
// ---------------------------------------------------------------------------

function OrderRound({ api, target }: { api: RoundApi; target: number }) {
  const [motifs, setMotifs] = useState<number[]>([])
  const [nextId, setNextId] = useState(0)
  const leaves = motifs.length * 4
  const need = target / 4

  useMount(() => void api.instruct(`Ada pesanan kain dengan ${numberWord(target)} daun semanggi. Cap motif sampai daunnya ${numberWord(target)}, lalu tekan Selesai.`))

  const add = () => {
    if (motifs.length >= 5) return
    setMotifs([...motifs, nextId])
    setNextId(nextId + 1)
    api.sfx('stamp')
    void api.say(numberWord(leaves + 4))
  }
  const remove = (id: number) => {
    setMotifs(motifs.filter((m) => m !== id))
    api.sfx('drop')
    void api.say(`Motif dihapus. Sekarang ${numberWord(leaves - 4)} daun.`)
  }
  const finish = () => {
    api.tap()
    if (leaves === target) api.complete(`Kain selesai! ${numberWord(need)} motif, ${numberWord(target)} daun. Pembeli senang sekali!`)
    else if (leaves < target) api.mistake(`Baru ${numberWord(leaves)} daun. Tambah motif lagi, ya.`)
    else api.mistake(`Ada ${numberWord(leaves)} daun, kebanyakan. Ketuk motif untuk menghapus.`)
  }

  return (
    <div className="flex w-full flex-col items-center justify-center gap-3 px-3">
      <div className="flex items-center gap-3 rounded-2xl border-4 border-[#7a3f0c] bg-[#fff6e3] px-4 py-1.5 shadow-[0_5px_0_#5a2e08]">
        <span className="text-sm font-extrabold uppercase text-[#7a3f0c]">Pesanan</span>
        <span className="text-3xl font-extrabold">{target}</span>
        <span className="h-8 w-8"><Semanggi leaves={1} /></span>
        <span className="text-sm font-extrabold uppercase text-[#7a3f0c]">daun</span>
      </div>
      <Cloth className="flex min-h-[150px] w-full max-w-2xl flex-wrap content-center items-center justify-center gap-2 sm:gap-4">
        {motifs.length === 0 && <p className="font-bold text-[#7a3f0c]/60">Kain masih kosong</p>}
        {motifs.map((id, i) => (
          <button key={id} type="button" onClick={() => remove(id)} aria-label="Hapus motif" className={`anim-pop-in relative h-[84px] w-[84px] rounded-full sm:h-[104px] sm:w-[104px] ${api.hint && leaves > target && i === motifs.length - 1 ? 'hint-ring' : ''}`}>
            <Semanggi />
            <span className="absolute -bottom-1 left-1/2 -translate-x-1/2 rounded-full bg-[#2f9e5b] px-2 text-xs font-extrabold text-white">{(i + 1) * 4}</span>
          </button>
        ))}
      </Cloth>
      <div className="flex flex-wrap items-center justify-center gap-3">
        <span className="rounded-full bg-white px-4 py-2 text-lg font-extrabold shadow">Daun: {leaves}</span>
        <button type="button" onClick={add} disabled={motifs.length >= 5} className={`g-btn g-btn-gold ${api.hint && leaves < target ? 'hint-glow' : ''}`}>
          <Stamp className="h-6 w-6" /> Cap Motif
        </button>
        <button type="button" onClick={finish} className={`g-btn ${api.hint && leaves === target ? 'hint-glow' : ''}`}>
          <CheckCircle2 className="h-6 w-6" /> Selesai
        </button>
      </div>
    </div>
  )
}

// ---------------------------------------------------------------------------

function createRounds(): RoundDef[] {
  const motifs = randInt(2, 3)
  const target = [8, 12, 16][randInt(0, 2)]
  return [
    { id: 'stamp', title: 'Cap Daun', render: (api) => <StampRound api={api} /> },
    { id: 'count', title: 'Hitung Daun', render: (api) => <CountRound api={api} motifs={motifs} /> },
    { id: 'order', title: 'Susun Kain', render: (api) => <OrderRound api={api} target={target} /> },
  ]
}

export default function Unit1Level3() {
  return (
    <GameShell
      levelId="u1-l3"
      mascot="ning"
      theme={THEMES.batik}
      scenery={<BatikScenery />}
      cover={<Sprite src="/game/batik.webp" alt="Batik Semanggi Surabaya" className="h-full w-full object-cover" />}
      intro="Ini sanggar Batik Semanggi! Daun semanggi punya empat helai. Ayo jadi pengrajin batik dan berhitung empat-empat."
      createRounds={createRounds}
    />
  )
}
