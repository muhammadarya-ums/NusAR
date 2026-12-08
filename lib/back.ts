'use client'

/**
 * Registri penangan tombol kembali (Android). Penangan terakhir yang
 * didaftarkan dipanggil lebih dulu; kembalikan `true` bila sudah ditangani.
 */
import { useEffect, useRef } from 'react'

type BackHandler = () => boolean

const stack: BackHandler[] = []

export function runBackHandlers(): boolean {
  for (let i = stack.length - 1; i >= 0; i--) {
    if (stack[i]()) return true
  }
  return false
}

export function useBackHandler(handler: BackHandler, enabled = true) {
  const ref = useRef(handler)
  ref.current = handler
  useEffect(() => {
    if (!enabled) return
    const entry: BackHandler = () => ref.current()
    stack.push(entry)
    return () => {
      const idx = stack.lastIndexOf(entry)
      if (idx >= 0) stack.splice(idx, 1)
    }
  }, [enabled])
}
