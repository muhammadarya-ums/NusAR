'use client'

import { Hand, Lightbulb, Pause, Play, QrCode, UserRound, Volume2, BookOpen, GraduationCap } from 'lucide-react'
import AppShell, { ShellCard } from '@/components/shell/AppShell'

const STEPS = [
  { icon: UserRound, title: 'Masuk dengan nama panggilan', text: 'Buka menu Profile, tulis nama panggilan. Progres tiap anak disimpan terpisah, jadi satu tablet bisa dipakai bergantian.' },
  { icon: BookOpen, title: 'Pilih unit & level', text: 'Buka Modules, pilih Unit 1–3, lalu sentuh kartu level. Semua level terbuka dan boleh dicoba kapan saja.' },
  { icon: Play, title: 'Tekan MAINKAN', text: 'Setiap level punya 3 ronde permainan. Tidak ada batas waktu — anak boleh bermain pelan-pelan.' },
  { icon: Volume2, title: 'Dengarkan Cak & Ning', text: 'Instruksi dibacakan. Sentuh ikon speaker di balon kata untuk mendengar ulang.' },
  { icon: Hand, title: 'Sentuh atau seret', text: 'Benda bisa diseret ke tempatnya, atau disentuh lalu disentuh tujuannya — pilih yang paling nyaman.' },
  { icon: Lightbulb, title: 'Lampu bantuan', text: 'Tekan ikon lampu bila anak butuh bantuan. Bantuan juga muncul otomatis setelah dua kali mencoba.' },
  { icon: Pause, title: 'Jeda kapan saja', text: 'Tombol jeda untuk istirahat, mengulang level, atau mematikan suara.' },
  { icon: QrCode, title: 'Scan marker AR', text: 'Menu Scan membuka kamera untuk memindai kode/marker pada kartu E-Modul.' },
]

const TIPS = [
  'Dampingi anak, beri satu instruksi dalam satu waktu, dan beri pujian atas usahanya.',
  'Warna hijau berarti aman/benar, merah berarti bahaya — dipakai konsisten di semua permainan.',
  'Untuk Unit 3 (mitigasi bencana), diskusikan bersama anak dengan tenang setelah bermain.',
  'Uji coba di perangkat sekolah sebelum dipakai di kelas, dan atur volume secukupnya.',
]

export default function HowToUsePage() {
  return (
    <AppShell eyebrow="PANDUAN" title="Cara" titleEm="Pakai." topTitle="Cara Pakai" topSubtitle="Panduan singkat NusAR">
      <ShellCard>
        <ol className="flex flex-col gap-3">
          {STEPS.map(({ icon: Icon, title, text }, i) => (
            <li key={title} className="flex gap-4 rounded-2xl bg-slate-50 p-4">
              <span className="relative grid h-12 w-12 shrink-0 place-items-center rounded-2xl bg-teal-100 text-teal-600">
                <Icon size={24} />
                <span className="absolute -left-1.5 -top-1.5 grid h-6 w-6 place-items-center rounded-full bg-teal-500 text-xs font-black text-white">{i + 1}</span>
              </span>
              <span>
                <strong className="block text-slate-800">{title}</strong>
                <span className="text-sm leading-relaxed text-slate-600">{text}</span>
              </span>
            </li>
          ))}
        </ol>
      </ShellCard>
      <ShellCard>
        <h2 className="mb-3 flex items-center gap-2 text-xl font-black text-slate-800"><GraduationCap /> Tips untuk Guru & Orang Tua</h2>
        <ul className="list-disc space-y-2 pl-5 text-sm leading-relaxed text-slate-600">
          {TIPS.map((t) => <li key={t}>{t}</li>)}
        </ul>
      </ShellCard>
    </AppShell>
  )
}
