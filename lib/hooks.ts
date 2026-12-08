'use client'

import { useEffect, useMemo, useRef, useState } from 'react'

export interface Timers {
  after: (ms: number, fn: () => void) => number
  /** Promise yang hanya resolve jika komponen masih terpasang. */
  wait: (ms: number) => Promise<void>
  clearAll: () => void
}

/** Timer yang otomatis dibersihkan saat komponen dilepas (mencegah narasi/animasi "bocor"). */
export function useTimers(): Timers {
  const ids = useRef(new Set<number>())
  useEffect(() => {
    const set = ids.current
    return () => {
      set.forEach((id) => window.clearTimeout(id))
      set.clear()
    }
  }, [])
  return useMemo<Timers>(() => {
    const after = (ms: number, fn: () => void) => {
      const id = window.setTimeout(() => {
        ids.current.delete(id)
        fn()
      }, ms)
      ids.current.add(id)
      return id
    }
    return {
      after,
      wait: (ms) => new Promise<void>((resolve) => after(ms, resolve)),
      clearAll: () => {
        ids.current.forEach((id) => window.clearTimeout(id))
        ids.current.clear()
      },
    }
  }, [])
}

export function usePrefersReducedMotion(): boolean {
  const [reduced, setReduced] = useState(false)
  useEffect(() => {
    const mq = window.matchMedia?.('(prefers-reduced-motion: reduce)')
    if (!mq) return
    setReduced(mq.matches)
    const onChange = () => setReduced(mq.matches)
    mq.addEventListener?.('change', onChange)
    return () => mq.removeEventListener?.('change', onChange)
  }, [])
  return reduced
}

/** true setelah komponen terpasang di klien (hindari mismatch hidrasi). */
export function useMounted(): boolean {
  const [mounted, setMounted] = useState(false)
  useEffect(() => setMounted(true), [])
  return mounted
}

/** Jalankan efek sekali saat komponen terpasang. */
export function useMount(effect: () => void | (() => void)) {
  // eslint-disable-next-line react-hooks/exhaustive-deps
  useEffect(effect, [])
}
