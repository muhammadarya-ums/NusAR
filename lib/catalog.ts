/**
 * Katalog unit & level E-Modul NusAR (sumber tunggal untuk rute, judul,
 * indikator rubrik, dan urutan level). Lihat dokumen E-Modul bagian D–J.
 */

export type UnitNumber = 1 | 2 | 3
export type LevelNumber = 1 | 2 | 3
export type LevelId = `u${UnitNumber}-l${LevelNumber}`

export interface LevelDef {
  id: LevelId
  unit: UnitNumber
  number: LevelNumber
  title: string
  /** Nama permainan yang tampil di layar mulai. */
  game: string
  place: string
  path: string
  /** Indikator Lembar Observasi (Bagian J) untuk level ini. */
  rubric: [string, string]
}

export interface UnitDef {
  number: UnitNumber
  title: string
  subtitle: string
  hub: string
  levels: LevelDef[]
}

export const UNITS: UnitDef[] = [
  {
    number: 1,
    title: 'Numerasi Dasar',
    subtitle: 'Bilangan & Berhitung di Kenjeran',
    hub: '/stage1',
    levels: [
      {
        id: 'u1-l1', unit: 1, number: 1, title: 'Bilangan', game: 'Nelayan Cilik', place: 'Kampung Nelayan Kenjeran', path: '/stage1/level1',
        rubric: ['Mampu membilang benda konkret hingga 15', 'Mampu membandingkan dua kuantitas dengan benar'],
      },
      {
        id: 'u1-l2', unit: 1, number: 2, title: 'Operasi Hitung', game: 'Lapak Ikan Kenjeran', place: 'Pasar Ikan Kenjeran', path: '/stage1/level2',
        rubric: ['Mampu menunjukkan hasil penjumlahan/pengurangan konkret', 'Mampu menjawab soal cerita bergambar sederhana'],
      },
      {
        id: 'u1-l3', unit: 1, number: 3, title: 'Berhitung Berkelompok', game: 'Pengrajin Batik Semanggi', place: 'Batik Semanggi', path: '/stage1/level3',
        rubric: ['Mampu menghitung total dua kelompok isi 4 (Batik Semanggi)', 'Mampu menyusun kain AR sesuai jumlah motif yang diminta'],
      },
    ],
  },
  {
    number: 2,
    title: 'Ruang & Waktu',
    subtitle: 'Menyusuri Peneleh, Menuju Tugu Pahlawan',
    hub: '/stage2',
    levels: [
      {
        id: 'u2-l1', unit: 2, number: 1, title: 'Konsep Ruang', game: 'Pak Pos Peneleh', place: 'Kampung Peneleh', path: '/stage2/level1',
        rubric: ['Mampu mengikuti instruksi arah sederhana', 'Mampu menemukan lokasi/rumah sesuai penanda'],
      },
      {
        id: 'u2-l2', unit: 2, number: 2, title: 'Konsep Waktu', game: 'Sehari di Tugu Pahlawan', place: 'Tugu Pahlawan', path: '/stage2/level2',
        rubric: ['Mampu mengenali bagian hari (pagi/siang/sore/malam)', 'Mampu mencocokkan aktivitas dengan bagian hari yang sesuai'],
      },
      {
        id: 'u2-l3', unit: 2, number: 3, title: 'Mengurutkan Peristiwa', game: 'Kisah Hari Pahlawan', place: 'Hari Pahlawan', path: '/stage2/level3',
        rubric: ['Mampu menyusun 3–4 kartu peristiwa secara berurutan', 'Mampu menceritakan ulang urutan dengan bantuan gambar'],
      },
    ],
  },
  {
    number: 3,
    title: 'Mitigasi Bencana',
    subtitle: 'Siaga Bencana Pesisir Kenjeran',
    hub: '/stage3',
    levels: [
      {
        id: 'u3-l1', unit: 3, number: 1, title: 'Evakuasi Virtual', game: 'Siaga Gempa', place: 'Gempa & Tsunami', path: '/stage3/level1',
        rubric: ['Mampu menunjukkan sikap aman saat simulasi gempa', 'Mampu memilih jalur menuju titik kumpul dengan benar'],
      },
      {
        id: 'u3-l2', unit: 3, number: 2, title: 'Jalur Aman', game: 'Jalur Aman Banjir Rob', place: 'Banjir Rob', path: '/stage3/level2',
        rubric: ['Mampu menunjukkan titik berbahaya saat banjir rob', 'Mampu memilih jalur aman dengan benar'],
      },
      {
        id: 'u3-l3', unit: 3, number: 3, title: 'Respon Preventif', game: 'Detektif Api & Tas Siaga', place: 'Kebakaran & Siaga', path: '/stage3/level3',
        rubric: ['Mampu menunjukkan minimal 2 sumber bahaya kebakaran', 'Mampu menyusun isi tas siaga bencana dengan bantuan visual'],
      },
    ],
  },
]

export const LEVELS: LevelDef[] = UNITS.flatMap((u) => u.levels)

export const LEVEL_IDS: LevelId[] = LEVELS.map((l) => l.id)

export function getLevel(id: LevelId): LevelDef {
  const level = LEVELS.find((l) => l.id === id)
  if (!level) throw new Error(`Level tidak dikenal: ${id}`)
  return level
}

export function getUnit(unit: UnitNumber): UnitDef {
  return UNITS[unit - 1]
}

/** Level berikutnya di unit yang sama, atau null jika ini level terakhir unit. */
export function nextLevelInUnit(id: LevelId): LevelDef | null {
  const level = getLevel(id)
  return getUnit(level.unit).levels.find((l) => l.number === level.number + 1) ?? null
}

export function levelLabel(level: LevelDef): string {
  return `Unit ${level.unit} · Level ${level.number}: ${level.title}`
}

/** Peta rute → rute induk, dipakai tombol kembali Android. */
export function parentRoute(pathname: string): string | null {
  const path = pathname.replace(/\/+$/, '') || '/'
  if (path === '/') return null
  const level = LEVELS.find((l) => l.path === path)
  if (level) return getUnit(level.unit).hub
  if (UNITS.some((u) => u.hub === path)) return '/toc'
  if (path === '/pendahuluan' || path === '/rangkuman') return '/toc'
  return '/'
}
