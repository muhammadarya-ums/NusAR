'use client'

/**
 * Layanan global yang dipasang sekali di root layout:
 * - menyinkronkan pengaturan (narasi, efek suara, getar) ke mesin audio/haptics
 * - menangani tombol kembali Android secara terpusat
 * - menghentikan narasi saat aplikasi masuk latar belakang
 * - Vercel Analytics hanya untuk versi web (tidak di APK)
 */
import { useEffect, useState } from 'react'
import { useRouter } from 'next/navigation'
import { Analytics } from '@vercel/analytics/next'
import { App } from '@capacitor/app'
import { Capacitor } from '@capacitor/core'
import { speech } from '@/lib/audio/speech'
import { sfx } from '@/lib/audio/sfx'
import { haptics } from '@/lib/haptics'
import { runBackHandlers } from '@/lib/back'
import { parentRoute } from '@/lib/catalog'
import { useSettings } from '@/lib/store'

export default function AppServices() {
  const router = useRouter()
  const settings = useSettings()
  const [isWeb, setIsWeb] = useState(false)

  useEffect(() => {
    speech.configure({ enabled: settings.voice, slow: settings.slowSpeech })
    sfx.enabled = settings.sfx
    haptics.setEnabled(settings.haptics)
  }, [settings])

  useEffect(() => {
    setIsWeb(!Capacitor.isNativePlatform())
    const onHidden = () => {
      if (document.visibilityState === 'hidden') speech.stop()
    }
    document.addEventListener('visibilitychange', onHidden)
    return () => document.removeEventListener('visibilitychange', onHidden)
  }, [])

  useEffect(() => {
    if (!Capacitor.isNativePlatform()) return
    const listener = App.addListener('backButton', () => {
      if (runBackHandlers()) return
      const parent = parentRoute(window.location.pathname)
      if (parent) router.push(parent)
      else App.exitApp()
    })
    return () => {
      listener.then((l) => l.remove()).catch(() => undefined)
    }
  }, [router])

  return isWeb && process.env.NODE_ENV === 'production' ? <Analytics /> : null
}
