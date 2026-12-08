'use client'

import { useRouter } from 'next/navigation'
import { X, CameraOff, AlertCircle, ExternalLink, RefreshCw } from 'lucide-react'
import { useQrScanner } from '@/lib/scanner'

export default function AnimalsScanPage() {
  const router = useRouter()
  const { videoRef, hasPermission, errorMsg, scannedResult, isScanning, resetScan: handleResetScan } = useQrScanner()

  return (
    <main className="relative w-full h-screen bg-[#022c22] overflow-hidden flex flex-col items-center justify-center">
      <header className="absolute top-0 left-0 w-full p-4 flex justify-between items-center z-50">
        <button onClick={() => router.push('/')} className="p-3 bg-emerald-900/50 text-emerald-50 rounded-full backdrop-blur-md hover:bg-emerald-800/80 transition" aria-label="Kembali">
          <X size={28} />
        </button>
        <div className="bg-emerald-900/50 text-emerald-50 px-5 py-2.5 rounded-full backdrop-blur-md font-black text-sm tracking-widest uppercase border border-emerald-500/30">
          Animal AR
        </div>
        <div className="w-12" />
      </header>

      {hasPermission === true && (
        <>
          <video ref={videoRef} autoPlay playsInline muted className="absolute inset-0 w-full h-full object-cover saturate-[1.2]" />
          <div className="absolute inset-0 pointer-events-none flex items-center justify-center z-10">
            <div className="absolute inset-0 bg-[#064e3b]/30" />
            <div className={`relative w-70 h-70 md:w-100 md:h-100 bg-transparent shadow-[0_0_0_9999px_rgba(2,44,34,0.7)] rounded-full overflow-hidden transition-colors ${scannedResult ? 'border-4 border-emerald-500' : ''}`}>
              <div className="absolute top-2 left-1/2 -translate-x-1/2 w-16 h-2 bg-emerald-400 rounded-full opacity-60" />
              <div className="absolute bottom-2 left-1/2 -translate-x-1/2 w-16 h-2 bg-emerald-400 rounded-full opacity-60" />
              <div className="absolute left-2 top-1/2 -translate-y-1/2 w-2 h-16 bg-emerald-400 rounded-full opacity-60" />
              <div className="absolute right-2 top-1/2 -translate-y-1/2 w-2 h-16 bg-emerald-400 rounded-full opacity-60" />
              {isScanning && <div className="absolute top-0 left-0 w-full h-2 bg-emerald-400/80 shadow-[0_0_15px_4px_rgba(52,211,153,0.6)] animate-[scan_3s_ease-in-out_infinite]" />}
            </div>
          </div>

          <div className="absolute bottom-12 z-20 text-center flex flex-col items-center gap-3 px-6 w-full max-w-md">
            {scannedResult ? (
              <div className="bg-[#022c22]/90 backdrop-blur-md p-5 rounded-2xl border border-emerald-500/30 text-emerald-50 w-full flex flex-col items-center gap-3 shadow-2xl">
                <p className="text-xs text-emerald-300 uppercase tracking-wider font-bold">Hewan Terdeteksi</p>
                <p className="font-bold text-sm break-all line-clamp-2">{scannedResult}</p>
                <div className="flex gap-2 w-full mt-2">
                  <button onClick={handleResetScan} className="flex-1 flex items-center justify-center gap-2 bg-teal-800 hover:bg-teal-700 text-white font-bold py-3 px-4 rounded-xl transition text-xs">
                    <RefreshCw size={16} /> Scan Lagi
                  </button>
                  {(scannedResult.startsWith('http://') || scannedResult.startsWith('https://')) && (
                    <a href={scannedResult} target="_blank" rel="noopener noreferrer" className="flex-1 flex items-center justify-center gap-2 bg-emerald-600 hover:bg-emerald-500 text-white font-bold py-3 px-4 rounded-xl transition text-xs">
                      <ExternalLink size={16} /> Buka AR
                    </a>
                  )}
                </div>
              </div>
            ) : (
              <p className="text-emerald-50 font-bold bg-[#064e3b]/70 px-6 py-3 rounded-full backdrop-blur-sm border border-emerald-500/20 animate-pulse">
                Arahkan ke gambar hewan
              </p>
            )}
          </div>
        </>
      )}

      {hasPermission === false && (
        <div className="flex flex-col items-center justify-center p-8 text-center z-20">
          <div className="bg-red-900/30 p-6 rounded-full mb-6"><CameraOff size={64} className="text-red-400" /></div>
          <h2 className="text-2xl font-black text-white mb-4 flex items-center gap-2"><AlertCircle className="text-red-400" /> Akses Terhalang</h2>
          <p className="text-teal-100 font-medium max-w-md leading-relaxed">{errorMsg}</p>
          <button onClick={() => router.push('/')} className="mt-8 bg-emerald-500 text-emerald-950 font-black px-8 py-4 rounded-full hover:bg-emerald-400 transition">Kembali ke Beranda</button>
        </div>
      )}

      <style dangerouslySetInnerHTML={{__html: `@keyframes scan { 0%, 100% { transform: translateY(0); opacity: 0; } 10%, 90% { opacity: 1; } 50% { transform: translateY(276px); } } @media (min-width: 768px) { @keyframes scan { 0%, 100% { transform: translateY(0); opacity: 0; } 10%, 90% { opacity: 1; } 50% { transform: translateY(396px); } } }`}} />
    </main>
  )
}