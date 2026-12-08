'use client'

/**
 * Mekanik permainan yang dapat dipakai ulang lintas level:
 * - ChoiceGrid / NumberChoices : pilih jawaban
 * - useDnd + Draggable + DropZone : seret-lepas (pointer events) + alternatif ketuk
 * - SequenceBoard : menyusun kartu berurutan
 * - GridMaze : berjalan di peta petak dengan tombol panah besar
 * - HazardScene : mencari titik bahaya di sebuah adegan
 *
 * Semua mekanik mendukung mode bantuan (`api.hint`) dan target sentuh ≥ 48px.
 */
import {
  useCallback, useEffect, useLayoutEffect, useMemo, useRef, useState,
  type CSSProperties, type KeyboardEvent as ReactKeyboardEvent, type PointerEvent as ReactPointerEvent, type ReactNode,
} from 'react'
import { ArrowDown, ArrowLeft, ArrowRight, ArrowUp, Check, TriangleAlert } from 'lucide-react'
import type { RoundApi } from './types'

// ======================================================================
// Ukuran elemen (untuk tata letak responsif)
// ======================================================================

export function useElementSize<T extends HTMLElement>() {
  const ref = useRef<T>(null)
  const [size, setSize] = useState({ width: 0, height: 0 })
  useLayoutEffect(() => {
    const el = ref.current
    if (!el) return
    const update = () => setSize({ width: el.clientWidth, height: el.clientHeight })
    update()
    const ro = new ResizeObserver(update)
    ro.observe(el)
    return () => ro.disconnect()
  }, [])
  return [ref, size] as const
}

// ======================================================================
// Pilihan jawaban
// ======================================================================

export type OptionState = 'idle' | 'correct' | 'wrong' | 'dim'

export interface ChoiceGridProps<T> {
  api: RoundApi
  options: T[]
  getKey: (o: T) => string | number
  isCorrect: (o: T) => boolean
  renderOption: (o: T, state: OptionState) => ReactNode
  onCorrect: (o: T) => void
  wrongText?: (o: T) => string | undefined
  /** Ucapkan label opsi saat diketuk (membantu anak yang belum lancar membaca). */
  speakLabel?: (o: T) => string | undefined
  className?: string
  optionClassName?: string
  optionStyle?: (o: T) => CSSProperties
  ariaLabel?: (o: T) => string
  /** Elemen tambahan di dalam grid (mis. penanda di tengah). */
  extra?: ReactNode
  style?: CSSProperties
}

export function ChoiceGrid<T>({
  api, options, getKey, isCorrect, renderOption, onCorrect, wrongText, className, optionClassName, optionStyle, ariaLabel, extra, style,
}: ChoiceGridProps<T>) {
  const [wrong, setWrong] = useState<string | number | null>(null)
  const [solved, setSolved] = useState<string | number | null>(null)

  const choose = (o: T) => {
    if (solved !== null) return
    const key = getKey(o)
    if (isCorrect(o)) {
      setSolved(key)
      setWrong(null)
      onCorrect(o)
    } else {
      setWrong(key)
      api.mistake(wrongText?.(o))
      api.after(750, () => setWrong((w) => (w === key ? null : w)))
    }
  }

  return (
    <div className={className ?? 'grid grid-cols-3 gap-3 sm:gap-4'} style={style} role="group">
      {extra}
      {options.map((o) => {
        const key = getKey(o)
        const state: OptionState = solved === key ? 'correct' : solved !== null ? 'dim' : wrong === key ? 'wrong' : 'idle'
        const showHint = api.hint && solved === null && isCorrect(o)
        return (
          <button
            key={key}
            type="button"
            onClick={() => choose(o)}
            aria-label={ariaLabel?.(o)}
            style={optionStyle?.(o)}
            className={`g-card ${optionClassName ?? ''} ${state === 'correct' ? 'is-correct' : ''} ${state === 'wrong' ? 'is-wrong' : ''} ${state === 'dim' ? 'is-dim' : ''} ${showHint ? 'hint-ring hint-glow' : ''}`}
          >
            {renderOption(o, state)}
            {state === 'correct' && (
              <span className="absolute -right-2 -top-2 grid h-9 w-9 place-items-center rounded-full bg-[#34c26b] text-white shadow-md anim-pop-in">
                <Check className="h-6 w-6" strokeWidth={4} />
              </span>
            )}
          </button>
        )
      })}
    </div>
  )
}

