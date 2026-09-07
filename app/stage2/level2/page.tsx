'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { Volume2, ArrowLeft, ArrowRight, Sun, Moon, Sunrise, Sunset, Coffee, Bed, CheckCircle2, RotateCcw, Backpack, Droplets } from 'lucide-react'

// Konfigurasi Waktu dengan Warna Latar Konsisten & Posisi Benda Langit yang Akurat
const timeData = [
  { id: 'pagi', label: 'Pagi', skyBg: 'from-yellow-200 via-blue-100 to-blue-300', uiBg: 'bg-yellow-50', icon: Sunrise, desc: 'Pagi hari, matahari terbit.', sunPos: 'bottom-10 left-10 scale-90', sunColor: 'text-yellow-500' },
  { id: 'siang', label: 'Siang', skyBg: 'from-blue-400 via-blue-300 to-blue-500', uiBg: 'bg-blue-50', icon: Sun, desc: 'Siang hari, langit sangat terang.', sunPos: 'top-10 left-1/2 -translate-x-1/2 scale-125 drop-shadow-[0_0_30px_rgba(253,224,71,1)]', sunColor: 'text-yellow-200' },
  { id: 'sore', label: 'Sore', skyBg: 'from-orange-500 via-orange-400 to-red-400', uiBg: 'bg-orange-50', icon: Sunset, desc: 'Sore hari, langit berwarna jingga.', sunPos: 'bottom-10 right-10 scale-100', sunColor: 'text-orange-300' },
  { id: 'malam', label: 'Malam', skyBg: 'from-slate-900 via-indigo-950 to-black', uiBg: 'bg-indigo-950', icon: Moon, desc: 'Malam hari, langit biru gelap.', sunPos: 'top-12 right-12 scale-100 drop-shadow-[0_0_20px_rgba(255,255,255,0.8)]', sunColor: 'text-gray-100' },
]

// 4 Aktivitas untuk dicocokkan
const activities = [
  { id: 'sarapan', label: 'Makan Sarapan', icon: Coffee, correctTime: 'pagi', question: 'Kapan biasanya kita makan sarapan?' },
  { id: 'sekolah', label: 'Belajar di Sekolah', icon: Backpack, correctTime: 'siang', question: 'Kapan langit sangat terang saat kita di sekolah?' },
  { id: 'mandi', label: 'Mandi Sore', icon: Droplets, correctTime: 'sore', question: 'Kapan langit berwarna jingga dan kita waktunya mandi?' },
  { id: 'tidur', label: 'Tidur Malam', icon: Bed, correctTime: 'malam', question: 'Kapan langit menjadi gelap dan kita tidur?' }
]

