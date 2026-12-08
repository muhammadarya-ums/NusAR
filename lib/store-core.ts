/**
 * Inti state aplikasi NusAR: tipe data + fungsi murni (tanpa akses browser).
 * Semua perubahan state bersifat immutable sehingga aman untuk
 * `useSyncExternalStore` dan mudah diuji.
 */
import type { LevelId } from './catalog'

export const STATE_KEY = 'nusar_state_v2'
export const GUEST_KEY = '__tamu__'
const HISTORY_LIMIT = 200

export interface LevelRecord {
  attempts: number
  completions: number
  bestStars: number
  lastStars: number
  totalMistakes: number
  totalHints: number
  lastMistakes: number
  lastHints: number
  bestTimeMs: number | null
  lastPlayedAt: number | null
  firstCompletedAt: number | null
}

export interface HistoryEntry {
  id: string
  label: string
  /** Epoch ms; null untuk entri lama yang waktunya tidak diketahui. */
  at: number | null
  /** Teks waktu dari data versi lama (sebelum migrasi). */
  legacyTime?: string
}

export interface Profile {
  name: string
  levels: Partial<Record<LevelId, LevelRecord>>
  history: HistoryEntry[]
  tocPages: number[]
  createdAt: number
}

export interface Settings {
  voice: boolean
  sfx: boolean
  haptics: boolean
  slowSpeech: boolean
}

export interface AppState {
  version: 2
  activeProfile: string | null
  profiles: Record<string, Profile>
  settings: Settings
}

export interface CompletionInput {
  stars: number
  mistakes: number
  hints: number
  durationMs: number
}

export const DEFAULT_SETTINGS: Settings = { voice: true, sfx: true, haptics: true, slowSpeech: false }

export function emptyProfile(name: string, now = 0): Profile {
  return { name, levels: {}, history: [], tocPages: [], createdAt: now }
}

export function emptyLevelRecord(): LevelRecord {
  return {
    attempts: 0, completions: 0, bestStars: 0, lastStars: 0, totalMistakes: 0, totalHints: 0,
    lastMistakes: 0, lastHints: 0, bestTimeMs: null, lastPlayedAt: null, firstCompletedAt: null,
  }
}

export function createInitialState(): AppState {
  return {
    version: 2,
    activeProfile: null,
    profiles: { [GUEST_KEY]: emptyProfile('Tamu') },
    settings: { ...DEFAULT_SETTINGS },
  }
}

export function profileKey(name: string): string {
  return name.trim().replace(/\s+/g, ' ').toLowerCase()
}

export function activeKey(state: AppState): string {
  return state.activeProfile ?? GUEST_KEY
}

export function getActiveProfile(state: AppState): Profile {
  return state.profiles[activeKey(state)] ?? emptyProfile(state.activeProfile ?? 'Tamu')
}

function hasData(profile: Profile | undefined): boolean {
  return !!profile && (profile.history.length > 0 || profile.tocPages.length > 0 || Object.keys(profile.levels).length > 0)
}

function withProfile(state: AppState, key: string, update: (p: Profile) => Profile): AppState {
  const current = state.profiles[key] ?? emptyProfile(key === GUEST_KEY ? 'Tamu' : key)
  return { ...state, profiles: { ...state.profiles, [key]: update(current) } }
}

/**
 * Masuk dengan nama panggilan. Profil per nama disimpan terpisah sehingga satu
 * tablet sekolah bisa dipakai bergantian. Profil baru mengambil alih progres
 * yang dibuat sebagai tamu agar tidak hilang.
 */
export function login(state: AppState, rawName: string, now: number): AppState {
  const name = rawName.trim().replace(/\s+/g, ' ')
  if (!name) return state
  const key = profileKey(name)
  const existing = state.profiles[key]
  const guest = state.profiles[GUEST_KEY]
  let profiles = { ...state.profiles }
  if (existing) {
    profiles[key] = { ...existing, name }
  } else if (hasData(guest)) {
    profiles[key] = { ...guest, name, createdAt: now }
    profiles[GUEST_KEY] = emptyProfile('Tamu', now)
  } else {
    profiles[key] = emptyProfile(name, now)
  }
  return { ...state, activeProfile: key, profiles }
}

/** Keluar: data profil tetap tersimpan di perangkat. */
export function logout(state: AppState): AppState {
  return { ...state, activeProfile: null }
}

function pushHistory(history: HistoryEntry[], label: string, now: number): HistoryEntry[] {
  const entry: HistoryEntry = { id: `${now}-${Math.random().toString(36).slice(2, 7)}`, label, at: now }
  return [entry, ...history].slice(0, HISTORY_LIMIT)
}

