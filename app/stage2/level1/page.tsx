'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { Volume2, ArrowLeft, ArrowRight, ArrowUp, ArrowDown, CheckCircle2, MapPin, Home, UserRound, Map, Flag } from 'lucide-react'

// Peta Koordinat (3x3) - Bentuk "L" sesuai gambar
// 0: Rintangan (Rumput), 1: Jalanan
const MAP_LAYOUT = [
  [1, 0, 0], // y = 0 (Kiri Atas adalah START)
  [1, 0, 0], // y = 1 (Jalan turun)
  [1, 1, 1], // y = 2 (Kiri Bawah Rumah 2, Kanan Bawah Rumah 3)
]

export default function Level1Page() {
  const router = useRouter()
  
  // State Pemain & Target
  const [playerPos, setPlayerPos] = useState({ x: 0, y: 0 }) // Start: Kiri Atas (0,0)
  const [targetHouse, setTargetHouse] = useState(2) // Mulai cari Rumah 2
  
  // State Animasi & Feedback
  const [isShaking, setIsShaking] = useState(false)
  const [showSuccessOverlay, setShowSuccessOverlay] = useState(false)
  const [levelComplete, setLevelComplete] = useState(false)

  // Fungsi Audio (A11y)
  const speak = (text: string) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel()
      const utterance = new SpeechSynthesisUtterance(text)
      utterance.lang = 'id-ID'
      utterance.rate = 0.85 
      window.speechSynthesis.speak(utterance)
    }
  }

  // Narasi Awal & Saat Target Berubah
  useEffect(() => {
    if (targetHouse === 2 && !showSuccessOverlay) {
      speak("Kita mulai di bendera merah. Ayo turun ke bawah menuju Rumah nomor dua!")
    } else if (targetHouse === 3 && !showSuccessOverlay) {
      speak("Bagus! Sekarang, belok ke kanan menuju Rumah nomor tiga!")
    }
  }, [targetHouse, showSuccessOverlay])

  // Logika Pergerakan Karakter
  const handleMove = (dx: number, dy: number, dirName: string) => {
    if (showSuccessOverlay || levelComplete) return

    const newX = playerPos.x + dx
    const newY = playerPos.y + dy

    // Cek Batas Peta & Rintangan (Tembok/Rumput)
    if (newX < 0 || newX > 2 || newY < 0 || newY > 2 || MAP_LAYOUT[newY][newX] === 0) {
      speak("Ups, tidak bisa lewat rumput! Ikuti jalan aspal.")
      setIsShaking(true)
      setTimeout(() => setIsShaking(false), 500)
      return
    }

    // Eksekusi Jalan
    speak(dirName)
    setPlayerPos({ x: newX, y: newY })

    // Evaluasi jika sampai di rumah
    if (newX === 0 && newY === 2) {
      // Sampai di Rumah 2 (Pojok Kiri Bawah)
      if (targetHouse === 2) {
        setTimeout(() => handleSuccess("Hore! Kamu sampai di rumah nomor dua.", 2), 400)
      }
    } else if (newX === 2 && newY === 2) {
      // Sampai di Rumah 3 (Pojok Kanan Bawah)
      if (targetHouse === 3) {
        setTimeout(() => handleSuccess("Luar biasa! Kamu sampai di rumah nomor tiga.", 3), 400)
      }
    }
  }

  const handleSuccess = (msg: string, completedHouse: number) => {
    speak(msg)
    setShowSuccessOverlay(true)
    
    setTimeout(() => {
      setShowSuccessOverlay(false)
      if (completedHouse === 2) {
        setTargetHouse(3)
      } else {
        setLevelComplete(true)
      }
    }, 3500)
  }

  return (
    <main className="min-h-screen bg-[#f0f4f8] text-[#1e293b] font-sans pb-24">
      
      {/* HEADER */}
      <header className="bg-[#1e3a8a] text-white p-4 flex items-center gap-4 shadow-md sticky top-0 z-50">
        <button 
          onClick={() => router.push('/stage2')}
          className="flex items-center gap-2 px-4 py-2 bg-white/20 border-2 border-transparent hover:bg-white/30 hover:border-white rounded-2xl transition-all active:scale-95 shadow-sm"
          aria-label="Kembali ke Menu Utama"
        >
          <ArrowLeft size={28} />
          <span className="font-bold text-base md:text-lg hidden md:block">Kembali</span>
        </button>
        <div className="flex-1">
          <p className="text-xs md:text-sm font-bold opacity-90 text-blue-200">Level 1: Konsep Ruang</p>
          <h1 className="text-lg md:text-xl font-black">Lorong Peneleh</h1>
        </div>
      </header>

      <div className="max-w-md mx-auto p-4 md:p-6 mt-2">
        <div className="bg-white border-4 border-[#1e3a8a] rounded-3xl p-4 w-full text-center shadow-xl mb-6 relative">
          
          <button 
            onClick={() => {
              if (targetHouse === 2) speak("Ayo turun ke bawah menuju Rumah nomor dua!")
              if (targetHouse === 3) speak("Ayo belok ke kanan menuju Rumah nomor tiga!")
            }}
            className="mx-auto mb-4 bg-blue-50 text-blue-800 p-3 rounded-full hover:scale-105 transition shadow-sm border-2 border-blue-100"
          >
            <Volume2 size={32} />
          </button>
          
          <h2 className="text-2xl font-black text-[#1e3a8a] mb-2">Peta Kampung</h2>
          <p className="text-lg font-bold text-gray-700 mb-6 bg-gray-100 py-2 rounded-xl border-2 border-gray-200" aria-live="polite">
            {levelComplete ? 'Semua Rumah Ditemukan!' : `Target: Rumah No. ${targetHouse}`}
          </p>

          {/* =========================================
              MINI-GAME PETA 2D (GRID 3x3) 
          ========================================= */}
          <div className={`relative mx-auto w-[260px] h-[260px] md:w-[320px] md:h-[320px] bg-[#65a30d] border-8 border-[#3f6212] rounded-3xl shadow-inner overflow-hidden transition-transform duration-100 ${isShaking ? 'animate-shake' : ''}`}>
            
            {/* RENDER TILES PETA */}
            <div className="grid grid-cols-3 grid-rows-3 w-full h-full absolute inset-0">
              {MAP_LAYOUT.map((row, y) => (
                row.map((cell, x) => (
                  <div key={`${x}-${y}`} className="relative flex items-center justify-center border-[1px] border-black/10">
                    
                    {/* Render Jalanan (1) vs Rumput (0) */}
                    {cell === 1 ? (
                      <div className="absolute inset-0 bg-[#cbd5e1] border-2 border-[#94a3b8]" /> // Jalan Aspal
                    ) : (
                      <div className="absolute inset-0 bg-[#84cc16] opacity-70 bg-[url('https://www.transparenttextures.com/patterns/cubes.png')]" /> // Rumput
                    )}

                    {/* Titik Awal (Start - 0,0) */}
                    {x === 0 && y === 0 && targetHouse === 2 && (
                      <div className="z-10 opacity-50 mb-8">
                        <Flag size={24} className="text-red-600 fill-red-600" />
                      </div>
                    )}

                    {/* Ikon Rumah 2 (Koordinat 0,2 - Kiri Bawah) */}
                    {x === 0 && y === 2 && (
                      <div className={`z-10 flex flex-col items-center ${targetHouse === 2 ? 'animate-pulse scale-110' : 'opacity-50 scale-90'} transition-all`}>
                        <div className="bg-orange-500 p-2 md:p-3 rounded-xl border-2 border-white shadow-lg">
                          <Home size={28} className="text-white" />
                        </div>
                        <span className="font-black text-xs md:text-sm text-white bg-orange-700 px-3 py-1 rounded-full -mt-2 border-2 border-white">No.2</span>
                      </div>
                    )}

                    {/* Ikon Rumah 3 (Koordinat 2,2 - Kanan Bawah) */}
                    {x === 2 && y === 2 && (
                      <div className={`z-10 flex flex-col items-center ${targetHouse === 3 ? 'animate-pulse scale-110' : 'opacity-50 scale-90'} transition-all`}>
                        <div className="bg-teal-500 p-2 md:p-3 rounded-xl border-2 border-white shadow-lg">
                          <Home size={28} className="text-white" />
                        </div>
                        <span className="font-black text-xs md:text-sm text-white bg-teal-700 px-3 py-1 rounded-full -mt-2 border-2 border-white">No.3</span>
                      </div>
                    )}
                  </div>
                ))
              ))}
            </div>

            {/* AVATAR PEMAIN (ANIMASI MELUNCUR) */}
            {/* KUNCI PERBAIKAN: Penambahan top-0 left-0 agar translate(0,0) akurat */}
            <div 
              className="absolute top-0 left-0 z-30 flex items-center justify-center transition-transform duration-300 ease-out"
              style={{
                width: '33.333%', 
                height: '33.333%',
                transform: `translate(${playerPos.x * 100}%, ${playerPos.y * 100}%)`
              }}
            >
              <div className="relative flex flex-col items-center justify-center">
                <MapPin size={28} className="text-red-500 animate-bounce drop-shadow-md z-40 -mb-2" fill="currentColor" />
                <div className="bg-blue-600 text-white p-2 rounded-full border-4 border-white shadow-xl flex items-center justify-center">
                  <UserRound size={28} strokeWidth={3} />
                </div>
              </div>
            </div>

            {/* OVERLAY BERHASIL MENCAPAI TARGET */}
            {showSuccessOverlay && (
              <div className="absolute inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center animate-in fade-in zoom-in duration-300">
                 <div className="bg-white px-6 py-4 rounded-3xl border-4 border-green-500 shadow-2xl flex flex-col items-center">
                    <CheckCircle2 size={60} className="text-green-500 mb-2" />
                    <span className="font-black text-2xl text-green-700">Sampai!</span>
                 </div>
              </div>
            )}
          </div>
        </div>

        {/* =========================================
            D-PAD KONTROLER ARAH (UKURAN BESAR)
        ========================================= */}
        {!levelComplete ? (
          <div className="grid grid-cols-3 grid-rows-3 gap-2 w-64 h-64 mx-auto bg-[#e2e8f0] p-4 rounded-full shadow-[inset_0_4px_15px_rgba(0,0,0,0.1)] border-4 border-gray-300">
            <div />
            {/* ATAS */}
            <button 
              onClick={() => handleMove(0, -1, 'Atas')}
              disabled={showSuccessOverlay}
              className="flex items-center justify-center rounded-2xl bg-white text-[#1e3a8a] border-b-[6px] border-gray-400 active:border-b-0 active:translate-y-[6px] transition-all shadow-md focus:ring-4 focus:ring-blue-300 disabled:opacity-50"
            >
              <ArrowUp size={48} strokeWidth={4} />
            </button>
            <div />
            
            {/* KIRI */}
            <button 
              onClick={() => handleMove(-1, 0, 'Kiri')}
              disabled={showSuccessOverlay}
              className="flex items-center justify-center rounded-2xl bg-white text-[#1e3a8a] border-b-[6px] border-gray-400 active:border-b-0 active:translate-y-[6px] transition-all shadow-md focus:ring-4 focus:ring-blue-300 disabled:opacity-50"
            >
              <ArrowLeft size={48} strokeWidth={4} />
            </button>
            
            {/* TENGAH (IKON MAP/KOMPAS) */}
            <div className="flex items-center justify-center rounded-full bg-blue-100 border-4 border-blue-200 shadow-inner text-blue-500">
              <Map size={32} />
            </div>
            
            {/* KANAN */}
            <button 
              onClick={() => handleMove(1, 0, 'Kanan')}
              disabled={showSuccessOverlay}
              className="flex items-center justify-center rounded-2xl bg-white text-[#1e3a8a] border-b-[6px] border-gray-400 active:border-b-0 active:translate-y-[6px] transition-all shadow-md focus:ring-4 focus:ring-blue-300 disabled:opacity-50"
            >
              <ArrowRight size={48} strokeWidth={4} />
            </button>

            <div />
            {/* BAWAH */}
            <button 
              onClick={() => handleMove(0, 1, 'Bawah')}
              disabled={showSuccessOverlay}
              className="flex items-center justify-center rounded-2xl bg-white text-[#1e3a8a] border-b-[6px] border-gray-400 active:border-b-0 active:translate-y-[6px] transition-all shadow-md focus:ring-4 focus:ring-blue-300 disabled:opacity-50"
            >
              <ArrowDown size={48} strokeWidth={4} />
            </button>
            <div />
          </div>
        ) : (
          <button 
            onClick={() => {
              localStorage.setItem('nusar_stage2_progress', '2')
              router.push('/stage2')
            }}
            className="flex items-center justify-center gap-3 w-full bg-[#10b981] text-white text-2xl font-black py-5 rounded-full shadow-[0_8px_0_#047857] active:shadow-none active:translate-y-[8px] transition-all animate-bounce"
          >
            <CheckCircle2 size={32} /> Lanjut Unit 2!
          </button>
        )}
      </div>
      
      {/* CSS Tambahan untuk efek shake saat nabrak */}
      <style dangerouslySetInnerHTML={{__html: `
        @keyframes shake {
          0%, 100% { transform: translateX(0); }
          25% { transform: translateX(-8px); }
          50% { transform: translateX(8px); }
          75% { transform: translateX(-8px); }
        }
        .animate-shake {
          animation: shake 0.4s ease-in-out;
        }
      `}} />
    </main>
  )
}