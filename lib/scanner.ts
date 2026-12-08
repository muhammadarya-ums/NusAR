'use client'

/**
 * Hook pemindai QR/marker bersama untuk semua halaman scan.
 *
 * Perbaikan dibanding versi lama:
 * - Kamera benar-benar dimatikan saat halaman ditutup atau aplikasi ke latar
 *   belakang (sebelumnya track kamera bisa tetap menyala).
 * - Dekode QR dibatasi ±4x per detik dan hanya format QR (hemat baterai/CPU di
 *   perangkat kelas bawah; versi lama melakukan dekode tanpa jeda).
 * - Tautan eksternal TIDAK dibuka otomatis. Hanya rute internal aplikasi
 *   (mis. "/stage1/level1") yang langsung dibuka; tautan http(s) ditampilkan
 *   dan baru dibuka bila pengguna menekan tombol.
 */
import { useCallback, useEffect, useRef, useState } from 'react'
import { useRouter } from 'next/navigation'
import { BarcodeFormat, BrowserMultiFormatReader, DecodeHintType } from '@zxing/library'
import { haptics } from './haptics'
import { sfx } from './audio/sfx'

const INTERNAL_ROUTE = /^\/[a-z0-9\-/]*$/i
const SCAN_INTERVAL_MS = 250

export function isInternalRoute(text: string): boolean {
  return INTERNAL_ROUTE.test(text) && !text.includes('//')
}

export function isWebLink(text: string): boolean {
  try {
    const url = new URL(text)
    return url.protocol === 'https:' || url.protocol === 'http:'
  } catch {
    return false
  }
}

export function useQrScanner() {
  const router = useRouter()
  const videoRef = useRef<HTMLVideoElement>(null)
  const streamRef = useRef<MediaStream | null>(null)
  const [hasPermission, setHasPermission] = useState<boolean | null>(null)
  const [errorMsg, setErrorMsg] = useState('')
  const [scannedResult, setScannedResult] = useState<string | null>(null)
  const [isScanning, setIsScanning] = useState(true)
  const [streamId, setStreamId] = useState(0)

  const stopCamera = useCallback(() => {
    streamRef.current?.getTracks().forEach((t) => t.stop())
    streamRef.current = null
    if (videoRef.current) videoRef.current.srcObject = null
  }, [])

  const startCamera = useCallback(async () => {
    if (!navigator.mediaDevices?.getUserMedia) {
      setHasPermission(false)
      setErrorMsg('Kamera tidak tersedia. Buka NusAR lewat aplikasi Android atau alamat HTTPS.')
      return
    }
    try {
      const stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: { ideal: 'environment' }, width: { ideal: 1280 }, height: { ideal: 720 } },
        audio: false,
      })
      streamRef.current?.getTracks().forEach((t) => t.stop())
      streamRef.current = stream
      setHasPermission(true)
      setStreamId((n) => n + 1)
    } catch (err) {
      const name = (err as { name?: string })?.name
      setHasPermission(false)
      setErrorMsg(
        name === 'NotAllowedError'
          ? 'Izin kamera ditolak. Silakan izinkan akses kamera di pengaturan.'
          : name === 'NotFoundError'
            ? 'Kamera tidak ditemukan pada perangkat ini.'
            : 'Terjadi kesalahan saat mengakses kamera.',
      )
    }
  }, [])

  // Nyalakan kamera saat halaman dibuka, matikan saat ditutup.
  useEffect(() => {
    void startCamera()
    return () => stopCamera()
  }, [startCamera, stopCamera])

  // Lepaskan kamera saat aplikasi ke latar belakang; nyalakan lagi saat kembali.
  useEffect(() => {
    const onVisibility = () => {
      if (document.visibilityState === 'hidden') stopCamera()
      else if (hasPermission && !streamRef.current) void startCamera()
    }
    document.addEventListener('visibilitychange', onVisibility)
    return () => document.removeEventListener('visibilitychange', onVisibility)
  }, [hasPermission, startCamera, stopCamera])

  // Pasang stream ke elemen video (elemen baru dirender setelah izin diberikan).
  useEffect(() => {
    const video = videoRef.current
    const stream = streamRef.current
    if (!video || !stream || video.srcObject === stream) return
    video.srcObject = stream
    video.play().catch(() => undefined)
  }, [streamId, hasPermission])

  const handleResult = useCallback(
    (text: string) => {
      setIsScanning(false)
      setScannedResult(text)
      haptics.success()
      sfx.play('correct')
      if (isInternalRoute(text)) router.push(text)
    },
    [router],
  )

  // Loop dekode berjeda (tanpa membiarkan zxing mengambil alih elemen video).
  useEffect(() => {
    if (!hasPermission || !isScanning) return
    const hints = new Map<DecodeHintType, unknown>([[DecodeHintType.POSSIBLE_FORMATS, [BarcodeFormat.QR_CODE]]])
    const reader = new BrowserMultiFormatReader(hints)
    let timer = 0
    let stopped = false
    const tick = () => {
      if (stopped) return
      const video = videoRef.current
      if (video && video.readyState >= 2 && video.videoWidth > 0) {
        try {
          const result = reader.decodeBitmap(reader.createBinaryBitmap(video))
          const text = result.getText().trim()
          if (text) {
            handleResult(text)
            return
          }
        } catch {
          /* belum ada QR di bingkai ini */
        }
      }
      timer = window.setTimeout(tick, SCAN_INTERVAL_MS)
    }
    timer = window.setTimeout(tick, SCAN_INTERVAL_MS)
    return () => {
      stopped = true
      window.clearTimeout(timer)
    }
  }, [hasPermission, isScanning, handleResult, streamId])

  const resetScan = useCallback(() => {
    setScannedResult(null)
    setIsScanning(true)
    if (!streamRef.current) void startCamera()
  }, [startCamera])

  return { videoRef, hasPermission, errorMsg, scannedResult, isScanning, resetScan }
}