export function NumberChoices({
  api, choices, answer, onCorrect, wrongText, className,
}: {
  api: RoundApi
  choices: number[]
  answer: number
  onCorrect: () => void
  wrongText?: (n: number) => string | undefined
  className?: string
}) {
  return (
    <ChoiceGrid
      api={api}
      options={choices}
      getKey={(n) => n}
      isCorrect={(n) => n === answer}
      onCorrect={onCorrect}
      wrongText={wrongText}
      ariaLabel={(n) => `Angka ${n}`}
      className={className ?? 'flex flex-wrap justify-center gap-3 sm:gap-4'}
      optionClassName="h-[76px] w-[76px] sm:h-[92px] sm:w-[92px]"
      renderOption={(n) => <span className="text-4xl font-extrabold sm:text-5xl">{n}</span>}
    />
  )
}

// ======================================================================
// Seret & lepas
// ======================================================================

/** Kembalikan true bila benda diterima zona; false → benda kembali ke tempat asal. */
export type DropHandler = (itemId: string, zoneId: string) => boolean

export interface Dnd {
  selected: string | null
  over: string | null
  select: (id: string | null) => void
  setOver: (id: string | null) => void
  drop: DropHandler
}

export function useDnd(onDrop: DropHandler): Dnd {
  const [selected, setSelected] = useState<string | null>(null)
  const [over, setOver] = useState<string | null>(null)
  const ref = useRef(onDrop)
  ref.current = onDrop
  return useMemo(
    () => ({ selected, over, select: setSelected, setOver, drop: (item, zone) => ref.current(item, zone) }),
    [selected, over],
  )
}

function zoneAt(x: number, y: number, self: HTMLElement | null): string | null {
  for (const el of document.elementsFromPoint(x, y)) {
    if (self && self.contains(el)) continue
    const zone = (el as HTMLElement).closest<HTMLElement>('[data-dropzone]')
    if (zone) return zone.dataset.dropzone ?? null
  }
  return null
}

export function Draggable({
  dnd, id, children, className, style, disabled, onTap, hint, label,
}: {
  dnd: Dnd
  id: string
  children: ReactNode
  className?: string
  style?: CSSProperties
  disabled?: boolean
  /** Bila diisi, ketukan langsung menjalankan aksi ini (bukan memilih). */
  onTap?: () => void
  hint?: boolean
  label?: string
}) {
  const ref = useRef<HTMLDivElement>(null)
  const drag = useRef<{ x: number; y: number; moved: boolean } | null>(null)
  const [offset, setOffset] = useState({ x: 0, y: 0 })
  const [dragging, setDragging] = useState(false)
  const [returning, setReturning] = useState(false)

  const onPointerDown = (e: ReactPointerEvent<HTMLDivElement>) => {
    if (disabled || (e.pointerType === 'mouse' && e.button !== 0)) return
    try {
      e.currentTarget.setPointerCapture(e.pointerId)
    } catch {
      /* pointer sintetis / tidak didukung */
    }
    drag.current = { x: e.clientX, y: e.clientY, moved: false }
    setReturning(false)
  }
  const onPointerMove = (e: ReactPointerEvent<HTMLDivElement>) => {
    const d = drag.current
    if (!d) return
    const dx = e.clientX - d.x
    const dy = e.clientY - d.y
    if (!d.moved && Math.hypot(dx, dy) > 10) {
      d.moved = true
      setDragging(true)
      dnd.select(null)
    }
    if (d.moved) {
      setOffset({ x: dx, y: dy })
      const z = zoneAt(e.clientX, e.clientY, ref.current)
      if (z !== dnd.over) dnd.setOver(z)
    }
  }
  const finish = (e: ReactPointerEvent<HTMLDivElement>, cancelled = false) => {
    const d = drag.current
    drag.current = null
    if (!d) return
    if (d.moved) {
      const zone = cancelled ? null : zoneAt(e.clientX, e.clientY, ref.current)
      dnd.setOver(null)
      setDragging(false)
      const ok = zone ? dnd.drop(id, zone) : false
      setReturning(!ok)
      setOffset({ x: 0, y: 0 })
    } else if (!cancelled) {
      if (onTap) onTap()
      else dnd.select(dnd.selected === id ? null : id)
    }
  }

  const selected = dnd.selected === id
  return (
    <div
      ref={ref}
      role="button"
      tabIndex={disabled ? -1 : 0}
      aria-label={label}
      aria-pressed={selected}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={(e) => finish(e)}
      onPointerCancel={(e) => finish(e, true)}
      onClick={(e) => e.stopPropagation()}
      onKeyDown={(e: ReactKeyboardEvent) => {
        if (e.key === 'Enter' || e.key === ' ') {
          e.preventDefault()
          if (onTap) onTap()
          else dnd.select(selected ? null : id)
        }
      }}
      className={`g-draggable relative ${dragging ? 'is-dragging' : ''} ${selected ? 'g-selected' : ''} ${hint && !dragging ? 'hint-ring' : ''} ${className ?? ''}`}
      style={{
        ...style,
        transform: dragging ? `translate(${offset.x}px, ${offset.y}px) scale(1.1)` : style?.transform,
        transition: returning ? 'transform .35s cubic-bezier(.2,.9,.3,1.3)' : dragging ? 'none' : 'transform .15s ease',
        zIndex: dragging ? 60 : style?.zIndex,
        opacity: disabled ? 0.5 : style?.opacity,
      }}
    >
      {children}
    </div>
  )
}

