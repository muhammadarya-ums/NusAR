'use client'

import Link from 'next/link'
import { Play, Star } from 'lucide-react'
import AppShell, { ShellCard } from '@/components/shell/AppShell'
import { UNITS } from '@/lib/catalog'
import { useActiveProfile } from '@/lib/store'

const UNIT_TONE = ['bg-teal-500', 'bg-blue-500', 'bg-orange-500']

export default function QuizzesPage() {
  const profile = useActiveProfile()
  return (
    <AppShell eyebrow="PERMAINAN" title="Ayo" titleEm="Bermain." topTitle="Permainan" topSubtitle="9 level, 3 unit">
      {UNITS.map((unit, ui) => (
        <ShellCard key={unit.number}>
          <p className="text-xs font-black uppercase tracking-widest text-slate-400">Unit {unit.number}</p>
          <h2 className="mb-4 text-xl font-black text-slate-800">{unit.title}</h2>
          <div className="grid gap-3 sm:grid-cols-3">
            {unit.levels.map((level) => {
              const r = profile.levels[level.id]
              return (
                <Link key={level.id} href={level.path} className="flex items-center gap-3 rounded-2xl bg-slate-50 p-3 transition active:scale-[.98] sm:flex-col sm:items-start">
                  <span className={`grid h-12 w-12 shrink-0 place-items-center rounded-2xl text-xl font-black text-white ${UNIT_TONE[ui]}`}>{level.number}</span>
                  <span className="min-w-0 flex-1">
                    <strong className="block leading-tight text-slate-800">{level.game}</strong>
                    <span className="text-xs text-slate-500">{level.title} · {level.place}</span>
                    <span className="mt-1 flex">
                      {[1, 2, 3].map((n) => (
                        <Star key={n} size={16} className={n <= (r?.bestStars ?? 0) ? 'fill-amber-400 text-amber-500' : 'text-slate-300'} />
                      ))}
                    </span>
                  </span>
                  <span className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-white text-teal-600 shadow sm:self-end">
                    <Play size={18} className="fill-current" />
                  </span>
                </Link>
              )
            })}
          </div>
        </ShellCard>
      ))}
    </AppShell>
  )
}
