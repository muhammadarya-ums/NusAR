'use client'

/**
 * Adaptor kompatibilitas: API `useUser()` lama tetap sama, tetapi datanya kini
 * berasal dari store terpusat (`lib/store`) yang mendukung banyak profil per
 * perangkat dan tidak menghapus progres saat keluar akun.
 */
import { createContext, useContext, useMemo, type ReactNode } from 'react'
import { actions, formatHistoryTime, getActiveProfile, useAppState } from '@/lib/store'

type ProgressItem = {
  id: string
  moduleName: string
  timestamp: string
}

type UserContextType = {
  user: string | null
  progress: ProgressItem[]
  login: (name: string) => void
  logout: () => void
  addProgress: (moduleName: string) => void
}

const UserContext = createContext<UserContextType | undefined>(undefined)

export function UserProvider({ children }: { children: ReactNode }) {
  const state = useAppState()
  const profile = getActiveProfile(state)
  const user = state.activeProfile ? profile.name : null

  const progress = useMemo<ProgressItem[]>(() => {
    const now = Date.now()
    return profile.history.map((h) => ({ id: h.id, moduleName: h.label, timestamp: formatHistoryTime(h, now) }))
  }, [profile.history])

  const value = useMemo<UserContextType>(
    () => ({ user, progress, login: actions.login, logout: actions.logout, addProgress: actions.addHistory }),
    [user, progress],
  )

  return <UserContext.Provider value={value}>{children}</UserContext.Provider>
}

export const useUser = () => {
  const context = useContext(UserContext)
  if (!context) throw new Error('useUser must be used within a UserProvider')
  return context
}
