'use client'

import { Capacitor } from '@capacitor/core'

type HapticsModule = typeof import('@capacitor/haptics')
let mod: Promise<HapticsModule> | null = null
const load = () => (mod ??= import('@capacitor/haptics'))

let enabled = true

function native() {
  return Capacitor.isNativePlatform() && Capacitor.isPluginAvailable('Haptics')
}

function vibrate(pattern: number | number[]) {
  try {
    if (typeof navigator !== 'undefined' && 'vibrate' in navigator) navigator.vibrate(pattern)
  } catch {
    /* sebagian browser memblokir getar tanpa gestur */
  }
}

/** Umpan balik getar ringan; otomatis memakai mesin getar native di Android. */
export const haptics = {
  setEnabled(value: boolean) {
    enabled = value
  },
  tap() {
    if (!enabled) return
    if (native()) load().then(({ Haptics, ImpactStyle }) => Haptics.impact({ style: ImpactStyle.Light })).catch(() => undefined)
    else vibrate(8)
  },
  soft() {
    if (!enabled) return
    if (native()) load().then(({ Haptics, ImpactStyle }) => Haptics.impact({ style: ImpactStyle.Medium })).catch(() => undefined)
    else vibrate(22)
  },
  success() {
    if (!enabled) return
    if (native()) load().then(({ Haptics, NotificationType }) => Haptics.notification({ type: NotificationType.Success })).catch(() => undefined)
    else vibrate([18, 50, 18])
  },
}