export function addHistory(state: AppState, label: string, now: number): AppState {
  return withProfile(state, activeKey(state), (p) => ({ ...p, history: pushHistory(p.history, label, now) }))
}

export function recordLevelStart(state: AppState, id: LevelId, now: number): AppState {
  return withProfile(state, activeKey(state), (p) => {
    const rec = p.levels[id] ?? emptyLevelRecord()
    return { ...p, levels: { ...p.levels, [id]: { ...rec, attempts: rec.attempts + 1, lastPlayedAt: now } } }
  })
}

export function recordLevelComplete(
  state: AppState,
  id: LevelId,
  result: CompletionInput,
  historyLabel: string,
  now: number,
): AppState {
  return withProfile(state, activeKey(state), (p) => {
    const rec = p.levels[id] ?? { ...emptyLevelRecord(), attempts: 1 }
    const next: LevelRecord = {
      ...rec,
      completions: rec.completions + 1,
      bestStars: Math.max(rec.bestStars, result.stars),
      lastStars: result.stars,
      totalMistakes: rec.totalMistakes + result.mistakes,
      totalHints: rec.totalHints + result.hints,
      lastMistakes: result.mistakes,
      lastHints: result.hints,
      bestTimeMs: rec.bestTimeMs === null ? result.durationMs : Math.min(rec.bestTimeMs, result.durationMs),
      lastPlayedAt: now,
      firstCompletedAt: rec.firstCompletedAt ?? now,
    }
    return { ...p, levels: { ...p.levels, [id]: next }, history: pushHistory(p.history, historyLabel, now) }
  })
}

export function markTocPages(state: AppState, pages: number[]): AppState {
  return withProfile(state, activeKey(state), (p) => {
    const merged = Array.from(new Set([...p.tocPages, ...pages])).sort((a, b) => a - b)
    return merged.length === p.tocPages.length ? p : { ...p, tocPages: merged }
  })
}

export function updateSettings(state: AppState, partial: Partial<Settings>): AppState {
  return { ...state, settings: { ...state.settings, ...partial } }
}

export function resetActiveProfile(state: AppState, now: number): AppState {
  const key = activeKey(state)
  const name = state.profiles[key]?.name ?? 'Tamu'
  return { ...state, profiles: { ...state.profiles, [key]: emptyProfile(name, now) } }
}

export function completedCount(profile: Profile, ids: readonly LevelId[]): number {
  return ids.filter((id) => (profile.levels[id]?.completions ?? 0) > 0).length
}

// ---------------------------------------------------------------------------
// Validasi & migrasi
// ---------------------------------------------------------------------------

const isObj = (v: unknown): v is Record<string, unknown> => typeof v === 'object' && v !== null && !Array.isArray(v)
const num = (v: unknown, d = 0) => (typeof v === 'number' && Number.isFinite(v) ? v : d)
const numOrNull = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : null)

function sanitizeLevel(raw: unknown): LevelRecord {
  const r = isObj(raw) ? raw : {}
  return {
    attempts: num(r.attempts), completions: num(r.completions), bestStars: num(r.bestStars), lastStars: num(r.lastStars),
    totalMistakes: num(r.totalMistakes), totalHints: num(r.totalHints), lastMistakes: num(r.lastMistakes),
    lastHints: num(r.lastHints), bestTimeMs: numOrNull(r.bestTimeMs), lastPlayedAt: numOrNull(r.lastPlayedAt),
    firstCompletedAt: numOrNull(r.firstCompletedAt),
  }
}

function sanitizeProfile(raw: unknown, fallbackName: string): Profile {
  const r = isObj(raw) ? raw : {}
  const levels: Profile['levels'] = {}
  if (isObj(r.levels)) {
    for (const [id, rec] of Object.entries(r.levels)) {
      if (/^u[1-3]-l[1-3]$/.test(id)) levels[id as LevelId] = sanitizeLevel(rec)
    }
  }
  const history = Array.isArray(r.history)
    ? r.history.filter(isObj).map((h, i) => ({
        id: typeof h.id === 'string' ? h.id : `h${i}`,
        label: typeof h.label === 'string' ? h.label : '',
        at: numOrNull(h.at),
        ...(typeof h.legacyTime === 'string' ? { legacyTime: h.legacyTime } : {}),
      })).filter((h) => h.label)
    : []
  const tocPages = Array.isArray(r.tocPages) ? r.tocPages.filter((n): n is number => typeof n === 'number') : []
  return {
    name: typeof r.name === 'string' && r.name ? r.name : fallbackName,
    levels, history: history.slice(0, HISTORY_LIMIT), tocPages, createdAt: num(r.createdAt),
  }
}

