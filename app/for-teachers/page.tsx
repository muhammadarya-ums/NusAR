'use client'

import { useMemo, useState } from 'react'
import Link from 'next/link'
import { ClipboardList, Star } from 'lucide-react'
import AppShell, { ShellCard } from '@/components/shell/AppShell'
import { UNITS } from '@/lib/catalog'
import { RUBRIC_LABELS, rubricFromStars } from '@/lib/game/scoring'
import { GUEST_KEY, useAppState } from '@/lib/store'

function formatDuration(ms: number | null) {
  if (ms === null) return '–'
  const s = Math.round(ms / 1000)
  return s < 60 ? `${s} dtk` : `${Math.floor(s / 60)} mnt ${s % 60} dtk`
}

export default function ForTeachersPage() {
  const state = useAppState()
  const keys = useMemo(
    () =>
      Object.keys(state.profiles).sort((a, b) => {
        if (a === GUEST_KEY) return 1
        if (b === GUEST_KEY) return -1
        return state.profiles[a].name.localeCompare(state.profiles[b].name)
      }),
    [state.profiles],
  )
  const [selected, setSelected] = useState<string | null>(null)
  const key = selected && state.profiles[selected] ? selected : (state.activeProfile ?? keys[0])
  const profile = state.profiles[key]

  return (
    <AppShell eyebrow="UNTUK GURU" title="Catatan" titleEm="Belajar." topTitle="Untuk Guru" topSubtitle="Pantau perkembangan siswa">
      <ShellCard>
        <p className="text-sm leading-relaxed text-slate-600">
          Data di bawah dicatat otomatis saat siswa bermain. <strong>Saran skor</strong> dihitung dari jumlah bintang
          (3 = Mandiri, 2 = Bantuan sebagian, 1 = Bantuan penuh) dan hanya menjadi bahan pertimbangan — skor akhir tetap
          diisi guru berdasarkan pengamatan pada Lembar Observasi.
        </p>
        <div className="mt-4 flex flex-wrap gap-2">
          {keys.map((k) => (
            <button
              key={k}
              type="button"
              onClick={() => setSelected(k)}
              className={`min-h-[44px] rounded-full px-4 text-sm font-bold transition ${k === key ? 'bg-teal-500 text-white' : 'bg-slate-100 text-slate-600'}`}
            >
              {state.profiles[k].name}
            </button>
          ))}
        </div>
      </ShellCard>

      {profile &&
        UNITS.map((unit) => (
          <ShellCard key={unit.number}>
            <h2 className="text-lg font-black text-slate-800">Unit {unit.number}: {unit.title}</h2>
            <div className="mt-3 overflow-x-auto">
              <table className="w-full min-w-[640px] border-separate border-spacing-y-2 text-left text-sm">
                <thead className="text-xs uppercase tracking-wide text-slate-500">
                  <tr>
                    <th className="px-2">Level</th>
                    <th className="px-2 text-center">Dicoba</th>
                    <th className="px-2 text-center">Selesai</th>
                    <th className="px-2 text-center">Bintang</th>
                    <th className="px-2 text-center">Kesalahan*</th>
                    <th className="px-2 text-center">Bantuan*</th>
                    <th className="px-2 text-center">Waktu terbaik</th>
                    <th className="px-2">Saran skor</th>
                  </tr>
                </thead>
                <tbody>
                  {unit.levels.map((level) => {
                    const r = profile.levels[level.id]
                    const score = rubricFromStars(r?.bestStars)
                    return (
                      <tr key={level.id} className="bg-slate-50">
                        <td className="rounded-l-xl px-2 py-3">
                          <strong className="block text-slate-800">L{level.number} · {level.title}</strong>
                          <span className="text-xs text-slate-500">{level.rubric[0]}; {level.rubric[1].toLowerCase()}</span>
                        </td>
                        <td className="px-2 text-center font-bold">{r?.attempts ?? 0}</td>
                        <td className="px-2 text-center font-bold">{r?.completions ?? 0}</td>
                        <td className="px-2">
                          <span className="flex justify-center">
                            {[1, 2, 3].map((n) => (
                              <Star key={n} size={16} className={n <= (r?.bestStars ?? 0) ? 'fill-amber-400 text-amber-500' : 'text-slate-300'} />
                            ))}
                          </span>
                        </td>
                        <td className="px-2 text-center">{r?.completions ? r.lastMistakes : '–'}</td>
                        <td className="px-2 text-center">{r?.completions ? r.lastHints : '–'}</td>
                        <td className="px-2 text-center">{formatDuration(r?.bestTimeMs ?? null)}</td>
                        <td className="rounded-r-xl px-2">
                          <span className={`inline-block rounded-full px-3 py-1 text-xs font-black ${score === 3 ? 'bg-teal-100 text-teal-700' : score === 2 ? 'bg-sky-100 text-sky-700' : score === 1 ? 'bg-amber-100 text-amber-700' : 'bg-slate-200 text-slate-500'}`}>
                            {score} · {RUBRIC_LABELS[score]}
                          </span>
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </div>
            <p className="mt-1 text-xs text-slate-400">*Pada permainan terakhir yang diselesaikan.</p>
          </ShellCard>
        ))}

      <ShellCard>
        <Link href="/rangkuman" className="flex items-center justify-center gap-2 rounded-2xl bg-blue-500 py-4 font-black text-white shadow-lg shadow-blue-200">
          <ClipboardList size={20} /> Buka Lembar Observasi
        </Link>
      </ShellCard>
    </AppShell>
  )
}
