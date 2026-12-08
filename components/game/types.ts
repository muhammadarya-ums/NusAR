import type { ReactNode } from 'react'
import type { SfxName } from '@/lib/audio/sfx'

export type Tone = 'info' | 'good' | 'gentle'

/** API yang diberikan GameShell ke setiap ronde permainan. */
export interface RoundApi {
  /** Tampilkan teks di balon maskot dan ucapkan. Resolve saat selesai/disela. */
  say: (text: string, tone?: Tone) => Promise<boolean>
  /** Seperti `say`, sekaligus menjadikannya instruksi yang bisa diputar ulang (ikon speaker). */
  instruct: (text: string) => Promise<boolean>
  /** Umpan balik positif (bunyi benar + getar + maskot bersorak). */
  good: (text?: string) => Promise<boolean>
  /** Jawaban belum tepat: umpan balik lembut, dihitung; bantuan muncul setelah 2x. */
  mistake: (text?: string) => void
  /** Ronde selesai → perayaan lalu lanjut ke ronde berikutnya / hasil akhir. */
  complete: (text?: string) => void
  /** true bila mode bantuan aktif (tampilkan petunjuk jawaban benar). */
  hint: boolean
  sfx: (name: SfxName) => void
  /** Bunyi ketuk + getar ringan. */
  tap: () => void
  /** Jalankan fungsi setelah jeda; otomatis batal bila ronde dilepas. */
  after: (ms: number, fn: () => void) => void
}

export interface RoundDef {
  id: string
  title: string
  render: (api: RoundApi) => ReactNode
}

export interface GameTheme {
  accent: string
  accentDark: string
  ink: string
  /** Latar dasar halaman permainan (CSS background). */
  background: string
}

export type MascotName = 'cak' | 'ning'
