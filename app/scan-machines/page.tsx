'use client'

import { useEffect, useRef, useState, useCallback } from 'react'
import { useRouter } from 'next/navigation'
import { X, CameraOff, AlertCircle, ExternalLink, RefreshCw } from 'lucide-react'
import { BrowserMultiFormatReader, NotFoundException } from '@zxing/library'
import { App } from '@capacitor/app'
import { Capacitor } from '@capacitor/core'

export default function MachinesScanPage() {
  const router = useRouter()
  const videoRef = useRef<HTMLVideoElement>(null)

  const [hasPermission, setHasPermission] = useState<boolean | null>(null)
  const [errorMsg, setErrorMsg] = useState<string>('')
  const [stream, setStream] = useState<MediaStream | null>(null)
  const [scannedResult, setScannedResult] = useState<string | null>(null)
  const [isScanning, setIsScanning] = useState<boolean>(true)
  
  const isScanningRef = useRef<boolean>(true)

  useEffect(() => {
    isScanningRef.current = isScanning
  }, [isScanning])

  const startCamera = useCallback(async () => {
    if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
      setHasPermission(false)
      setErrorMsg('Akses kamera diblokir. Pastikan Anda menggunakan koneksi HTTPS.')
      return
    }

    try {
      const mediaStream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: 'environment' }
      })
      setStream(mediaStream)
      setHasPermission(true)
      if (videoRef.current) {
        videoRef.current.srcObject = mediaStream
        await videoRef.current.play().catch(console.error)
      }
    } catch (err: any) {
      console.error("Error accessing camera:", err)
      setHasPermission(false)
      if (err.name === 'NotAllowedError') {
        setErrorMsg('Izin kamera ditolak. Silakan izinkan akses kamera di pengaturan browser.')
      } else if (err.name === 'NotFoundError') {
        setErrorMsg('Kamera tidak ditemukan pada perangkat ini.')
      } else {
        setErrorMsg('Terjadi kesalahan saat mengakses kamera.')
      }
    }
  }, [])

  useEffect(() => {
    startCamera()
    return () => {
      if (stream) stream.getTracks().forEach(track => track.stop())
    }
  }, [startCamera])

  useEffect(() => {
    if (hasPermission && stream && videoRef.current) {
      if (videoRef.current.srcObject !== stream) {
        videoRef.current.srcObject = stream
        videoRef.current.play().catch(console.error)
      }
    }
  }, [hasPermission, stream])

  useEffect(() => {
    if (!hasPermission || !stream || !videoRef.current) return
    const codeReader = new BrowserMultiFormatReader()
    let active = true

    const runScanner = async () => {
      while (active && videoRef.current) {
        if (isScanningRef.current) {
          try {
            const result = await codeReader.decodeFromVideoElement(videoRef.current)
            if (result && active && isScanningRef.current) {
              const text = result.getText()
              isScanningRef.current = false
              setIsScanning(false)
              setScannedResult(text)
              if (navigator.vibrate) navigator.vibrate(200)

              if (text.startsWith('http://') || text.startsWith('https://')) {
                window.location.href = text
              } else if (text.startsWith('/')) {
                router.push(text)
              }
            }
          } catch (err) {
            if (!(err instanceof NotFoundException)) console.error("Scan error:", err)
          }
        }
        await new Promise((resolve) => setTimeout(resolve, 200))
      }
    }

    runScanner()
    
    let backButtonListener: any = null
    if (Capacitor.isNativePlatform()) {
      backButtonListener = App.addListener('backButton', () => router.push('/'))
    }

    return () => {
      active = false
      codeReader.reset()
      if (backButtonListener) backButtonListener.then((l: any) => l.remove())
    }
  }, [hasPermission, stream, router])

  const handleResetScan = async () => {
    setScannedResult(null)
    if (stream) stream.getTracks().forEach(track => track.stop())
    await startCamera()
    setIsScanning(true)
    isScanningRef.current = true
  }

  return (
    <main className="relative w-full h-screen bg-[#082f49] overflow-hidden flex flex-col items-center justify-center font-mono">
      <header className="absolute top-0 left-0 w-full p-4 flex justify-between items-center z-50">
        <button onClick={() => router.push('/')} className="p-3 bg-cyan-950/80 text-cyan-50 rounded-none border border-cyan-500/50 backdrop-blur-md hover:bg-cyan-900 transition" aria-label="Kembali">
          <X size={28} />
        </button>
        <div className="bg-cyan-950/80 text-cyan-400 px-5 py-2.5 rounded-none backdrop-blur-md font-black text-sm tracking-[0.2em] uppercase border border-cyan-500/50">
          MACHINE_SCAN
        </div>
        <div className="w-12" />
      </header>

      {hasPermission === true && (
        <>
          <video ref={videoRef} autoPlay playsInline muted className="absolute inset-0 w-full h-full object-cover contrast-125 grayscale-[30%]" />
          <div className="absolute inset-0 pointer-events-none flex items-center justify-center z-10">
            <div className="absolute inset-0 bg-[#082f49]/40" />
            
            {/* Sci-Fi Target Bracket */}
            <div className={`relative w-70 h-70 md:w-100 md:h-100 bg-transparent shadow-[0_0_0_9999px_rgba(8,47,73,0.7)] overflow-hidden transition-colors ${scannedResult ? 'border border-cyan-400 bg-cyan-500/10' : ''}`}>
              <div className="absolute top-0 left-0 w-8 h-8 border-t-2 border-l-2 border-cyan-400" />
              <div className="absolute top-0 right-0 w-8 h-8 border-t-2 border-r-2 border-cyan-400" />
              <div className="absolute bottom-0 left-0 w-8 h-8 border-b-2 border-l-2 border-cyan-400" />
              <div className="absolute bottom-0 right-0 w-8 h-8 border-b-2 border-r-2 border-cyan-400" />
              
              <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-2 h-2 bg-cyan-400 rounded-full opacity-50" />
              
              {isScanning && <div className="absolute top-0 left-0 w-full h-[2px] bg-cyan-400 shadow-[0_0_10px_2px_rgba(34,211,238,0.8)] animate-[scan_2s_linear_infinite]" />}
            </div>
          </div>

          <div className="absolute bottom-12 z-20 text-center flex flex-col items-center gap-3 px-6 w-full max-w-md">
            {scannedResult ? (
              <div className="bg-[#082f49]/90 backdrop-blur-md p-5 border border-cyan-500/50 text-cyan-50 w-full flex flex-col items-center gap-3 shadow-[0_0_20px_rgba(34,211,238,0.2)]">
                <p className="text-xs text-cyan-400 uppercase tracking-[0.2em] font-bold">DATA_TERDETEKSI</p>
                <p className="font-bold text-sm break-all line-clamp-2">{scannedResult}</p>
                <div className="flex gap-2 w-full mt-2">
                  <button onClick={handleResetScan} className="flex-1 flex items-center justify-center gap-2 bg-slate-800 border border-slate-600 hover:bg-slate-700 text-white font-bold py-3 px-4 transition text-xs uppercase tracking-wider">
                    <RefreshCw size={16} /> RESET
                  </button>
                  {(scannedResult.startsWith('http://') || scannedResult.startsWith('https://')) && (
                    <a href={scannedResult} target="_blank" rel="noopener noreferrer" className="flex-1 flex items-center justify-center gap-2 bg-cyan-600 hover:bg-cyan-500 text-white font-bold py-3 px-4 transition text-xs uppercase tracking-wider">
                      <ExternalLink size={16} /> EXECUTE
                    </a>
                  )}
                </div>
              </div>
            ) : (
              <p className="text-cyan-400 font-bold bg-[#082f49]/80 px-6 py-3 border border-cyan-500/30 backdrop-blur-sm animate-pulse tracking-widest text-sm">
                [ SCAN GAMBAR MESIN ]
              </p>
            )}
          </div>
        </>
      )}

      {hasPermission === false && (
        <div className="flex flex-col items-center justify-center p-8 text-center z-20">
          <div className="bg-red-950/50 p-6 border border-red-500/30 mb-6"><CameraOff size={64} className="text-red-500" /></div>
          <h2 className="text-2xl font-black text-white mb-4 flex items-center gap-2 tracking-widest"><AlertCircle className="text-red-500" /> SYSTEM_ERROR</h2>
          <p className="text-cyan-100/70 font-medium max-w-md leading-relaxed">{errorMsg}</p>
          <button onClick={() => router.push('/')} className="mt-8 bg-cyan-500 text-[#082f49] font-black px-8 py-4 hover:bg-cyan-400 transition tracking-widest uppercase">KEMBALI</button>
        </div>
      )}

      <style dangerouslySetInnerHTML={{__html: `@keyframes scan { 0%, 100% { transform: translateY(0); opacity: 0; } 10%, 90% { opacity: 1; } 50% { transform: translateY(278px); } } @media (min-width: 768px) { @keyframes scan { 0%, 100% { transform: translateY(0); opacity: 0; } 10%, 90% { opacity: 1; } 50% { transform: translateY(398px); } } }`}} />
    </main>
  )
}