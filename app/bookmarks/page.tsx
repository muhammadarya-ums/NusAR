'use client'

import Link from 'next/link'
import { Play, Star } from 'lucide-react'
import AppShell, { ShellCard } from '@/components/shell/AppShell'
import { LEVELS } from '@/lib/catalog'
import { formatHistoryTime, useActiveProfile } from '@/lib/store'
import { useMounted } from '@/lib/hooks'

export default function BookmarksPage() {
  const profile = useActiveProfile()
  const mounted = useMounted()
  const played = LEVELS.filter((l) => profile.levels[l.id]?.lastPlayedAt).sort(
    (a, b) => (profile.levels[b.id]!.lastPlayedAt ?? 0) - (profile.levels[a.id]!.lastPlayedAt ?? 0),
  )
  const notYet = LEVELS.filter((l) => !profile.levels[l.id]?.completions)
  const now = Date.now()

  return (
    <AppShell eyebrow="LANJUTKAN" title="Main" titleEm="Lagi." topTitle="Bookmarks" topSubtitle="Lanjutkan belajarmu">
      <ShellCard>
        <h2 className="mb-3 text-xl font-black text-slate-800">Terakhir dimainkan</h2>
        {!mounted || played.length === 0 ? (
          <p className="text-slate-500">Belum ada level yang dimainkan. Yuk mulai dari Unit 1!</p>
        ) : (
          <div className="flex flex-col gap-3">
            {played.slice(0, 5).map((level) => {
              const r = profile.levels[level.id]!
              return (
                <Link key={level.id} href={level.path} className="flex items-center gap-3 rounded-2xl bg-slate-50 p-3 active:scale-[.99]">
                  <span className="min-w-0 flex-1">
                    <strong className="block text-slate-800">{level.game}</strong>
                    <span className="text-xs text-slate-500">Unit {level.unit} · Level {level.number} · {formatHistoryTime({ at: r.lastPlayedAt }, now)}</span>
                    <span className="mt-1 flex">
                      {[1, 2, 3].map((n) => <Star key={n} size={16} className={n <= r.bestStars ? 'fill-amber-400 text-amber-500' : 'text-slate-300'} />)}
                    </span>
                  </span>
                  <span className="grid h-12 w-12 place-items-center rounded-full bg-teal-500 text-white shadow"><Play size={20} className="fill-current" /></span>
                </Link>
              )
            })}
          </div>
        )}
      </ShellCard>
      {mounted && notYet.length > 0 && (
        <ShellCard>
          <h2 className="mb-3 text-xl font-black text-slate-800">Belum diselesaikan</h2>
          <div className="flex flex-wrap gap-2">
            {notYet.map((level) => (
              <Link key={level.id} href={level.path} className="min-h-[44px] rounded-full bg-slate-100 px-4 py-2.5 text-sm font-bold text-slate-700">
                U{level.unit}·L{level.number} {level.game}
              </Link>
            ))}
          </div>
        </ShellCard>
      )}
    </AppShell>
  )
}
