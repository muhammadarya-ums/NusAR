'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import Image from 'next/image'
import { BookOpen, Check, ChevronRight, Circle, Menu, Star, X } from 'lucide-react'
import { useUser } from '../context/UserContext'
import { App } from '@capacitor/app'
import { Capacitor, PluginListenerHandle } from '@capacitor/core'

const introRows = [
  ['1', 'Kata Pengantar', 'Pengenalan E-Modul NusAR', '/pendahuluan'],
  ['2', 'Pendahuluan & Identitas', 'Sasaran dan pendekatan modul', '/pendahuluan'],
  ['3', 'Petunjuk Penggunaan', 'Panduan untuk guru & orang tua', '/pendahuluan'],
  ['4', 'Peta Konsep', 'Alur 3 unit pembelajaran', '/pendahuluan'],
  ['5', 'Capaian Pembelajaran', 'Target kompetensi tiap level', '/pendahuluan'],
  ['6', 'Tujuan Pembelajaran', 'Manfaat literasi & mitigasi', '/pendahuluan'],
]

const stageRows = [
  ['7–10', 'Unit 1: Numerasi Dasar', 'Bilangan & Berhitung di Kenjeran', '/stage1'],
  ['11–13', 'Unit 2: Ruang & Waktu', 'Menyusuri Peneleh, Menuju Tugu Pahlawan', '/stage2'],
  ['14–16', 'Unit 3: Mitigasi Bencana', 'Siaga Bencana Pesisir Kenjeran', '/stage3'],
  ['17–19', 'Rangkuman & Lampiran', 'Lembar observasi dan glosarium', '/rangkuman'],
]

const progress = Array.from({ length: 20 }, (_, i) => i + 1)

function Brand() {
  return <div className="brand"><span className="brand-nus">Nus</span><span className="brand-ar">AR</span></div>
}

function Section({
  title,
  tone,
  icon: Icon,
  rows,
  onRowClick
}: {
  title: string;
  tone: string;
  icon: typeof BookOpen;
  rows: string[][];
  onRowClick: (pageStr: string, label: string) => void
}) {
  const router = useRouter()

  return (
    <section className={`toc-section ${tone}`}>
      <div className="section-label">
        <Icon />
        <strong>{title}</strong>
        <small>{tone === 'blue-section' ? 'Pendahuluan' : tone === 'green-section' ? 'Unit Belajar' : 'Penutup'}</small>
      </div>
      <div className="section-rows">
        {rows.map(([page, name, sub, path]) => (
          <button
            className="toc-row"
            key={page + name}
            onClick={() => {
              onRowClick(page, name)

              if (path && path !== '#') {
                router.push(path)
              }
            }}
          >
            <span className="page-number">{page}</span>
            <span className="row-copy"><b>{name}</b><small>{sub}</small></span>
            <span className="mini-art" aria-hidden="true">
              {tone === 'blue-section' ? <BookOpen /> : tone === 'green-section' ? '123' : <Star />}
            </span>
            <ChevronRight />
          </button>
        ))}
      </div>
    </section>
  )
}

export default function Page() {
  const router = useRouter()
  const [menuOpen, setMenuOpen] = useState(false)
  const [completedPages, setCompletedPages] = useState<number[]>([])

  const { user, addProgress } = useUser()

  useEffect(() => {
    const savedProgress = localStorage.getItem('nusar_toc_progress')
    if (savedProgress) {
      setCompletedPages(JSON.parse(savedProgress))
    }

    // Capacitor Hardware Back Button Handler
    if (Capacitor.isNativePlatform()) {
      const backButtonListener = App.addListener('backButton', () => {
        // Karena ini di halaman Daftar Isi (TOC), kembali ke Home (/)
        router.push('/')
      })

      // Cleanup listener saat komponen di-unmount
      return () => {
        backButtonListener.then((listener: PluginListenerHandle) => listener.remove())
      }
    }
  }, [router])

  const handleMarkAsRead = (pageStr: string, moduleName: string) => {
    const newPages: number[] = []

    if (pageStr.includes('-') || pageStr.includes('–')) {
      const [start, end] = pageStr.split(/[-–]/).map(Number)
      for (let i = start; i <= end; i++) {
        newPages.push(i)
      }
    } else {
      newPages.push(Number(pageStr))
    }

    setCompletedPages((prev) => {
      const updatedArray = Array.from(new Set([...prev, ...newPages]))
      localStorage.setItem('nusar_toc_progress', JSON.stringify(updatedArray))
      return updatedArray
    })

    if (user && addProgress) {
      addProgress(moduleName)
    }
  }
  
  return (
    <main className="toc-shell">
      <header className="toc-header">
        <button className="menu-button" onClick={() => setMenuOpen(!menuOpen)} aria-label="Buka menu">
          {menuOpen ? <X /> : <Menu />}
        </button>
        <Brand />
        <div className="title-pill">
          <BookOpen />
          <h1>E-Modul NusAR <span>Daftar Isi</span></h1>
          <BookOpen />
        </div>
        <div className="header-progress">
          <b>{completedPages.length}</b><small>dari 20 halaman</small>
        </div>
      </header>
      
      <div className="toc-layout">
        
        {/* MASCOT CARD DENGAN GAMBAR RESPONSIVE */}
        <aside className={`mascot-side ${menuOpen ? 'open' : ''} !p-0 !bg-transparent !border-none !shadow-none`}>
           <div className="relative w-full rounded-[2rem] overflow-hidden shadow-md mx-auto max-w-[320px] md:max-w-full group">
             {/* Gambar Portrait untuk HP (Mobile) */}
             <Image 
               src="/images/main-toc-l.png" 
               alt="Belajar bareng Cak dan Ning!" 
               width={400}
               height={600}
               className="w-full h-auto object-cover block md:hidden transition-transform duration-500 group-hover:scale-105"
               priority
             />
             {/* Gambar Landscape untuk Desktop/Tablet */}
             <Image 
               src="/images/main-toc-p.png" 
               alt="Belajar bareng Cak dan Ning!" 
               width={800}
               height={500}
               className="w-full h-auto object-cover hidden md:block transition-transform duration-500 group-hover:scale-105"
               priority
             />
           </div>
        </aside>
        
        <section className="main-toc">
          <div className="table-head"><span>Hal</span><span>Judul Halaman</span><span>Ikon</span></div>
          <Section title="Bagian 1" tone="blue-section" icon={BookOpen} rows={introRows} onRowClick={handleMarkAsRead} />
          <Section title="Bagian 2" tone="green-section" icon={Circle} rows={stageRows} onRowClick={handleMarkAsRead} />
          <Section title="Bagian 3" tone="orange-section" icon={Star} rows={[["20", 'Kerja Bagus!', 'Kamu berhasil menyelesaikannya!', '#']]} onRowClick={handleMarkAsRead} />
        </section>
        
        <aside className="progress-panel">
          <h2>Progres 20 Halaman</h2>
          <div className="progress-grid">
            {progress.map((page) => {
              const isDone = completedPages.includes(page)
              return (
                <button 
                  key={page} 
                  className={isDone ? 'done' : ''} 
                  aria-label={isDone ? `Halaman ${page} selesai` : `Halaman ${page} belum dipelajari`}
                >
                  <span>{isDone ? <Check /> : page}</span>
                </button>
              )
            })}
          </div>
          <p>Sentuh judul bab untuk mulai belajar</p>
        </aside>
      </div>
    </main>
  )
}