export default function Level2Page() {
  const router = useRouter()
  const [step, setStep] = useState(1)
  
  // State Waktu Aktif
  const [activeTime, setActiveTime] = useState(timeData[0])
  const [timesExplored, setTimesExplored] = useState<string[]>(['pagi'])
  
  // State Aktivitas
  const [activityIndex, setActivityIndex] = useState(0)
  const [showFeedback, setShowFeedback] = useState<boolean | null>(null)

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

  // Narasi
  useEffect(() => {
    if (step === 1) speak("Mari mengenal waktu di Tugu Pahlawan. Sentuh tombol pagi, siang, sore, dan malam untuk melihat perubahan langit.")
    else if (step === 2 && activityIndex < activities.length) speak("Sekarang, mari mencocokkan kegiatan. " + activities[activityIndex].question)
  }, [step, activityIndex])

  // Logika Ubah Waktu (Eksplorasi)
  const handleTimeChange = (timeId: string) => {
    const selected = timeData.find(t => t.id === timeId)!
    setActiveTime(selected)
    speak(selected.label + ". " + selected.desc)
    
    if (!timesExplored.includes(timeId)) {
      setTimesExplored(prev => [...prev, timeId])
    }
    
    if (timesExplored.length === 3 && !timesExplored.includes(timeId)) {
      setTimeout(() => speak("Pintar sekali! Kamu sudah melihat semua perubahan waktu."), 2500)
    }
  }

  // Logika Menjawab Aktivitas
  const handleAnswer = (timeId: string) => {
    const currentActivity = activities[activityIndex]
    
    // Ubah visual Tugu secara otomatis ke waktu yang dipilih anak
    const selectedTimeData = timeData.find(t => t.id === timeId)!
    setActiveTime(selectedTimeData)

    if (timeId === currentActivity.correctTime) {
      setShowFeedback(true)
      speak(`Benar! Kita ${currentActivity.label} di waktu ${selectedTimeData.label}.`)
      
      setTimeout(() => {
        setShowFeedback(null)
        if (activityIndex < activities.length - 1) {
          setActivityIndex(prev => prev + 1)
          // Reset Tugu ke default pagi untuk pertanyaan berikutnya
          setActiveTime(timeData[0]) 
        } else {
          setActivityIndex(99) // Selesai
        }
      }, 4000)
    } else {
      setShowFeedback(false)
      speak("Kurang tepat. Coba perhatikan lagi pertanyaannya.")
      setTimeout(() => setShowFeedback(null), 2500)
    }
  }

  // Komponen Reusable Tugu Pahlawan
  const TuguPahlawan = () => (
    <div className={`relative w-full max-w-md mx-auto h-72 md:h-80 rounded-3xl border-8 border-slate-800 transition-all duration-[2000ms] ease-in-out flex flex-col justify-end items-center overflow-hidden shadow-inner bg-gradient-to-t ${activeTime.skyBg}`}>
      
      {/* Matahari / Bulan yang Bergerak Lambat */}
      <div className={`absolute transition-all duration-[2000ms] ease-in-out ${activeTime.sunPos}`}>
        <activeTime.icon size={80} className={`${activeTime.sunColor} transition-colors duration-[2000ms]`} fill="currentColor" />
      </div>

      {/* Awan Dekoratif */}
      <div className={`absolute top-12 left-10 w-20 h-6 bg-white/40 rounded-full blur-[2px] transition-opacity duration-1000 ${activeTime.id === 'malam' ? 'opacity-10' : 'opacity-100'}`} />
      <div className={`absolute top-20 right-12 w-24 h-8 bg-white/30 rounded-full blur-[2px] transition-opacity duration-1000 ${activeTime.id === 'malam' ? 'opacity-10' : 'opacity-100'}`} />

      {/* Siluet Tugu Pahlawan */}
      <div className="relative flex flex-col items-center z-10 transition-colors duration-1000">
        {/* Pucuk (Emas saat terang, gelap saat malam) */}
        <div className={`w-3 h-8 rounded-t-full z-20 transition-colors duration-1000 ${activeTime.id === 'malam' ? 'bg-yellow-900' : 'bg-yellow-400 shadow-[0_0_15px_rgba(250,204,21,0.8)]'}`} />
        
        {/* Badan Tugu (10 Lengkungan disimulasikan dengan garis vertikal) */}
        <div className={`w-16 h-48 md:h-56 flex justify-between px-[2px] border-x-4 transition-colors duration-1000
          ${activeTime.id === 'malam' ? 'bg-slate-800 border-slate-900' : 
            activeTime.id === 'sore' ? 'bg-orange-800 border-orange-900' : 
            'bg-slate-300 border-slate-400'}
        `}>
          <div className={`w-[2px] h-full ${activeTime.id === 'malam' ? 'bg-slate-700' : 'bg-slate-400/50'}`} />
          <div className={`w-[2px] h-full ${activeTime.id === 'malam' ? 'bg-slate-700' : 'bg-slate-400/50'}`} />
          <div className={`w-[2px] h-full ${activeTime.id === 'malam' ? 'bg-slate-700' : 'bg-slate-400/50'}`} />
        </div>
        
        {/* Dudukan/Base Tugu */}
        <div className={`w-40 h-10 rounded-t-xl border-t-4 flex justify-center items-center transition-colors duration-1000
          ${activeTime.id === 'malam' ? 'bg-slate-900 border-slate-700' : 'bg-slate-600 border-slate-500'}
        `}>
          <div className="w-12 h-3 bg-yellow-500/30 rounded-sm" />
        </div>
        <div className={`w-48 h-6 rounded-t-lg transition-colors duration-1000 ${activeTime.id === 'malam' ? 'bg-black' : 'bg-slate-800'}`} />
      </div>
    </div>
  )

  return (
    <main className={`min-h-screen font-sans pb-24 transition-colors duration-1000 ${activeTime.id === 'malam' && step === 1 ? 'text-gray-100' : 'text-[#1e3a8a]'} ${activeTime.uiBg}`}>
      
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
          <p className="text-xs md:text-sm font-bold text-blue-200">Level 2: Konsep Waktu</p>
          <h1 className="text-lg md:text-xl font-black">Tugu Pahlawan</h1>
        </div>
      </header>

      <div className="max-w-4xl mx-auto p-4 md:p-8 mt-2">
        
        {/* ======================================================
            AKTIVITAS 1: EKSPLORASI WAKTU
        ====================================================== */}
        {step === 1 && (
          <section className="flex flex-col items-center animate-in fade-in duration-700 w-full">
            <div className={`border-4 rounded-3xl p-4 md:p-6 w-full text-center shadow-2xl mb-8 transition-colors duration-1000 ${activeTime.id === 'malam' ? 'bg-slate-800 border-slate-600 text-white' : 'bg-white border-[#1e3a8a]'}`}>
              
              <button 
                onClick={() => speak("Sentuh tombol di bawah untuk melihat perubahan langit di Tugu Pahlawan.")}
                className={`mx-auto mb-4 p-3 rounded-full hover:scale-105 transition shadow-sm border-2 ${activeTime.id === 'malam' ? 'bg-slate-700 text-blue-300 border-slate-600' : 'bg-blue-50 text-blue-800 border-blue-100'}`}
              >
                <Volume2 size={32} />
              </button>
              
              <h2 className="text-2xl font-black mb-2">Suasana Tugu Pahlawan</h2>
              <p className={`text-lg font-bold mb-6 py-2 rounded-xl border-2 ${activeTime.id === 'malam' ? 'bg-slate-700 border-slate-600 text-gray-200' : 'bg-gray-100 border-gray-200 text-gray-600'}`}>
                Pilih waktu di bawah ini
              </p>

              {/* RENDER TUGU */}
              <div className="mb-8">
                <TuguPahlawan />
              </div>

              {/* TOMBOL WAKTU (4 KOTAK) */}
              <div className="grid grid-cols-2 md:grid-cols-4 gap-3 md:gap-4">
                {timeData.map((time) => {
                  const Icon = time.icon
                  const isSelected = activeTime.id === time.id
                  return (
                    <button
                      key={time.id}
                      onClick={() => handleTimeChange(time.id)}
                      className={`flex flex-col items-center justify-center py-4 md:py-6 rounded-2xl border-b-[6px] active:translate-y-[6px] active:border-b-0 transition-all focus:ring-4 focus:ring-blue-400
                        ${isSelected ? 'bg-blue-600 border-blue-800 text-white shadow-md' : 
                          activeTime.id === 'malam' ? 'bg-slate-700 border-slate-900 text-gray-300 hover:bg-slate-600' : 
                          'bg-white border-gray-300 text-gray-600 hover:bg-gray-50 shadow-sm'}
                      `}
                    >
                      <Icon size={40} className={`mb-2 ${isSelected ? 'animate-pulse' : ''}`} />
                      <span className="font-black text-lg md:text-xl">{time.label}</span>
                    </button>
                  )
                })}
              </div>
            </div>

            {/* TOMBOL LANJUT */}
            {timesExplored.length === 4 && (
              <button 
                onClick={() => {
                  setStep(2)
                  setActiveTime(timeData[0]) // Reset ke Pagi saat masuk Step 2
                }}
                className="flex items-center gap-3 bg-[#10b981] text-white text-2xl font-black py-4 px-10 rounded-full shadow-[0_8px_0_#047857] active:translate-y-[8px] active:shadow-none transition-all animate-bounce"
              >
                Lanjut Bermain <ArrowRight size={28} />
              </button>
            )}
          </section>
        )}

        {/* ======================================================
            AKTIVITAS 2: MENCOCOKKAN AKTIVITAS
        ====================================================== */}
        {step === 2 && (
          <section className="flex flex-col items-center animate-in slide-in-from-right duration-500 w-full">
            <div className="bg-white border-4 border-[#1e3a8a] rounded-3xl p-4 md:p-6 w-full text-center shadow-2xl mb-8 min-h-[500px]">
              
              {activityIndex < activities.length ? (
                <>
                  <button 
                    onClick={() => speak(activities[activityIndex].question)}
                    className="mx-auto mb-4 bg-blue-50 text-blue-800 p-3 rounded-full hover:scale-105 transition shadow-sm border-2 border-blue-100"
                  >
                    <Volume2 size={32} />
                  </button>
                  
                  <h2 className="text-2xl font-black text-[#1e3a8a] mb-6">Cocokkan Waktu!</h2>
                  
                  {/* TUGU MINI SEBAGAI FEEDBACK VISUAL (Bisa berubah saat ditekan) */}
                  <div className="mb-6 transform scale-75 md:scale-90 origin-top">
                    <TuguPahlawan />
                  </div>

                  {/* KARTU AKTIVITAS */}
                  <div className="flex flex-col items-center justify-center bg-[#f8fafc] w-full max-w-sm mx-auto py-6 rounded-3xl border-4 border-dashed border-blue-300 mb-8 animate-in zoom-in -mt-16 md:-mt-8 relative z-20 shadow-lg">
                    <div className="w-24 h-24 mb-3 bg-white rounded-full shadow-inner border-4 border-blue-100 flex items-center justify-center text-blue-600">
                       {(() => {
                         const CurrentIcon = activities[activityIndex].icon
                         return <CurrentIcon size={56} />
                       })()}
                    </div>
                    <span className="text-2xl font-black text-blue-800 bg-blue-100 px-6 py-2 rounded-full border-2 border-blue-200">
                      {activities[activityIndex].label}
                    </span>
                  </div>

                  {/* PILIHAN JAWABAN WAKTU */}
                  <div className="grid grid-cols-2 md:grid-cols-4 gap-3">
                    {timeData.map((time) => {
                      const Icon = time.icon
                      // Warna tombol mengikuti warna background waktu tersebut agar konsisten
                      const btnColor = time.id === 'pagi' ? 'bg-yellow-400 border-yellow-600' :
                                       time.id === 'siang' ? 'bg-blue-400 border-blue-600' :
                                       time.id === 'sore' ? 'bg-orange-500 border-orange-700' :
                                       'bg-indigo-700 border-indigo-900 text-white'

                      return (
                        <button
                          key={time.id}
                          onClick={() => handleAnswer(time.id)}
                          disabled={showFeedback !== null}
                          className={`flex flex-col items-center justify-center py-4 rounded-2xl border-b-[6px] transition-transform active:scale-95 active:border-b-0 active:translate-y-[6px] shadow-md ${btnColor} ${showFeedback !== null ? 'opacity-50' : 'hover:scale-105'}`}
                        >
                          <Icon size={36} className="mb-1" />
                          <span className="font-black text-lg">{time.label}</span>
                        </button>
                      )
                    })}
                  </div>

                  {/* FEEDBACK A11Y */}
                  <div className="mt-6 h-12 flex items-center justify-center" aria-live="polite">
                    {showFeedback === true && (
                      <div className="flex items-center gap-2 text-green-700 animate-in zoom-in font-black text-xl bg-green-100 px-6 py-2 rounded-full border-4 border-green-400 shadow-lg">
                        <CheckCircle2 size={28} /> Benar Sekali!
                      </div>
                    )}
                    {showFeedback === false && (
                      <div className="flex items-center gap-2 text-red-600 animate-in shake font-black text-lg bg-red-100 px-6 py-2 rounded-full border-4 border-red-300">
                        <RotateCcw size={24} /> Ups, coba waktu lain!
                      </div>
                    )}
                  </div>
                </>
              ) : (
                /* HALAMAN SELESAI */
                <div className="flex flex-col items-center justify-center py-12 animate-in zoom-in">
                  <CheckCircle2 size={120} className="text-[#10b981] mb-6 drop-shadow-lg" />
                  <h2 className="text-4xl font-black text-[#047857] mb-4">Luar Biasa!</h2>
                  <p className="text-xl font-bold text-gray-600 mb-8">Kamu sudah menguasai konsep waktu hari.</p>
                  
                  <button 
                    onClick={() => {
                      localStorage.setItem('nusar_stage2_progress', '3')
                      router.push('/stage2')
                    }}
                    className="flex items-center gap-3 bg-[#1e3a8a] text-white text-2xl font-black py-4 px-12 rounded-full shadow-[0_8px_0_#1e3a8a] active:translate-y-[8px] active:shadow-none transition-all animate-bounce"
                  >
                    Selesai Level 2!
                  </button>
                </div>
              )}
            </div>
          </section>
        )}
      </div>

      {/* Animasi Tambahan CSS */}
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