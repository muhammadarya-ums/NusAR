/**
 * Logika penilaian murni (tanpa dependensi) agar mudah diuji.
 *
 * Prinsip E-Modul: umpan balik selalu positif. Menyelesaikan level selalu
 * mendapat minimal 1 bintang; jumlah bintang mencerminkan tingkat bantuan.
 */

export type Stars = 1 | 2 | 3
/** Skala Lembar Observasi: 0 Belum bisa · 1 Bantuan penuh · 2 Bantuan sebagian · 3 Mandiri */
export type RubricScore = 0 | 1 | 2 | 3

export interface PlayResult {
  mistakes: number
  hints: number
}

export function computeStars({ mistakes, hints }: PlayResult): Stars {
  if (hints === 0 && mistakes <= 1) return 3
  if (hints <= 1 && mistakes <= 4) return 2
  return 1
}

export function rubricFromStars(stars: number | null | undefined): RubricScore {
  if (!stars || stars < 1) return 0
  if (stars >= 3) return 3
  return stars === 2 ? 2 : 1
}

export const RUBRIC_LABELS: Record<RubricScore, string> = {
  0: 'Belum bisa',
  1: 'Bantuan penuh',
  2: 'Bantuan sebagian',
  3: 'Mandiri',
}

export function praiseFor(stars: Stars): string {
  if (stars === 3) return 'Luar biasa! Kamu hebat sekali!'
  if (stars === 2) return 'Hebat! Kamu berhasil!'
  return 'Bagus! Kamu sudah menyelesaikannya!'
}

/** Ambang kesalahan dalam satu ronde sebelum bantuan (hint) muncul. */
export const HINT_AFTER_MISTAKES = 2

/** Acak urutan array (Fisher–Yates) tanpa mengubah array asli. */
export function shuffle<T>(items: readonly T[], random: () => number = Math.random): T[] {
  const copy = items.slice()
  for (let i = copy.length - 1; i > 0; i--) {
    const j = Math.floor(random() * (i + 1))
    ;[copy[i], copy[j]] = [copy[j], copy[i]]
  }
  return copy
}

export function randInt(min: number, max: number, random: () => number = Math.random): number {
  return min + Math.floor(random() * (max - min + 1))
}

/**
 * Buat pilihan jawaban angka: jawaban benar + pengecoh yang berbeda, dalam
 * rentang [min, max], diurutkan naik agar mudah dibaca anak.
 */
export function numberChoices(
  answer: number,
  count: number,
  { min = 0, max = 20, spread = 2 }: { min?: number; max?: number; spread?: number } = {},
  random: () => number = Math.random,
): number[] {
  const set = new Set<number>([answer])
  const candidates: number[] = []
  for (let d = 1; d <= Math.max(spread, count); d++) {
    candidates.push(answer - d, answer + d)
  }
  for (const c of shuffle(candidates, random)) {
    if (set.size >= count) break
    if (c >= min && c <= max) set.add(c)
  }
  let filler = min
  while (set.size < count && filler <= max) set.add(filler++)
  return [...set].sort((a, b) => a - b)
}

/** Waktu baca/ucap perkiraan (ms) untuk teks, dipakai saat TTS tidak tersedia. */
export function estimateSpeechMs(text: string, rate = 1): number {
  const words = text.trim().split(/\s+/).filter(Boolean).length
  return Math.max(900, Math.round((words * 430) / Math.max(rate, 0.5)))
}

const WORDS = ['nol', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh', 'delapan', 'sembilan', 'sepuluh', 'sebelas']

/** Ucapan bilangan Bahasa Indonesia (0–99) untuk narasi berhitung. */
export function numberWord(n: number): string {
  if (n < 0) return `minus ${numberWord(-n)}`
  if (n < 12) return WORDS[n]
  if (n < 20) return `${WORDS[n - 10]} belas`
  if (n < 100) {
    const tens = Math.floor(n / 10)
    const rest = n % 10
    return `${tens === 1 ? 'sepuluh' : `${WORDS[tens]} puluh`}${rest ? ` ${WORDS[rest]}` : ''}`
  }
  return String(n)
}