export function sanitizeState(raw: unknown): AppState {
  const base = createInitialState()
  if (!isObj(raw) || raw.version !== 2) return base
  const profiles: Record<string, Profile> = {}
  if (isObj(raw.profiles)) {
    for (const [key, p] of Object.entries(raw.profiles)) profiles[key] = sanitizeProfile(p, key === GUEST_KEY ? 'Tamu' : key)
  }
  if (!profiles[GUEST_KEY]) profiles[GUEST_KEY] = emptyProfile('Tamu')
  const active = typeof raw.activeProfile === 'string' && profiles[raw.activeProfile] ? raw.activeProfile : null
  const s = isObj(raw.settings) ? raw.settings : {}
  const bool = (v: unknown, d: boolean) => (typeof v === 'boolean' ? v : d)
  return {
    version: 2,
    activeProfile: active,
    profiles,
    settings: {
      voice: bool(s.voice, DEFAULT_SETTINGS.voice),
      sfx: bool(s.sfx, DEFAULT_SETTINGS.sfx),
      haptics: bool(s.haptics, DEFAULT_SETTINGS.haptics),
      slowSpeech: bool(s.slowSpeech, DEFAULT_SETTINGS.slowSpeech),
    },
  }
}

export const LEGACY_KEYS = [
  'nusar_user', 'nusar_progress', 'nusar_toc_progress',
  'nusar_stage1_progress', 'nusar_stage2_progress', 'nusar_stage3_progress',
] as const

/**
 * Migrasi data versi 1 (kunci localStorage terpisah) ke state v2.
 * Mengembalikan null bila tidak ada data lama.
 */
export function migrateLegacy(read: (key: string) => string | null, now: number): AppState | null {
  const values = LEGACY_KEYS.map((k) => read(k))
  if (values.every((v) => v === null)) return null
  const [user, progressRaw, tocRaw, s1, s2, s3] = values
  const parse = (v: string | null): unknown => {
    if (v === null) return null
    try { return JSON.parse(v) } catch { return null }
  }

  const profile = emptyProfile(user?.trim() || 'Tamu', now)
  const progress = parse(progressRaw)
  if (Array.isArray(progress)) {
    profile.history = progress.filter(isObj).map((item, i) => {
      const at = Number(item.id)
      return {
        id: typeof item.id === 'string' ? item.id : `legacy-${i}`,
        label: typeof item.moduleName === 'string' ? item.moduleName : 'Aktivitas',
        at: Number.isFinite(at) && at > 1e12 ? at : null,
        ...(typeof item.timestamp === 'string' ? { legacyTime: item.timestamp } : {}),
      }
    }).slice(0, HISTORY_LIMIT)
  }
  const toc = parse(tocRaw)
  if (Array.isArray(toc)) profile.tocPages = toc.filter((n): n is number => typeof n === 'number')

  // Data stage lama hanya menyimpan "level tertinggi yang disentuh" (tidak
  // menandakan selesai). Kita catat sebagai pernah dicoba saja.
  ;([s1, s2, s3] as const).forEach((raw, unitIdx) => {
    const n = Math.min(3, Number.parseInt(raw ?? '', 10) || 0)
    for (let lvl = 1; lvl <= n; lvl++) {
      const id = `u${unitIdx + 1}-l${lvl}` as LevelId
      profile.levels[id] = { ...emptyLevelRecord(), attempts: 1 }
    }
  })

  const state = createInitialState()
  if (user?.trim()) {
    const key = profileKey(user)
    state.profiles[key] = profile
    state.activeProfile = key
  } else {
    state.profiles[GUEST_KEY] = { ...profile, name: 'Tamu' }
  }
  return state
}

// ---------------------------------------------------------------------------
// Format waktu riwayat
// ---------------------------------------------------------------------------

function sameDay(a: Date, b: Date) {
  return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate()
}

export function formatHistoryTime(entry: Pick<HistoryEntry, 'at' | 'legacyTime'>, now: number): string {
  if (entry.at === null) return entry.legacyTime ?? ''
  const date = new Date(entry.at)
  const today = new Date(now)
  const yesterday = new Date(now - 86_400_000)
  const time = date.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' })
  if (sameDay(date, today)) return `Hari ini, pukul ${time}`
  if (sameDay(date, yesterday)) return `Kemarin, pukul ${time}`
  const day = date.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' })
  return `${day}, pukul ${time}`
}
