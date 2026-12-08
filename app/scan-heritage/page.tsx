'use client'

import { useRouter } from 'next/navigation'
import { X, CameraOff, AlertCircle, ExternalLink, RefreshCw } from 'lucide-react'
import { useQrScanner } from '@/lib/scanner'

export default function HeritageScanPage() {
  const router = useRouter()
  const { videoRef, hasPermission, errorMsg, scannedResult, isScanning, resetScan: handleResetScan } = useQrScanner()

  return (
    <main className="relative w-full h-screen bg-[#1c1917] overflow-hidden flex flex-col items-center justify-center">
      <header className="absolute top-0 left-0 w-full p-4 flex justify-between items-center z-50">
        <button onClick={() => router.push('/')} className="p-3 bg-amber-900/50 text-amber-50 rounded-full backdrop-blur-md hover:bg-amber-800/80 transition" aria-label="Kembali">
          <X size={28} />
        </button>
        <div className="bg-amber-900/50 text-amber-50 px-5 py-2.5 rounded-full backdrop-blur-md font-black text-sm tracking-widest uppercase border border-amber-500/30">
          Heritage AR
        </div>
        <div className="w-12" />
      </header>

      {hasPermission === true && (
        <>
          <video ref={videoRef} autoPlay playsInline muted className="absolute inset-0 w-full h-full object-cover sepia-[0.2]" />
          <div className="absolute inset-0 pointer-events-none flex items-center justify-center z-10">
            <div className="absolute inset-0 bg-[#451a03]/30" />
            <div className={`relative w-70 h-70 md:w-100 md:h-100 bg-transparent shadow-[0_0_0_9999px_rgba(28,25,23,0.6)] rounded-xl overflow-hidden transition-colors ${scannedResult ? 'border-4 border-amber-500' : ''}`}>
              <div className="absolute top-0 left-0 w-12 h-12 border-t-4 border-l-4 border-amber-400 rounded-tl-xl" />
              <div className="absolute top-0 right-0 w-12 h-12 border-t-4 border-r-4 border-amber-400 rounded-tr-xl" />
              <div className="absolute bottom-0 left-0 w-12 h-12 border-b-4 border-l-4 border-amber-400 rounded-bl-xl" />
              <div className="absolute bottom-0 right-0 w-12 h-12 border-b-4 border-r-4 border-amber-400 rounded-br-xl" />
              {isScanning && <div className="absolute top-0 left-0 w-full h-1 bg-amber-400/80 shadow-[0_0_12px_3px_rgba(251,191,36,0.6)] animate-[scan_3s_ease-in-out_infinite]" />}
            </div>
          </div>

          <div className="absolute bottom-12 z-20 text-center flex flex-col items-center gap-3 px-6 w-full max-w-md">
            {scannedResult ? (
              <div className="bg-[#292524]/90 backdrop-blur-md p-5 rounded-2xl border border-amber-500/30 text-amber-50 w-full flex flex-col items-center gap-3 shadow-2xl">
                <p className="text-xs text-amber-300 uppercase tracking-wider font-bold">Landmark Ditemukan</p>
                <p className="font-bold text-sm break-all line-clamp-2">{scannedResult}</p>
                <div className="flex gap-2 w-full mt-2">
                  <button onClick={handleResetScan} className="flex-1 flex items-center justify-center gap-2 bg-stone-700 hover:bg-stone-600 text-white font-bold py-3 px-4 rounded-xl transition text-xs">
                    <RefreshCw size={16} /> Scan Lagi
                  </button>
                  {(scannedResult.startsWith('http://') || scannedResult.startsWith('https://')) && (
                    <a href={scannedResult} target="_blank" rel="noopener noreferrer" className="flex-1 flex items-center justify-center gap-2 bg-amber-600 hover:bg-amber-500 text-white font-bold py-3 px-4 rounded-xl transition text-xs">
                      <ExternalLink size={16} /> Buka AR
                    </a>
                  )}
                </div>
              </div>
            ) : (
              <p className="text-amber-50 font-bold bg-[#451a03]/70 px-6 py-3 rounded-full backdrop-blur-sm border border-amber-500/20 animate-pulse">
                Arahkan ke gambar bangunan bersejarah
              </p>
            )}
          </div>
        </>
      )}

      {hasPermission === false && (
        <div className="flex flex-col items-center justify-center p-8 text-center z-20">
          <div className="bg-red-900/30 p-6 rounded-full mb-6"><CameraOff size={64} className="text-red-400" /></div>
          <h2 className="text-2xl font-black text-white mb-4 flex items-center gap-2"><AlertCircle className="text-red-400" /> Akses Terhalang</h2>
          <p className="text-stone-300 font-medium max-w-md leading-relaxed">{errorMsg}</p>
          <button onClick={() => router.push('/')} className="mt-8 bg-amber-500 text-stone-900 font-black px-8 py-4 rounded-full hover:bg-amber-400 transition">Kembali ke Beranda</button>
        </div>
      )}

      <style dangerouslySetInnerHTML={{__html: `@keyframes scan { 0%, 100% { transform: translateY(0); opacity: 0; } 10%, 90% { opacity: 1; } 50% { transform: translateY(276px); } } @media (min-width: 768px) { @keyframes scan { 0%, 100% { transform: translateY(0); opacity: 0; } 10%, 90% { opacity: 1; } 50% { transform: translateY(396px); } } }`}} />
    </main>
  )
}