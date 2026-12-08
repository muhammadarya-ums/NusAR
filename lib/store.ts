'use client'

/**
 * Store aplikasi berbasis `useSyncExternalStore`: satu sumber kebenaran untuk
 * profil, progres level, riwayat, dan pengaturan. Data disimpan di
 * localStorage (WebView Android menyimpannya permanen per aplikasi).
 */
import { useSyncExternalStore } from 'react'
import type { LevelId } from './catalog'
import * as core from './store-core'

export type { AppState, Profile, LevelRecord, HistoryEntry, Settings } from './store-core'

const SERVER_SNAPSHOT: core.AppState = core.createInitialState()

let state: core.AppState | null = null
const listeners = new Set<() => void>()

function safeGet(key: string): string | null {
  try {
    return window.localStorage.getItem(key)
  } catch {
    return null
  }
}

function load(): core.AppState {
  const raw = safeGet(core.STATE_KEY)
  if (raw) {
    try {
      return core.sanitizeState(JSON.parse(raw))
    } catch {
      /* data rusak → mulai bersih di bawah */
    }
  }
  const migrated = core.migrateLegacy(safeGet, Date.now())
  if (migrated) {
    persist(migrated)
    try {
      core.LEGACY_KEYS.forEach((k) => window.localStorage.removeItem(k))
    } catch {
      /* abaikan */
    }
    return migrated
  }
  return core.createInitialState()
}

function persist(next: core.AppState) {
  try {
    window.localStorage.setItem(core.STATE_KEY, JSON.stringify(next))
  } catch {
    /* penyimpanan penuh / dibatasi: state tetap berjalan di memori */
  }
}

export function getState(): core.AppState {
  if (typeof window === 'undefined') return SERVER_SNAPSHOT
  if (!state) state = load()
  return state
}

function setState(update: (s: core.AppState) => core.AppState) {
  const prev = getState()
  const next = update(prev)
  if (next === prev) return
  state = next
  persist(next)
  listeners.forEach((l) => l())
}

function subscribe(listener: () => void) {
  listeners.add(listener)
  const onStorage = (e: StorageEvent) => {
    if (e.key === core.STATE_KEY) {
      state = load()
      listener()
    }
  }
  window.addEventListener('storage', onStorage)
  return () => {
    listeners.delete(listener)
    window.removeEventListener('storage', onStorage)
  }
}

export function useAppState(): core.AppState {
  return useSyncExternalStore(subscribe, getState, () => SERVER_SNAPSHOT)
}

export function useActiveProfile(): core.Profile {
  return core.getActiveProfile(useAppState())
}

export function useSettings(): core.Settings {
  return useAppState().settings
}

export const actions = {
  login: (name: string) => setState((s) => core.login(s, name, Date.now())),
  logout: () => setState(core.logout),
  addHistory: (label: string) => setState((s) => core.addHistory(s, label, Date.now())),
  levelStarted: (id: LevelId) => setState((s) => core.recordLevelStart(s, id, Date.now())),
  levelCompleted: (id: LevelId, result: core.CompletionInput, label: string) =>
    setState((s) => core.recordLevelComplete(s, id, result, label, Date.now())),
  markTocPages: (pages: number[]) => setState((s) => core.markTocPages(s, pages)),
  updateSettings: (partial: Partial<core.Settings>) => setState((s) => core.updateSettings(s, partial)),
  resetActiveProfile: () => setState((s) => core.resetActiveProfile(s, Date.now())),
}

export const { completedCount, formatHistoryTime, getActiveProfile, GUEST_KEY } = core