export function DropZone({
  dnd, id, children, className, style, hint, label,
}: {
  dnd: Dnd
  id: string
  children?: ReactNode
  className?: string
  style?: CSSProperties
  hint?: boolean
  label?: string
}) {
  return (
    <div
      data-dropzone={id}
      role="button"
      aria-label={label}
      tabIndex={dnd.selected ? 0 : -1}
      onClick={() => {
        if (dnd.selected) {
          const item = dnd.selected
          dnd.select(null)
          dnd.drop(item, id)
        }
      }}
      onKeyDown={(e) => {
        if ((e.key === 'Enter' || e.key === ' ') && dnd.selected) {
          e.preventDefault()
          const item = dnd.selected
          dnd.select(null)
          dnd.drop(item, id)
        }
      }}
      className={`g-dropzone relative ${dnd.over === id ? 'is-over' : ''} ${dnd.selected ? 'g-zone-armed' : ''} ${hint ? 'hint-glow' : ''} ${className ?? ''}`}
      style={style}
    >
      {children}
    </div>
  )
}

// ======================================================================
// Menyusun kartu berurutan
// ======================================================================

export interface SeqCard {
  id: string
  /** Posisi benar, mulai 0. */
  order: number
  label: string
  art: ReactNode
}

const ORDINAL = ['Pertama', 'Kedua', 'Ketiga', 'Keempat', 'Kelima']

