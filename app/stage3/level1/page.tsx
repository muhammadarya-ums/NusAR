'use client';
import { useState, useEffect } from 'react';
import { useRouter } from 'next/navigation';

export default function Level1Gempa() {
  const router = useRouter();
  const [step, setStep] = useState(1);
  const [isShaking, setIsShaking] = useState(false);
  const [sequence, setSequence] = useState<string[]>([]);
  
  // State untuk Interaksi SAGA
  const [sagaMessage, setSagaMessage] = useState('Perhatikan rumahnya. Apakah ada yang bergerak?');
  const [feedbackType, setFeedbackType] = useState<'normal' | 'success' | 'error'>('normal');

  // Fungsi helper untuk SAGA Feedback inline (tanpa alert)
  const showFeedback = (isSuccess: boolean, message: string, nextAction?: () => void) => {
    setFeedbackType(isSuccess ? 'success' : 'error');
    setSagaMessage(message);
    
    if (isSuccess && nextAction) {
      setTimeout(() => {
        nextAction();
        setFeedbackType('normal');
      }, 3000); // Jeda 3 detik untuk menikmati animasi bintang/sukses
    } else if (!isSuccess) {
      setTimeout(() => setFeedbackType('normal'), 2000);
    }
  };

  // Aktivitas 1: Simulasi Gempa
  const handleSimulate = () => {
    setIsShaking(true);
    setTimeout(() => setIsShaking(false), 3000);
  };

  const handleAnswerStep1 = (isCorrect: boolean) => {
    if (isCorrect) {
      showFeedback(true, 'Hebat! 🌟 Gempa bumi membuat tanah dan bangunan bergetar.', () => {
        setStep(2);
        setSagaMessage('Ketika terjadi gempa, kita harus melindungi kepala dan tubuh. Susun gambarnya sesuai urutan yang benar ya!');
      });
    } else {
      showFeedback(false, 'Ini kondisi normal. Coba pilih gambar rumah yang sedang bergetar!');
    }
  };

  // Aktivitas 2: Urutan Drop, Cover, Hold On
  const handleSequence = (action: string) => {
    if (!sequence.includes(action)) {
      const newSeq = [...sequence, action];
      setSequence(newSeq);
      
      if (newSeq.length === 3) {
        if (newSeq[0] === 'Drop' && newSeq[1] === 'Cover' && newSeq[2] === 'HoldOn') {
          showFeedback(true, 'Hebat! Bintang untukmu! 🌟 Gerakan perlindunganmu sudah benar.', () => {
            setStep(3);
            setSagaMessage('Jika gempa kuat atau berlangsung lama di daerah pantai, segera menuju tempat tinggi.');
          });
        } else {
          showFeedback(false, 'Urutannya belum tepat. Ingat: Merunduk, Berlindung, Bertahan!');
          setTimeout(() => setSequence([]), 2000);
        }
      }
    }
  };

  // Aktivitas 3: Evakuasi
  const handleEvacuation = (isSafe: boolean) => {
    if (isSafe) {
      showFeedback(true, 'Hebat! Kamu berhasil menuju tempat aman. 🌟', () => {
        router.push('/stage3');
      });
    } else {
      showFeedback(false, 'Jalur ini berbahaya! Jangan menunggu air tsunami terlihat. Segera jauhi pantai!');
    }
  };

  return (
    <div className="min-h-screen bg-blue-50 p-8 flex flex-col items-center font-sans">
      <h1 className="text-4xl font-extrabold text-blue-900 mb-6">Level 1: Evakuasi Virtual</h1>

      <div className="w-full max-w-4xl bg-white p-8 rounded-3xl shadow-2xl flex flex-col relative overflow-hidden">
        
        {/* SAGA DIALOG BOX - Interaktif tanpa Alert */}
        <div className={`p-6 rounded-2xl mb-8 flex items-center gap-6 border-4 transition-colors duration-300 ${
          feedbackType === 'success' ? 'bg-green-100 border-green-500' : 
          feedbackType === 'error' ? 'bg-red-100 border-red-500' : 'bg-blue-100 border-blue-400'
        }`}>
          <div className={`text-7xl bg-white p-2 rounded-full shadow-md ${feedbackType === 'success' ? 'animate-bounce' : feedbackType === 'error' ? 'animate-pulse' : ''}`}>
            👦🏻
          </div>
          <div>
            <h3 className="font-bold text-xl mb-1 text-blue-900">SAGA berkata:</h3>
            <p className="text-2xl font-semibold text-gray-800">{sagaMessage}</p>
          </div>
        </div>

        {/* AKTIVITAS 1: Mengenali Tanda-Tanda Gempa Bumi */}
        {step === 1 && (
          <div className="text-center bg-gray-50 p-6 rounded-2xl border-2 border-gray-200">
            <div className="bg-white p-8 rounded-2xl mb-6 shadow-inner border-2 border-gray-100">
              <div className={`text-8xl my-8 transition-transform ${isShaking ? 'animate-bounce' : ''}`}>
                🏠
              </div>
              <button onClick={handleSimulate} className="mb-4 px-8 py-4 bg-yellow-400 font-bold rounded-full text-xl shadow-md hover:scale-105 active:scale-95 transition-transform">
                Simulasi Gempa
              </button>
            </div>

            <p className="mb-6 text-xl font-bold text-gray-700">Sentuh gambar yang menunjukkan kondisi gempa!</p>
            <div className="flex justify-center gap-6">
              <button onClick={() => handleAnswerStep1(false)} className="p-6 border-4 border-gray-300 bg-white rounded-2xl hover:bg-gray-100 w-1/2 transition-transform hover:scale-105">
                <span className="text-6xl block mb-4">🏡</span> 
                <span className="text-xl font-bold">Rumah Normal</span>
              </button>
              <button onClick={() => handleAnswerStep1(true)} className="p-6 border-4 border-blue-400 bg-blue-50 rounded-2xl hover:bg-blue-100 w-1/2 transition-transform hover:scale-105">
                <span className="text-6xl block mb-4">🏚️</span> 
                <span className="text-xl font-bold">Rumah Bergetar</span>
              </button>
            </div>
          </div>
        )}

        {/* AKTIVITAS 2: Praktik Sikap Aman */}
        {step === 2 && (
          <div className="text-center bg-gray-50 p-6 rounded-2xl border-2 border-gray-200">
            <div className="flex justify-center gap-6 mb-8">
              {['Cover', 'HoldOn', 'Drop'].map((act) => (
                <button 
                  key={act} 
                  onClick={() => handleSequence(act)}
                  disabled={sequence.includes(act)}
                  className={`w-48 h-48 text-2xl font-bold rounded-3xl border-4 flex flex-col items-center justify-center transition-all ${
                    sequence.includes(act) 
                      ? 'border-green-500 bg-green-100 scale-95 opacity-50' 
                      : 'border-blue-300 bg-white hover:border-blue-500 hover:scale-105 shadow-lg'
                  }`}
                >
                  <span className="text-7xl mb-4">{act === 'Drop' ? '🙇' : act === 'Cover' ? '🪑' : '✊'}</span>
                  {act === 'Drop' ? 'Merunduk' : act === 'Cover' ? 'Berlindung' : 'Bertahan'}
                </button>
              ))}
            </div>

            {/* Kotak Hasil Susunan */}
            <div className="bg-white p-6 rounded-2xl min-h-[120px] flex items-center justify-center gap-4 border-4 border-dashed border-gray-300">
              {sequence.length === 0 ? (
                <p className="text-gray-400 text-xl font-semibold">Sentuh gambar di atas untuk menyusun tindakan...</p>
              ) : (
                sequence.map((act, index) => (
                  <div key={index} className="flex items-center gap-4">
                    <span className="text-2xl font-bold text-white bg-blue-600 px-6 py-3 rounded-xl shadow-md animate-pulse">
                      {act === 'Drop' ? '1. Merunduk' : act === 'Cover' ? '2. Berlindung' : '3. Bertahan'}
                    </span>
                    {index < sequence.length - 1 && <span className="text-3xl">➡️</span>}
                  </div>
                ))
              )}
            </div>
          </div>
        )}

        {/* AKTIVITAS 3: Evakuasi Virtual */}
        {step === 3 && (
          <div className="text-center bg-gray-50 p-6 rounded-2xl border-2 border-gray-200">
            {/* Visualisasi Peta Interaktif */}
            <div className="bg-white p-6 rounded-3xl mb-8 border-4 border-blue-200 shadow-inner">
              <h3 className="text-2xl font-bold text-blue-900 mb-6">Peta Evakuasi Pesisir</h3>
              
              <div className="flex flex-col gap-6">
                {/* Opsi Jalur Bahaya (Pantai) */}
                <button 
                  onClick={() => handleEvacuation(false)}
                  className="w-full flex items-center justify-between p-6 bg-red-50 border-4 border-red-400 rounded-2xl hover:bg-red-100 hover:scale-[1.02] transition-transform"
                >
                  <div className="text-left">
                    <span className="text-3xl font-extrabold text-red-700 block mb-2">Jalur Pantai 🏖️</span>
                    <span className="text-lg text-red-600 font-semibold">Tetap berada di area pesisir laut</span>
                  </div>
                  <span className="text-5xl">🛑</span>
                </button>

                {/* Opsi Jalur Aman (Tempat Tinggi) */}
                <button 
                  onClick={() => handleEvacuation(true)}
                  className="w-full flex items-center justify-between p-6 bg-green-50 border-4 border-green-500 rounded-2xl hover:bg-green-100 hover:scale-[1.02] transition-transform"
                >
                  <div className="text-left">
                    <span className="text-3xl font-extrabold text-green-700 block mb-2">Jalur Bukit / Titik Kumpul ⛰️</span>
                    <span className="text-lg text-green-600 font-semibold">Evakuasi ke tempat yang lebih tinggi</span>
                  </div>
                  <span className="text-5xl">✅</span>
                </button>
              </div>
            </div>
          </div>
        )}
        
      </div>
    </div>
  );
}