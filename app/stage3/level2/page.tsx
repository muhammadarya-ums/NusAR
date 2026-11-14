'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { Volume2, ArrowLeft, ArrowRight, Waves, Zap, AlertTriangle, ArrowUp, Navigation, Trash2, HelpCircle } from 'lucide-react'

export default function Level2BanjirRob() {
  const router = useRouter()
  // step 1: Animasi & Kuis Gambar, step 2: Identifikasi 4 Bahaya, step 3: Pilih Jalur
  const [step, setStep] = useState(1)
  
  // State Aktivitas 1
  const [waterRising, setWaterRising] = useState(false)
  const [waterFinished, setWaterFinished] = useState(false)
  
  // State Aktivitas 2
  const [foundHazards, setFoundHazards] = useState<string[]>([])

  // State Aktivitas 3
  const [pathChosen, setPathChosen] = useState<string | null>(null)

  // State Interaksi SAGA
  const [sagaMessage, setSagaMessage] = useState('Perhatikan jalanannya. Apakah masih bisa dilewati?')
  const [feedbackType, setFeedbackType] = useState<'normal' | 'success' | 'error'>('normal')

  const speak = (text: string, rate = 0.85) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel()
      const utterance = new SpeechSynthesisUtterance(text)
      utterance.lang = 'id-ID'
      utterance.rate = rate 
      window.speechSynthesis.speak(utterance)
    }
  }

  // Fungsi helper untuk SAGA Feedback inline
  const showFeedback = (isSuccess: boolean, message: string, nextAction?: () => void) => {
    setFeedbackType(isSuccess ? 'success' : 'error')
    setSagaMessage(message)
    speak(message)
    
    if (isSuccess && nextAction) {
      setTimeout(() => {
        nextAction()
        setFeedbackType('normal')
      }, 3500)
    } else if (!isSuccess) {
      setTimeout(() => setFeedbackType('normal'), 3000)
    }
  }

  // --- LOGIKA AKTIVITAS 1 (Air Naik & Kuis) ---
  const handleRiseWater = () => {
    setWaterRising(true)
    speak("Air laut mulai naik dan menggenangi jalan.")
    
    setTimeout(() => {
      setWaterFinished(true)
      setSagaMessage("Air naik dan menggenangi jalan. Ini adalah banjir rob. Coba pilih gambar jalan yang mengalami banjir rob!")
      speak("Air naik dan menggenangi jalan. Ini adalah banjir rob. Coba pilih gambar jalan yang mengalami banjir rob!")
    }, 3500)
  }

  const handleAnswerStep1 = (isCorrect: boolean) => {
    if (isCorrect) {
      showFeedback(true, 'Hebat! 🌟 Kamu sudah bisa mengenali banjir rob.', () => {
        setStep(2)
        setSagaMessage('Jangan mendekati genangan yang berbahaya! Sentuh 4 benda atau tempat yang berbahaya.')
      })
    } else {
      showFeedback(false, 'Itu jalanan yang normal. Coba pilih gambar yang ada genangan airnya!')
    }
  }

  // --- LOGIKA AKTIVITAS 2 (Identifikasi 4 Bahaya) ---
  const hazardsList = [
    { id: 'kabel', label: 'Kabel Listrik', msg: 'Jangan disentuh atau didekati!', icon: <Zap size={40} className="text-yellow-500" /> },
    { id: 'selokan', label: 'Selokan Terbuka', msg: 'Jangan berjalan di dekatnya!', icon: <div className="w-10 h-10 rounded-full bg-black"></div> },
    { id: 'lubang', label: 'Lubang Jalan', msg: 'Jangan menerobos genangan yang tidak diketahui kedalamannya!', icon: <HelpCircle size={40} className="text-gray-800" /> },
    { id: 'sampah', label: 'Tumpukan Sampah', msg: 'Jangan bermain atau menyentuh air banjir!', icon: <Trash2 size={40} className="text-gray-700" /> },
  ]

  const handleHazard = (hazard: typeof hazardsList[0]) => {
    if (!foundHazards.includes(hazard.id)) {
      const newHazards = [...foundHazards, hazard.id]
      setFoundHazards(newHazards)
      
      showFeedback(false, `Peringatan: ${hazard.msg}`)

      if (newHazards.length === 4) {
        setTimeout(() => {
          showFeedback(true, "Hebat! Kamu sudah tahu apa saja yang harus dijauhi.", () => {
            setStep(3)
            setSagaMessage("Ayo bantu SAGA mencari jalan yang aman!")
          })
        }, 3000)
      }
    }
  }

  // --- LOGIKA AKTIVITAS 3 (Pilih Jalur Merah vs Hijau) ---
  const handleChoosePath = (choice: string) => {
    setPathChosen(choice)
    if (choice === 'hijau') {
      showFeedback(true, "Hebat! 🌟 Kamu berhasil menuju tempat aman.", () => {
        router.push('/stage3')
      })
    } else {
      showFeedback(false, "Hati-hati! Jalan ini tergenang air dan berbahaya. Coba cari jalan lain.")
      setTimeout(() => setPathChosen(null), 3500)
    }
  }

  return (
    <main className="min-h-screen bg-cyan-50 font-sans pb-24 flex flex-col items-center">
      
      {/* HEADER Navigasi */}
      <header className="w-full bg-[#3b91ca] text-white p-4 flex items-center gap-4 shadow-md sticky top-0 z-50">
        <button onClick={() => router.push('/stage3')} className="p-2 bg-white/20 rounded-full hover:bg-white/30 transition">
          <ArrowLeft size={28} />
        </button>
        <div>
          <h1 className="text-xl font-black">Level 2: Banjir Rob</h1>
        </div>
      </header>

      <div className="w-full max-w-4xl p-6 mt-6">
        
        {/* SAGA DIALOG BOX */}
        <div className={`p-6 rounded-3xl mb-8 flex items-center gap-6 border-4 shadow-lg transition-colors duration-300 ${
          feedbackType === 'success' ? 'bg-green-100 border-green-500' : 
          feedbackType === 'error' ? 'bg-red-100 border-red-500' : 'bg-white border-blue-400'
        }`}>
          <div className={`text-7xl bg-gray-50 p-2 rounded-full shadow-md ${feedbackType === 'success' ? 'animate-bounce' : feedbackType === 'error' ? 'animate-pulse' : ''}`}>
            👦🏻
          </div>
          <div>
            <h3 className="font-bold text-xl mb-1 text-blue-900 flex items-center gap-2">
              SAGA berkata: 
              <button onClick={() => speak(sagaMessage)} className="p-2 bg-blue-100 text-blue-700 rounded-full hover:bg-blue-200">
                <Volume2 size={20} />
              </button>
            </h3>
            <p className="text-2xl font-semibold text-gray-800">{sagaMessage}</p>
          </div>
        </div>
        
        {/* AKTIVITAS 1: TANDA BANJIR ROB & KUIS */}
        {step === 1 && (
          <section className="bg-white border-2 border-gray-200 rounded-3xl p-8 text-center shadow-xl mb-8">
            <h2 className="text-3xl font-black text-cyan-800 mb-6">1. Mengenali Banjir Rob</h2>

            {/* Animasi Jalan Tergenang */}
            <div className="relative w-full max-w-md mx-auto h-64 bg-gray-200 border-4 border-gray-400 rounded-2xl overflow-hidden shadow-inner mb-8">
              <div className="absolute top-0 left-0 w-full h-1/2 bg-blue-50"></div>
              <div className="absolute bottom-0 left-0 w-full h-1/2 bg-gray-500 flex items-center justify-center">
                <div className="w-full border-t-4 border-dashed border-white opacity-50"></div>
              </div>
              <div 
                className="absolute bottom-0 left-0 w-full bg-blue-500/80 transition-all duration-[3000ms] ease-in-out border-t-4 border-blue-400 flex items-start justify-center pt-2"
                style={{ height: waterRising ? '60%' : '0%' }}
              >
                {waterRising && <Waves size={40} className="text-white opacity-60 animate-pulse" />}
              </div>
            </div>

            {!waterFinished ? (
              <button 
                onClick={handleRiseWater}
                disabled={waterRising}
                className={`text-xl font-black py-4 px-10 rounded-full shadow-lg transition-transform ${waterRising ? 'bg-gray-400 text-white scale-95' : 'bg-cyan-600 text-white hover:scale-105 active:scale-95'}`}
              >
                {waterRising ? 'Air sedang naik...' : 'Simulasi Air Naik'}
              </button>
            ) : (
              <div className="mt-8">
                <div className="flex justify-center gap-6">
                  <button onClick={() => handleAnswerStep1(false)} className="p-6 border-4 border-gray-300 bg-gray-50 rounded-2xl hover:bg-gray-100 w-1/2 transition-transform hover:scale-105">
                    <div className="h-24 bg-gray-400 rounded-lg mb-4 flex items-center justify-center">
                      <div className="w-full border-t-4 border-dashed border-white opacity-50"></div>
                    </div>
                    <span className="text-xl font-bold">Jalan Kering</span>
                  </button>
                  <button onClick={() => handleAnswerStep1(true)} className="p-6 border-4 border-blue-400 bg-blue-50 rounded-2xl hover:bg-blue-100 w-1/2 transition-transform hover:scale-105">
                     <div className="h-24 bg-blue-500 rounded-lg mb-4 flex flex-col items-center justify-center relative overflow-hidden">
                       <Waves size={40} className="text-white opacity-80 animate-pulse" />
                     </div>
                    <span className="text-xl font-bold">Jalan Tergenang</span>
                  </button>
                </div>
              </div>
            )}
          </section>
        )}

        {/* AKTIVITAS 2: IDENTIFIKASI BAHAYA */}
        {step === 2 && (
          <section className="bg-white border-2 border-gray-200 rounded-3xl p-8 text-center shadow-xl mb-8">
            <h2 className="text-3xl font-black text-cyan-800 mb-6">2. Objek Berbahaya Saat Banjir</h2>

            <div className="grid grid-cols-2 gap-6 mb-8">
              {hazardsList.map((hazard) => (
                <button 
                  key={hazard.id}
                  onClick={() => handleHazard(hazard)}
                  disabled={foundHazards.includes(hazard.id)}
                  className={`relative p-6 rounded-2xl border-4 transition-all duration-300 flex flex-col items-center justify-center gap-4 ${
                    foundHazards.includes(hazard.id) 
                      ? 'bg-red-50 border-red-500 opacity-80 scale-95' 
                      : 'bg-gray-50 border-gray-300 hover:border-red-300 hover:scale-105 hover:bg-red-50/30'
                  }`}
                >
                  <div className={`p-4 rounded-full border-4 ${foundHazards.includes(hazard.id) ? 'bg-red-100 border-red-400' : 'bg-white border-gray-300'}`}>
                    {foundHazards.includes(hazard.id) ? <AlertTriangle size={40} className="text-red-600 animate-pulse" /> : hazard.icon}
                  </div>
                  <span className={`font-black text-lg ${foundHazards.includes(hazard.id) ? 'text-red-700' : 'text-gray-700'}`}>
                    {hazard.label}
                  </span>
                </button>
              ))}
            </div>

            <div className="flex items-center justify-center gap-2 text-xl font-bold text-gray-500 bg-gray-100 p-4 rounded-xl">
              Bahaya ditemukan: <span className="text-red-600 text-3xl">{foundHazards.length}</span> / 4
            </div>
          </section>
        )}

        {/* AKTIVITAS 3: MEMILIH JALUR AMAN */}
        {step === 3 && (
          <section className="bg-white border-2 border-gray-200 rounded-3xl p-8 text-center shadow-xl mb-8">
            <h2 className="text-3xl font-black text-cyan-800 mb-6">3. Pilih Jalur Aman</h2>
            
            <div className="flex flex-col md:flex-row justify-center gap-8 mb-8">
              
              {/* JALUR MERAH (Tergenang) */}
              <button 
                onClick={() => handleChoosePath('merah')}
                className="w-full flex flex-col items-center p-8 bg-red-50 border-4 border-red-500 rounded-3xl hover:bg-red-100 hover:scale-105 transition-transform"
              >
                <div className="text-6xl mb-4">🛑</div>
                <h3 className="text-2xl font-black text-red-700 mb-2">Jalur Merah</h3>
                <p className="text-lg font-bold text-red-600">Jalan tergenang air banjir</p>
                <Waves size={40} className="text-red-500 mt-4" />
              </button>

              {/* JALUR HIJAU (Aman) */}
              <button 
                onClick={() => handleChoosePath('hijau')}
                className="w-full flex flex-col items-center p-8 bg-green-50 border-4 border-green-500 rounded-3xl hover:bg-green-100 hover:scale-105 transition-transform"
              >
                <div className="text-6xl mb-4">✅</div>
                <h3 className="text-2xl font-black text-green-700 mb-2">Jalur Hijau</h3>
                <p className="text-lg font-bold text-green-600">Jalan lebih kering dan aman</p>
                <ArrowUp size={40} className="text-green-500 mt-4" />
              </button>

            </div>
          </section>
        )}

      </div>
    </main>
  )
}