export function SequenceBoard({
  api, cards, onSolved, wrongText,
}: {
  api: RoundApi
  /** Urutan tampil di bawah (sudah diacak oleh pemanggil). */
  cards: SeqCard[]
  onSolved: () => void
  wrongText?: string
}) {
  const [placed, setPlaced] = useState<(string | null)[]>(() => cards.map(() => null))
  const [bump, setBump] = useState<string | null>(null)
  const byId = useMemo(() => new Map(cards.map((c) => [c.id, c])), [cards])
  const nextSlot = placed.indexOf(null)

  const place = (cardId: string, slot: number): boolean => {
    const card = byId.get(cardId)
    if (!card || placed[slot] !== null || placed.includes(cardId)) return false
    if (card.order !== slot) {
      setBump(cardId)
      api.after(600, () => setBump(null))
      api.mistake(wrongText ?? (slot === nextSlot ? `Hmm, apa yang terjadi ${ORDINAL[slot].toLowerCase()}?` : 'Isi kotak nomor kecil dulu, ya.'))
      return false
    }
    const next = placed.slice()
    next[slot] = cardId
    setPlaced(next)
    api.sfx('pop')
    if (next.every(Boolean)) {
      onSolved()
    } else {
      void api.say(`${ORDINAL[slot]}: ${card.label}.`, 'good')
    }
    return true
  }

  const dnd = useDnd((item, zone) => place(item, Number(zone.replace('slot-', ''))))
  const pool = cards.filter((c) => !placed.includes(c.id))
  const hintCard = api.hint ? cards.find((c) => c.order === nextSlot)?.id : undefined

  return (
    <div className="g-seq flex w-full flex-col items-center gap-4 sm:gap-6">
      <div className="flex w-full flex-wrap items-stretch justify-center gap-2 sm:gap-4">
        {placed.map((cardId, slot) => {
          const card = cardId ? byId.get(cardId) : undefined
          return (
            <div key={slot} className="flex items-center gap-2 sm:gap-4">
              <DropZone
                dnd={dnd}
                id={`slot-${slot}`}
                label={`Kotak ${ORDINAL[slot]}`}
                hint={api.hint && slot === nextSlot}
                className={`g-slot flex w-[104px] flex-col items-center justify-center rounded-3xl border-4 border-dashed p-2 sm:w-[150px] ${card ? 'border-[#34c26b] bg-[#ecfff2]' : 'border-white/90 bg-white/55'}`}
              >
                <span className={`mb-1 grid h-8 w-8 place-items-center rounded-full text-base font-extrabold text-white ${card ? 'bg-[#34c26b]' : 'bg-[var(--g-accent)]'}`}>{slot + 1}</span>
                {card ? (
                  <div className="anim-pop-in flex flex-col items-center text-center">
                    <div className="g-seq-art h-16 w-16 sm:h-20 sm:w-20">{card.art}</div>
                    <p className="mt-1 text-xs font-extrabold leading-tight sm:text-sm">{card.label}</p>
                  </div>
                ) : (
                  <p className="text-xs font-bold opacity-60">{ORDINAL[slot]}</p>
                )}
              </DropZone>
              {slot < placed.length - 1 && <ArrowRight className="hidden h-6 w-6 shrink-0 opacity-50 sm:block" strokeWidth={3} />}
            </div>
          )
        })}
      </div>

      <div className="g-seq-pool flex min-h-[150px] flex-wrap items-center justify-center gap-3 sm:gap-4">
        {pool.map((card) => (
          <Draggable
            key={card.id}
            dnd={dnd}
            id={card.id}
            label={card.label}
            hint={hintCard === card.id}
            onTap={() => {
              api.tap()
              if (nextSlot >= 0) place(card.id, nextSlot)
            }}
            className={`g-card flex w-[112px] flex-col items-center p-2 text-center sm:w-[150px] ${bump === card.id ? 'anim-wobble' : ''}`}
          >
            <div className="g-seq-art h-16 w-16 sm:h-20 sm:w-20">{card.art}</div>
            <p className="mt-1 text-xs font-extrabold leading-tight sm:text-sm">{card.label}</p>
          </Draggable>
        ))}
      </div>
    </div>
  )
}

// ======================================================================
// Peta petak (labirin) dengan tombol arah
// ======================================================================

export type Dir = 'up' | 'down' | 'left' | 'right'
export type Pos = { r: number; c: number }

export const DIR_DELTA: Record<Dir, Pos> = { up: { r: -1, c: 0 }, down: { r: 1, c: 0 }, left: { r: 0, c: -1 }, right: { r: 0, c: 1 } }
export const DIR_WORD: Record<Dir, string> = { up: 'atas', down: 'bawah', left: 'kiri', right: 'kanan' }
const DIR_ICON: Record<Dir, typeof ArrowUp> = { up: ArrowUp, down: ArrowDown, left: ArrowLeft, right: ArrowRight }

export type CellCheck = { ok: true } | { ok: false; reason: 'wall' } | { ok: false; reason: 'danger'; message: string }

