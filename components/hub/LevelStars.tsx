'use client'

import { Star } from 'lucide-react'
import type { LevelId } from '@/lib/catalog'
import { useActiveProfile } from '@/lib/store'

/**
 * Penanda kecil di pojok kartu level: muncul hanya bila level pernah
 * diselesaikan (E-Modul O.1: level yang sudah diakses diberi tanda).
 */
export default function LevelStars({ id }: { id: LevelId }) {
  const record = useActiveProfile().levels[id]
  if (!record || record.completions === 0) return null
  return (
    <span
      className="absolute right-3 top-3 flex items-center gap-0.5 rounded-full bg-white/95 px-2 py-1 shadow-sm"
      aria-label={`Sudah selesai, ${record.bestStars} bintang`}
    >
      {[1, 2, 3].map((n) => (
        <Star key={n} className={`h-4 w-4 ${n <= record.bestStars ? 'fill-[#ffd640] text-[#e8a400]' : 'fill-slate-200 text-slate-300'}`} strokeWidth={1.8} />
      ))}
    </span>
  )
}
