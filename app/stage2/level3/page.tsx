'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { Volume2, ArrowLeft, CheckCircle2, RotateCcw, PlayCircle, Flag, Megaphone, Landmark, Star } from 'lucide-react'

// Data 3 Peristiwa 10 November
const storyCards = [
  { id: 1, label: 'Bendera Dirobek', fallbackIcon: Flag, color: 'text-red-600', bg: 'bg-red-50', border: 'border-red-500', desc: 'Pahlawan merobek warna biru pada bendera Belanda.' },
  { id: 2, label: 'Pidato Pahlawan', fallbackIcon: Megaphone, color: 'text-orange-600', bg: 'bg-orange-50', border: 'border-orange-500', desc: 'Bung Tomo berpidato membakar semangat rakyat.' },
  { id: 3, label: 'Tugu Pahlawan', fallbackIcon: Landmark, color: 'text-blue-600', bg: 'bg-blue-50', border: 'border-blue-500', desc: 'Tugu pahlawan dibangun untuk mengingat jasa mereka.' },
]

export default function Level3Page() {
  const router = useRouter()
  
  // Step 1: Menyusun, Step 2: Mendengarkan Cerita
  const [step, setStep] = useState(1)
  
  const [selectedOrder, setSelectedOrder] = useState<number[]>([])
  const [showFeedback, setShowFeedback] = useState<'correct' | 'wrong' | null>(null)
  
  const [playingStory, setPlayingStory] = useState(false)
  const [highlightIndex, setHighlightIndex] = useState(-1)
  const [storyCompleted, setStoryCompleted] = useState(false)

  const speak = (text: string, rate = 0.85) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel()
      const utterance = new SpeechSynthesisUtterance(text)
      utterance.lang = 'id-ID'
      utterance.rate = rate 
      window.speechSynthesis.speak(utterance)
    }
  }

  useEffect(() => {
    if (step === 1) speak("Mari menyusun cerita Hari Pahlawan. Sentuh gambar yang terjadi pertama kali, sampai ke yang terakhir.")
    else if (step === 2 && !playingStory && !storyCompleted) speak("Hore! Urutannya benar. Sentuh tombol putar untuk mendengar ceritanya.")
  }, [step, playingStory, storyCompleted])

  const handleSelectCard = (id: number) => {
    if (selectedOrder.includes(id) || selectedOrder.length >= 3) return
    
    speak(storyCards.find(c => c.id === id)?.label || '')
    const newOrder = [...selectedOrder, id]
    setSelectedOrder(newOrder)

    if (newOrder.length === 3) {
      const isCorrect = newOrder.join('') === '123'
      if (isCorrect) {
        setShowFeedback('correct')
        speak("Pintar sekali! Susunan ceritamu benar.")

        setTimeout(() => {
          setShowFeedback(null)
          setStep(2)
        }, 4000)
      } else {
        setShowFeedback('wrong')
        speak("Urutannya belum pas. Yuk, coba susun lagi.")
        setTimeout(() => {
          setShowFeedback(null)
          setSelectedOrder([]) 
        }, 2500)
      }
    }
  }

  const handleRemoveCard = (index: number) => {
    if (showFeedback !== null) return
    const newOrder = selectedOrder.filter((_, i) => i !== index)
    setSelectedOrder(newOrder)
  }

  const handleReset = () => {
    setSelectedOrder([])
    speak("Mari susun ulang.")
  }

  const handlePlayStory = () => {
    setPlayingStory(true)
    setHighlightIndex(0)
    speak("Pertama. " + storyCards[0].desc, 0.8)
    
    setTimeout(() => {
      setHighlightIndex(1)
      speak("Kedua. " + storyCards[1].desc, 0.8)
      
      setTimeout(() => {
        setHighlightIndex(2)
        speak("Ketiga. " + storyCards[2].desc, 0.8)
        
        setTimeout(() => {
          setHighlightIndex(-1)
          setPlayingStory(false)
          setStoryCompleted(true)
          speak("Wah, kamu sudah berhasil menyelesaikan Unit Dua! Hebat!")
        }, 5000)
      }, 5000)
    }, 5000)
  }

  return (
    // Transisi latar: Step 1 (Terang/Krem), Step 2 (Gelap/Teater)
    <main className={`min-h-screen font-sans pb-24 transition-colors duration-1000 ${step === 1 ? 'bg-[#f8f5f0] text-[#1e293b]' : 'bg-[#0f172a] text-white'}`}>
      
      {/* HEADER */}
      <header className="bg-[#b91c1c] text-white p-4 flex items-center gap-4 shadow-md sticky top-0 z-50">
        <button 
          onClick={() => router.push('/stage2')}
          className="flex items-center gap-2 px-4 py-2 bg-white/20 border-2 border-transparent hover:bg-white/30 hover:border-white rounded-2xl transition-all active:scale-95 shadow-sm"
          aria-label="Kembali ke Menu Utama"
        >
          <ArrowLeft size={28} />
          <span className="font-bold text-base md:text-lg hidden md:block">Kembali</span>
        </button>
        <div className="flex-1">
          <p className="text-xs md:text-sm font-bold text-red-200">Level 3: Konsep Urutan</p>
          <h1 className="text-lg md:text-xl font-black">Cerita 10 November</h1>
        </div>
      </header>

      <div className="max-w-4xl mx-auto p-4 md:p-8 mt-2">
        
        {/* ======================================================
            AKTIVITAS 1: MENYUSUN KARTU (DRAG/TAP & DROP)
        ====================================================== */}
        {step === 1 && (
          <section className="flex flex-col items-center animate-in fade-in duration-700 w-full">
            <div className="bg-white border-4 border-[#b91c1c] rounded-3xl p-4 md:p-8 w-full text-center shadow-xl relative overflow-hidden">
              
              <button 
                onClick={() => speak("Sentuh gambar di bawah untuk menyusun urutan cerita dari awal sampai akhir.")}
                className="mx-auto mb-4 bg-red-50 text-red-700 p-3 rounded-full hover:scale-105 transition shadow-sm border-2 border-red-100"
              >
                <Volume2 size={32} />
              </button>
              
              <h2 className="text-2xl md:text-3xl font-black text-[#b91c1c] mb-2">Susun Cerita</h2>
              <p className="text-base md:text-lg font-bold text-gray-600 mb-8 bg-gray-50 py-2 rounded-xl border-2 border-gray-100">
                Pilih gambar sesuai urutan kejadian
              </p>

              {/* AREA SLOT JAWABAN (KOTAK KOSONG) */}
              <div className="flex justify-center gap-3 md:gap-6 mb-10 bg-[#f8fafc] p-4 md:p-8 rounded-3xl border-4 border-dashed border-gray-300 shadow-inner">
                {[0, 1, 2].map((index) => {
                  const cardId = selectedOrder[index]
                  const card = storyCards.find(c => c.id === cardId)
                  
                  return (
                    <div 
                      key={`slot-${index}`} 
                      onClick={() => card && handleRemoveCard(index)} // Fitur Undo
                      className={`relative w-24 h-32 md:w-40 md:h-52 rounded-2xl border-4 flex flex-col items-center justify-center transition-all duration-300 cursor-pointer
                        ${card ? `${card.bg} ${card.border} shadow-lg scale-100 hover:scale-105` : 'bg-white border-dashed border-gray-300 scale-95'}
                      `}
                    >
                      {card ? (
                        <div className="animate-in zoom-in duration-300 flex flex-col items-center w-full h-full p-2">
                          <div className="relative w-full h-full flex items-center justify-center bg-white rounded-xl mb-2 shadow-sm border-2 border-white">
                             <card.fallbackIcon size={40} className={card.color} />
                          </div>
                          <span className="font-black text-xs md:text-base text-gray-800 bg-white/80 px-2 py-1 rounded-full w-full shadow-sm truncate">
                            {card.label}
                          </span>
                        </div>
                      ) : (
                        <span className="text-4xl md:text-6xl text-gray-200 font-black">{index + 1}</span>
                      )}
                    </div>
                  )
                })}
              </div>

              {/* AREA PILIHAN KARTU (Diacak manual 2,3,1) */}
              <div className="grid grid-cols-3 gap-3 md:gap-6 max-w-2xl mx-auto">
                {[storyCards[1], storyCards[2], storyCards[0]].map((card) => {
                  const isSelected = selectedOrder.includes(card.id)
                  return (
                    <button
                      key={`choice-${card.id}`}
                      onClick={() => handleSelectCard(card.id)}
                      disabled={isSelected || selectedOrder.length >= 3 || showFeedback !== null}
                      className={`flex flex-col items-center justify-center p-3 md:p-6 rounded-2xl border-4 transition-all duration-300 
                        ${isSelected ? 'bg-gray-50 border-gray-200 opacity-0 scale-50 pointer-events-none' : 'bg-white border-gray-300 shadow-[0_6px_0_#cbd5e1] hover:-translate-y-1 active:translate-y-[6px] active:shadow-none focus:ring-4 focus:ring-red-300'}
                      `}
                    >
                      <div className="relative w-16 h-16 md:w-24 md:h-24 mb-2 md:mb-4 bg-gray-50 rounded-full flex items-center justify-center border-4 border-gray-100">
                         <card.fallbackIcon size={36} className={`md:w-[48px] md:h-[48px] ${card.color}`} />
                      </div>
                      <span className="font-black text-xs md:text-base leading-tight text-gray-700">{card.label}</span>
                    </button>
                  )
                })}
              </div>

              {/* FEEDBACK (BENAR/SALAH) */}
              <div className="mt-8 h-12 flex items-center justify-center" aria-live="polite">
                {selectedOrder.length > 0 && selectedOrder.length < 3 && (
                  <button onClick={handleReset} className="flex items-center gap-2 bg-gray-100 text-gray-600 font-bold py-2 px-6 rounded-full hover:bg-gray-200 active:scale-95 transition">
                    <RotateCcw size={20} /> Ulangi
                  </button>
                )}
                {showFeedback === 'wrong' && (
                  <div className="flex items-center gap-2 text-red-600 animate-in shake font-black text-lg bg-red-50 px-6 py-2 rounded-full border-4 border-red-200">
                    <RotateCcw size={24} /> Ups, urutannya belum pas!
                  </div>
                )}
              </div>

              {/* OVERLAY ANIMASI BENDERA BERKIBAR (REWARD BENAR) */}
              {showFeedback === 'correct' && (
                <div className="absolute inset-0 z-50 bg-white flex flex-col items-center justify-center animate-in fade-in duration-500 rounded-3xl">
                   <div className="relative animate-wave mb-6 drop-shadow-2xl">
                      <Flag size={140} className="text-red-600 fill-red-600" />
                   </div>
                   <h2 className="text-4xl md:text-5xl font-black text-green-600 mb-2 drop-shadow-sm">Luar Biasa!</h2>
                   <p className="text-xl font-bold text-gray-600 bg-green-50 px-6 py-2 rounded-full border-2 border-green-200">
                     Susunan ceritamu benar!
                   </p>
                   
                   {/* Partikel bintang dekoratif */}
                   <Star size={40} className="absolute top-10 left-10 text-yellow-400 fill-yellow-400 animate-[bounce_1s_infinite]" />
                   <Star size={30} className="absolute bottom-20 right-10 text-yellow-400 fill-yellow-400 animate-[bounce_1.5s_infinite]" />
                </div>
              )}
            </div>
          </section>
        )}

        {/* ======================================================
            AKTIVITAS 2: MENDENGARKAN CERITA LENGKAP
        ====================================================== */}
        {step === 2 && (
          <section className="flex flex-col items-center animate-in slide-in-from-bottom duration-1000 w-full">
            <div className="bg-slate-800 border-4 border-slate-600 rounded-3xl p-4 md:p-8 w-full text-center shadow-2xl mb-8 min-h-[500px]">
              
              <h2 className="text-2xl md:text-3xl font-black text-blue-400 mb-2">Kisah 10 November</h2>
              <p className="text-base md:text-lg font-bold text-gray-400 mb-8 border-b-2 border-slate-700 pb-4">
                Dengarkan ceritanya baik-baik
              </p>

              {/* TAMPILAN 3 KARTU BERURUTAN (VERTIKAL) */}
              <div className="flex flex-col gap-4 md:gap-6 mb-10 max-w-2xl mx-auto">
                {storyCards.map((card, index) => (
                  <div 
                    key={`story-${card.id}`} 
                    className={`flex items-center gap-4 p-4 rounded-3xl border-4 transition-all duration-700
                      ${highlightIndex === index ? `${card.bg} ${card.border} scale-105 shadow-[0_0_30px_rgba(255,255,255,0.2)] z-10` : 
                        highlightIndex !== -1 ? 'bg-slate-900 border-slate-800 opacity-30 scale-95' : 
                        'bg-slate-700 border-slate-600 scale-100'}
                    `}
                  >
                    {/* Ikon Kartu */}
                    <div className={`relative flex-shrink-0 w-20 h-20 md:w-24 md:h-24 rounded-2xl bg-white shadow-inner flex items-center justify-center border-4 border-white
                      ${highlightIndex === index ? 'animate-pulse' : ''}
                    `}>
                      <card.fallbackIcon size={40} className={`md:w-[48px] md:h-[48px] ${card.color}`} />
                    </div>
                    
                    {/* Teks Cerita */}
                    <div className="text-left flex-1">
                      <h3 className={`font-black text-lg md:text-2xl ${highlightIndex === index ? card.color : 'text-gray-200'}`}>
                        {index + 1}. {card.label}
                      </h3>
                      <p className={`font-bold mt-1 text-sm md:text-lg ${highlightIndex === index ? 'text-gray-800' : 'text-gray-400'}`}>
                        {card.desc}
                      </p>
                    </div>
                  </div>
                ))}
              </div>

              {/* KONTROL AUDIO & TOMBOL SELESAI */}
              <div className="mt-8 flex flex-col items-center justify-center">
                {!playingStory && !storyCompleted && (
                  <button onClick={handlePlayStory} className="flex items-center gap-3 bg-[#10b981] text-white text-2xl font-black py-4 px-12 rounded-full shadow-[0_8px_0_#047857] hover:bg-[#059669] active:translate-y-[8px] active:shadow-none transition-all animate-bounce">
                    <PlayCircle size={36} /> Putar Cerita
                  </button>
                )}
                
                {playingStory && (
                  <div className="flex items-center gap-3 text-blue-400 bg-slate-900 px-8 py-3 rounded-full border-2 border-slate-700 font-black text-xl animate-pulse">
                    <Volume2 size={28} /> Sedang bercerita...
                  </div>
                )}

                {storyCompleted && (
                  <div className="flex flex-col items-center animate-in zoom-in duration-500">
                    <CheckCircle2 size={80} className="text-[#10b981] mb-4 drop-shadow-lg" />
                    <button 
                      onClick={() => {
                        localStorage.setItem('nusar_stage2_progress', '4') // Buka Level Berikutnya / Sertifikat
                        router.push('/toc') // Kembali ke Table of Contents / Main Menu
                      }}
                      className="flex items-center gap-3 bg-[#3b82f6] text-white text-2xl font-black py-5 px-12 rounded-full shadow-[0_8px_0_#1d4ed8] hover:bg-[#2563eb] active:translate-y-[8px] active:shadow-none transition-all animate-bounce"
                    >
                      Selesai Unit 2!
                    </button>
                  </div>
                )}
              </div>
            </div>
          </section>
        )}
      </div>

      {/* CUSTOM CSS KEYFRAMES */}
      <style dangerouslySetInnerHTML={{__html: `
        /* Efek salah (shake) */
        @keyframes shake {
          0%, 100% { transform: translateX(0); }
          25% { transform: translateX(-8px); }
          50% { transform: translateX(8px); }
          75% { transform: translateX(-8px); }
        }
        .animate-shake {
          animation: shake 0.4s ease-in-out;
        }

        /* Efek bendera berkibar */
        @keyframes wave {
          0%, 100% { transform: rotate(0deg) scale(1); }
          25% { transform: rotate(-15deg) scale(1.1); }
          50% { transform: rotate(10deg) scale(1.2); }
          75% { transform: rotate(-10deg) scale(1.1); }
        }
        .animate-wave {
          animation: wave 2s ease-in-out infinite;
          transform-origin: bottom left;
        }
      `}} />
    </main>
  )
}