/** BFS jalur terpendek; mengembalikan daftar posisi setelah `from` hingga `to`. */
export function shortestPath(rows: number, cols: number, from: Pos, to: Pos, walkable: (p: Pos) => boolean): Pos[] {
  const key = (p: Pos) => p.r * cols + p.c
  const prev = new Map<number, number>()
  const queue: Pos[] = [from]
  const seen = new Set([key(from)])
  while (queue.length) {
    const cur = queue.shift()!
    if (cur.r === to.r && cur.c === to.c) break
    for (const d of Object.values(DIR_DELTA)) {
      const n = { r: cur.r + d.r, c: cur.c + d.c }
      if (n.r < 0 || n.c < 0 || n.r >= rows || n.c >= cols || seen.has(key(n)) || !walkable(n)) continue
      seen.add(key(n))
      prev.set(key(n), key(cur))
      queue.push(n)
    }
  }
  if (!seen.has(key(to))) return []
  const path: Pos[] = []
  let k = key(to)
  while (k !== key(from)) {
    path.unshift({ r: Math.floor(k / cols), c: k % cols })
    k = prev.get(k)!
  }
  return path
}

export function dirBetween(a: Pos, b: Pos): Dir {
  if (b.r < a.r) return 'up'
  if (b.r > a.r) return 'down'
  return b.c < a.c ? 'left' : 'right'
}

export interface GridMazeProps {
  api: RoundApi
  rows: number
  cols: number
  start: Pos
  goal: Pos
  /** Cek apakah petak boleh dimasuki. */
  check: (p: Pos) => CellCheck
  renderCell: (p: Pos) => ReactNode
  player: ReactNode
  goalNode: ReactNode
  onArrive: () => void
  /** Mode "ikuti instruksi": urutan arah yang harus ditekan. */
  route?: Dir[]
  /** Tampilkan panah besar arah berikutnya tanpa menunggu bantuan. */
  showGuide?: boolean
  /** Dipanggil saat sebuah kelompok arah baru dimulai (mis. untuk diucapkan). */
  onRouteStep?: (dir: Dir, steps: number) => void
  wrongDirText?: (expected: Dir) => string
}

