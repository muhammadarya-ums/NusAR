'use client'

import { useMemo } from 'react'
import { Star } from 'lucide-react'

const CONFETTI_COLORS = ['#ffd640', '#18a7a2', '#f2643a', '#3b91ca', '#7fbe5b', '#e95fa4', '#ffffff']

/** Hujan konfeti ringan berbasis CSS (tanpa canvas) untuk layar hasil. */
export function Confetti({ count = 42 }: { count?: number }) {
  const pieces = useMemo(
    () =>
      Array.from({ length: count }, (_, i) => ({
        left: Math.random() * 100,
        color: CONFETTI_COLORS[i % CONFETTI_COLORS.length],
        dx: `${(Math.random() - 0.5) * 30}vw`,
        rot: `${Math.round((Math.random() - 0.5) * 1080)}deg`,
        dur: `${2.4 + Math.random() * 1.8}s`,
        delay: `${Math.random() * 0.8}s`,
        round: Math.random() > 0.6,
      })),
    [count],
  )
  return (
    <div className="pointer-events-none absolute inset-0 z-[70] overflow-hidden" aria-hidden="true">
      {pieces.map((p, i) => (
        <span
          key={i}
          className="g-confetti-piece"
          style={{
            left: `${p.left}%`,
            background: p.color,
            borderRadius: p.round ? '999px' : '3px',
            ['--cx' as string]: p.dx,
            ['--cr' as string]: p.rot,
            ['--cd' as string]: p.dur,
            ['--cdelay' as string]: p.delay,
          }}
        />
      ))}
    </div>
  )
}

/** Percikan bintang dari tengah elemen induk (posisi relative). */
export function StarBurst({ count = 10 }: { count?: number }) {
  const pieces = useMemo(
    () =>
      Array.from({ length: count }, (_, i) => {
        const angle = (i / count) * Math.PI * 2 + Math.random() * 0.4
        const dist = 80 + Math.random() * 70
        return { bx: `${Math.cos(angle) * dist}px`, by: `${Math.sin(angle) * dist}px`, size: 16 + Math.random() * 14 }
      }),
    [count],
  )
  return (
    <div className="pointer-events-none absolute inset-0 z-50" aria-hidden="true">
      {pieces.map((p, i) => (
        <span
          key={i}
          className="g-burst-piece"
          style={{ ['--bx' as string]: p.bx, ['--by' as string]: p.by, width: p.size, height: p.size }}
        >
          <Star className="h-full w-full fill-[#ffd640] text-[#f5b50a]" strokeWidth={1.5} />
        </span>
      ))}
    </div>
  )
}
