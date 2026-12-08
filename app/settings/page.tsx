'use client'

import { useState } from 'react'
import { Gauge, Music, RotateCcw, Smartphone, Volume2 } from 'lucide-react'
import AppShell, { ShellCard } from '@/components/shell/AppShell'
import { speech } from '@/lib/audio/speech'
import { sfx } from '@/lib/audio/sfx'
import { actions, getActiveProfile, useAppState } from '@/lib/store'
import { useMounted } from '@/lib/hooks'
import type { Settings } from '@/lib/store'

const TOGGLES: { key: keyof Settings; label: string; desc: string; icon: typeof Volume2 }[] = [
  { key: 'voice', label: 'Narasi suara', desc: 'Cak & Ning membacakan instruksi.', icon: Volume2 },
  { key: 'slowSpeech', label: 'Narasi pelan', desc: 'Suara dibacakan lebih lambat.', icon: Gauge },
  { key: 'sfx', label: 'Efek suara', desc: 'Bunyi saat menyentuh & berhasil.', icon: Music },
  { key: 'haptics', label: 'Getar', desc: 'Getaran ringan sebagai umpan balik.', icon: Smartphone },
]

export default function SettingsPage() {
  const state = useAppState()
  const profile = getActiveProfile(state)
  const [confirmReset, setConfirmReset] = useState(false)
  const [done, setDone] = useState(false)
  const mounted = useMounted()

  const testVoice = () => {
    sfx.unlock()
    sfx.play('correct')
    void speech.speak('Halo! Aku Ning. Suaraku sudah terdengar, kan?')
  }

  return (
    <AppShell eyebrow="PENGATURAN" title="Pengaturan" titleEm="Aplikasi." topTitle="Pengaturan" topSubtitle="Suara, getar & data">
      <ShellCard>
        <h2 className="mb-4 text-xl font-black text-slate-800">Suara & Getar</h2>
        <div className="flex flex-col gap-3">
          {TOGGLES.map(({ key, label, desc, icon: Icon }) => {
            const on = state.settings[key]
            return (
              <button
                key={key}
                type="button"
                role="switch"
                aria-checked={on}
                onClick={() => actions.updateSettings({ [key]: !on })}
                className="flex min-h-[64px] items-center gap-4 rounded-2xl bg-slate-50 px-4 py-3 text-left transition active:scale-[.99]"
              >
                <span className={`grid h-11 w-11 shrink-0 place-items-center rounded-full ${on ? 'bg-teal-100 text-teal-600' : 'bg-slate-200 text-slate-400'}`}><Icon size={22} /></span>
                <span className="flex-1">
                  <strong className="block text-base text-slate-800">{label}</strong>
                  <span className="text-sm text-slate-500">{desc}</span>
                </span>
                <span className={`relative h-8 w-14 shrink-0 rounded-full transition ${on ? 'bg-teal-500' : 'bg-slate-300'}`}>
                  <span className={`absolute top-1 h-6 w-6 rounded-full bg-white shadow transition-all ${on ? 'left-7' : 'left-1'}`} />
                </span>
              </button>
            )
          })}
        </div>
        <button type="button" onClick={testVoice} className="mt-4 w-full rounded-2xl bg-blue-500 py-4 font-black text-white shadow-lg shadow-blue-200">
          Coba Suara
        </button>
        {mounted && speech.backendName === 'web' && !speech.hasIndonesianVoice && (
          <p className="mt-3 text-sm text-slate-500">
            Perangkat ini belum memiliki suara Bahasa Indonesia. Pasang &quot;Google Text-to-Speech&quot; dan unduh paket Bahasa Indonesia agar narasi terdengar jelas.
          </p>
        )}
      </ShellCard>

      <ShellCard>
        <h2 className="mb-1 text-xl font-black text-slate-800">Data Progres</h2>
        <p className="mb-4 text-sm text-slate-500">
          Profil aktif: <strong className="text-slate-700">{state.activeProfile ? profile.name : 'Tamu'}</strong>. Data tersimpan di perangkat ini.
        </p>
        {!confirmReset ? (
          <button type="button" onClick={() => { setConfirmReset(true); setDone(false) }} className="flex w-full items-center justify-center gap-2 rounded-2xl bg-red-50 py-4 font-bold text-red-500">
            <RotateCcw size={20} /> Hapus progres profil ini
          </button>
        ) : (
          <div className="rounded-2xl border-2 border-red-100 bg-red-50 p-4">
            <p className="mb-3 font-bold text-red-600">Semua bintang, riwayat, dan catatan level untuk profil ini akan dihapus dan tidak bisa dikembalikan. Lanjutkan?</p>
            <div className="grid grid-cols-2 gap-3">
              <button type="button" onClick={() => setConfirmReset(false)} className="rounded-xl bg-white py-3 font-bold text-slate-600">Batal</button>
              <button
                type="button"
                onClick={() => {
                  actions.resetActiveProfile()
                  setConfirmReset(false)
                  setDone(true)
                }}
                className="rounded-xl bg-red-500 py-3 font-bold text-white"
              >
                Ya, hapus
              </button>
            </div>
          </div>
        )}
        {done && <p className="mt-3 text-sm font-bold text-teal-600">Progres profil sudah dihapus.</p>}
      </ShellCard>
    </AppShell>
  )
}