export function GridMaze({
  api, rows, cols, start, goal, check, renderCell, player, goalNode, onArrive, route, showGuide, onRouteStep, wrongDirText,
}: GridMazeProps) {
  const [pos, setPos] = useState<Pos>(start)
  const [routeIdx, setRouteIdx] = useState(0)
  const [shake, setShake] = useState(0)
  const [done, setDone] = useState(false)
  const [box, size] = useElementSize<HTMLDivElement>()
  const announced = useRef(-1)

  const walkable = useCallback((p: Pos) => check(p).ok, [check])
  const hintPath = useMemo(
    () => (api.hint && !route && !done ? shortestPath(rows, cols, pos, goal, walkable) : []),
    [api.hint, route, done, rows, cols, pos, goal, walkable],
  )
  const expected: Dir | null = route ? route[routeIdx] ?? null : hintPath[0] ? dirBetween(pos, hintPath[0]) : null
  const guide = !done && expected && (showGuide || api.hint) ? expected : null

  // Umumkan kelompok arah berikutnya (mode ikuti instruksi).
  useEffect(() => {
    if (!route || !onRouteStep || done || routeIdx >= route.length) return
    if (routeIdx !== 0 && route[routeIdx] === route[routeIdx - 1]) return
    if (announced.current === routeIdx) return
    announced.current = routeIdx
    let steps = 0
    while (route[routeIdx + steps] === route[routeIdx]) steps++
    onRouteStep(route[routeIdx], steps)
  }, [route, routeIdx, onRouteStep, done])

  const move = useCallback(
    (dir: Dir) => {
      if (done) return
      if (route) {
        const want = route[routeIdx]
        if (dir !== want) {
          setShake((s) => s + 1)
          api.mistake(wrongDirText?.(want) ?? `Coba dengarkan lagi. Ayo ke ${DIR_WORD[want]}.`)
          return
        }
      }
      const d = DIR_DELTA[dir]
      const n = { r: pos.r + d.r, c: pos.c + d.c }
      const outside = n.r < 0 || n.c < 0 || n.r >= rows || n.c >= cols
      const res: CellCheck = outside ? { ok: false, reason: 'wall' } : check(n)
      if (!res.ok) {
        setShake((s) => s + 1)
        if (res.reason === 'danger') api.mistake(res.message)
        else api.sfx('bump')
        return
      }
      api.sfx('step')
      setPos(n)
      if (route) setRouteIdx((i) => i + 1)
      if (n.r === goal.r && n.c === goal.c) {
        setDone(true)
        onArrive()
      }
    },
    [api, check, cols, done, goal, onArrive, pos, route, routeIdx, rows, wrongDirText],
  )

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const map: Record<string, Dir> = { ArrowUp: 'up', ArrowDown: 'down', ArrowLeft: 'left', ArrowRight: 'right' }
      const dir = map[e.key]
      if (dir) {
        e.preventDefault()
        move(dir)
      }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [move])

  // Tata letak: D-pad di samping (layar lebar) atau di bawah (layar tegak).
  const side = size.width > size.height * 1.15
  const padSpace = side ? { w: 230, h: 0 } : { w: 0, h: 214 }
  const cell = Math.max(
    28,
    Math.floor(Math.min((size.width - padSpace.w - 8) / cols, (size.height - padSpace.h - 8) / rows, 96)),
  )

  const onCellTap = (p: Pos) => {
    const dr = p.r - pos.r
    const dc = p.c - pos.c
    if (Math.abs(dr) + Math.abs(dc) !== 1) return
    move(dirBetween(pos, p))
  }

  return (
    <div ref={box} className={`flex h-full w-full items-center justify-center gap-4 ${side ? 'flex-row' : 'flex-col'}`}>
      <div
        key={shake}
        className={`relative overflow-hidden rounded-3xl border-4 border-white shadow-[0_8px_0_rgba(0,0,0,0.12)] ${shake ? 'anim-wobble' : ''}`}
        style={{ width: cell * cols, height: cell * rows, display: 'grid', gridTemplateColumns: `repeat(${cols}, ${cell}px)`, gridTemplateRows: `repeat(${rows}, ${cell}px)` }}
      >
        {Array.from({ length: rows * cols }, (_, i) => {
          const p = { r: Math.floor(i / cols), c: i % cols }
          const onHint = hintPath.some((h) => h.r === p.r && h.c === p.c)
          return (
            <div key={i} className="relative" onClick={() => onCellTap(p)}>
              {renderCell(p)}
              {onHint && <span className="anim-twinkle absolute inset-[30%] rounded-full bg-[#ffd640] shadow-[0_0_12px_#ffd640]" />}
            </div>
          )
        })}
        <div className="pointer-events-none absolute grid place-items-center" style={{ width: cell, height: cell, left: goal.c * cell, top: goal.r * cell }}>
          <div className="anim-bob h-[90%] w-[90%]">{goalNode}</div>
        </div>
        <div
          className="pointer-events-none absolute grid place-items-center"
          style={{ width: cell, height: cell, transform: `translate(${pos.c * cell}px, ${pos.r * cell}px)`, transition: 'transform .22s cubic-bezier(.3,.8,.4,1.2)' }}
        >
          <div className="h-[92%] w-[92%]">{player}</div>
          {guide && (
            <GuideArrow dir={guide} size={cell} />
          )}
        </div>
      </div>
      <DPad onMove={move} highlight={guide} />
    </div>
  )
}

function GuideArrow({ dir, size }: { dir: Dir; size: number }) {
  const Icon = DIR_ICON[dir]
  const d = DIR_DELTA[dir]
  return (
    <div className="absolute grid place-items-center" style={{ width: size, height: size, transform: `translate(${d.c * size * 0.85}px, ${d.r * size * 0.85}px)` }}>
      <div className="anim-pop grid h-[80%] w-[80%] place-items-center rounded-full bg-[#ffd640] text-[#5b3b00] shadow-[0_0_18px_#ffd640]" style={{ animationIterationCount: 'infinite', animationDuration: '1s' }}>
        <Icon className="h-[70%] w-[70%]" strokeWidth={3.5} />
      </div>
    </div>
  )
}

export function DPad({ onMove, highlight }: { onMove: (d: Dir) => void; highlight: Dir | null }) {
  const btn = (dir: Dir, area: string) => {
    const Icon = DIR_ICON[dir]
    const on = highlight === dir
    return (
      <button
        type="button"
        aria-label={`Ke ${DIR_WORD[dir]}`}
        onClick={() => onMove(dir)}
        style={{ gridArea: area }}
        className={`g-btn !min-h-0 !p-0 !rounded-2xl h-[64px] w-[64px] ${on ? 'g-btn-gold hint-glow' : ''}`}
      >
        <Icon className="h-9 w-9" strokeWidth={3.5} />
      </button>
    )
  }
  return (
    <div className="grid shrink-0 gap-2" style={{ gridTemplateAreas: '". up ." "left . right" ". down ."', gridTemplateColumns: '64px 64px 64px', gridTemplateRows: '64px 64px 64px' }}>
      {btn('up', 'up')}
      {btn('left', 'left')}
      {btn('right', 'right')}
      {btn('down', 'down')}
    </div>
  )
}

// ======================================================================
// Mencari titik bahaya
// ======================================================================

export interface Hotspot {
  id: string
  /** Posisi & ukuran dalam persen terhadap adegan. */
  x: number
  y: number
  w: number
  h: number
  hazard: boolean
  label: string
  /** Kalimat yang diucapkan saat diketuk. */
  say: string
  art: ReactNode
}

export function HazardScene({
  api, spots, required, background, aspect = 16 / 10, onDone, onFound,
}: {
  api: RoundApi
  spots: Hotspot[]
  required: number
  background: ReactNode
  aspect?: number
  onDone: () => void
  onFound?: (found: number) => void
}) {
  const [found, setFound] = useState<string[]>([])
  const [checked, setChecked] = useState<string[]>([])
  const [wobble, setWobble] = useState<string | null>(null)
  const [box, size] = useElementSize<HTMLDivElement>()
  const done = found.length >= required
  const hintId = api.hint && !done ? spots.find((s) => s.hazard && !found.includes(s.id))?.id : undefined

  const width = Math.min(size.width, (size.height - 56) * aspect)

  const tapSpot = (s: Hotspot) => {
    if (done || found.includes(s.id)) return
    if (s.hazard) {
      const next = [...found, s.id]
      setFound(next)
      onFound?.(next.length)
      if (next.length >= required) onDone()
      else void api.good(s.say)
    } else {
      setWobble(s.id)
      api.after(600, () => setWobble(null))
      if (!checked.includes(s.id)) setChecked([...checked, s.id])
      api.mistake(s.say)
    }
  }

  return (
    <div ref={box} className="flex h-full w-full flex-col items-center justify-center gap-2">
      <div className="flex items-center gap-2 rounded-full bg-white/90 px-4 py-1.5 text-base font-extrabold shadow">
        <TriangleAlert className="h-5 w-5 text-[#e5484d]" />
        Ditemukan {found.length} / {required}
      </div>
      {width > 0 && (
        <div className="relative overflow-hidden rounded-3xl border-4 border-white shadow-[0_8px_0_rgba(0,0,0,0.12)]" style={{ width, height: width / aspect }}>
          <div className="absolute inset-0">{background}</div>
          {spots.map((s) => {
            const isFound = found.includes(s.id)
            return (
              <button
                key={s.id}
                type="button"
                aria-label={s.label}
                onClick={() => tapSpot(s)}
                className={`absolute rounded-2xl transition-transform active:scale-95 ${wobble === s.id ? 'anim-wobble' : ''} ${hintId === s.id ? 'hint-ring hint-glow' : ''}`}
                style={{ left: `${s.x}%`, top: `${s.y}%`, width: `${s.w}%`, height: `${s.h}%`, minWidth: 48, minHeight: 48 }}
              >
                <div className="h-full w-full">{s.art}</div>
                {isFound && (
                  <span className="anim-pop-in absolute -right-2 -top-2 grid h-9 w-9 place-items-center rounded-full border-[3px] border-white bg-[#e5484d] text-white shadow-lg">
                    <TriangleAlert className="h-5 w-5" strokeWidth={3} />
                  </span>
                )}
                {isFound && <span className="pointer-events-none absolute inset-0 rounded-2xl border-4 border-[#e5484d]" />}
              </button>
            )
          })}
        </div>
      )}
    </div>
  )
}
