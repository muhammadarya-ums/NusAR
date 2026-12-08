'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import Image from 'next/image'
import {
  ArrowRight,
  BarChart3,
  BookOpen,
  ChevronLeft,
  ChevronRight,
  CircleUserRound,
  Compass,
  Lightbulb,
  Menu,
  ScanLine,
  Sparkles,
  X,
  QrCode
} from 'lucide-react'
import { useUser } from './context/UserContext'

const modules = [
  { label: 'My Modules', imageSrc: '/mymodules.webp', path: '/toc' },
  { label: 'Activities', imageSrc: '/activities.webp', path: '/stage1' },
  { label: 'Quizzes', imageSrc: '/quizzes.webp', path: '/quizzes' },
  { label: 'My Progress', imageSrc: '/myprogress.webp', path: '/progress' },
]

const materials = [
  { title: 'Surabaya Heritage', imageSrc: '/heritage-3d.webp', path: '/scan-heritage' },
  { title: 'Animals Around Us', imageSrc: '/animals-3d.webp', path: '/scan-animals' },
  { title: 'Simple Machines', imageSrc: '/machine-3d.webp', path: '/scan-machines' },
]

// Menambahkan properti path pada setiap item Quick Access
const quickAccess = [
  { label: 'How to Use', imageSrc: '/howtouse.webp', path: '/how-to-use' },
  { label: 'Gallery', imageSrc: '/images.webp', path: '/gallery' },
  { label: 'Bookmarks', imageSrc: '/bookmarks.webp', path: '/bookmarks' },
  { label: 'For Teachers', imageSrc: '/forteachers.webp', path: '/for-teachers' },
  { label: 'Settings', imageSrc: '/settings.webp', path: '/settings' },
]

const navItems = [
  { label: 'Home', icon: Compass, path: '/' },
  { label: 'Modules', icon: BookOpen, path: '/toc' },
  { label: 'Scan', icon: ScanLine, path: '/scan' },
  { label: 'Progress', icon: BarChart3, path: '/progress' },
  { label: 'Profile', icon: CircleUserRound, path: '/profile' },
]

export default function Page() {
  const router = useRouter()
  const [menuOpen, setMenuOpen] = useState(false)
  const [activeNav, setActiveNav] = useState('Home')
  const [materialIndex, setMaterialIndex] = useState(0)
  const [scanStarted, setScanStarted] = useState(false)

  const { user, addProgress } = useUser()

  return (
    <main className="nusar-shell relative bg-[#f8fafc] min-h-screen pb-24 overflow-x-hidden">
      
      {/* Background Ornamen Transparan (Sura, Baya, Rumah Adat) */}
      <div className="absolute top-0 left-0 w-full h-[40vh] z-0 pointer-events-none opacity-40 mix-blend-multiply">
        <Image src="/bg-ornament.webp" alt="Background" fill className="object-cover object-top" priority />
      </div>

      <aside className={`sidebar ${menuOpen ? 'sidebar-open' : ''} z-50`}>
        <div className="sidebar-top">
          <div className="font-black text-2xl text-[#1e3a8a]">Nus<span className="text-[#0d9488]">AR</span></div>
          <button className="close-menu" onClick={() => setMenuOpen(false)} aria-label="Close menu"><X /></button>
        </div>
        <p className="sidebar-label">LEARN WITH NUSAR</p>
        
        <nav className="side-nav" aria-label="Main navigation">
          {navItems.map(({ label, icon: Icon, path }) => (
            <button 
              key={label} 
              className={activeNav === label ? 'active' : ''} 
              onClick={() => { 
                setActiveNav(label)
                setMenuOpen(false)
                if (path && path !== '#') router.push(path)
              }}
            >
              <Icon /><span>{label}</span>
            </button>
          ))}
        </nav>
        
        <div className="sidebar-card">
          <Sparkles /><strong>Keep exploring!</strong><span>New adventures are waiting.</span>
        </div>
      </aside>

      <div className="page-wrap relative z-10">
        
        {/* HEADER */}
        <header className="flex justify-between items-center p-4 pt-6">
          <button className="flex flex-col items-center gap-1 text-[#1e293b] hover:scale-105 active:scale-95 transition-transform" onClick={() => setMenuOpen(true)}>
            <Menu size={28} strokeWidth={2.5} />
            <span className="text-[10px] font-bold uppercase tracking-wider">Menu</span>
          </button>
          
          <div className="flex flex-col items-center">
            {/* Ikon Mahkota/Tugu Kecil di atas Logo */}
            <div className="text-[#38bdf8] mb-0.5"><Sparkles size={20} /></div>
            <h1 className="text-4xl font-black tracking-tight text-[#1e3a8a] leading-none">
              Nus<span className="text-[#0d9488]">AR</span>
            </h1>
          </div>
          
          <button className="relative w-12 h-12 rounded-full border-2 border-white shadow-md overflow-hidden bg-blue-100 hover:scale-105 active:scale-95 transition-transform" onClick={() => router.push('/profile')}>
            {/* Foto Profil (maskot Cak) */}
            <Image src="/game/cak.webp" alt={user ? `Profil ${user}` : 'Profil'} fill className="object-cover" />
          </button>
        </header>

        <div className="content">
          
          {/* INTRO TEXT */}
          <div className="flex flex-col items-center text-center mt-2 mb-6 px-4">
            <p className="text-[#38bdf8] font-bold text-sm md:text-base tracking-widest mb-3 flex items-center gap-2">
              Explore <span className="text-[#94a3b8]">&bull;</span> Learn <span className="text-[#94a3b8]">&bull;</span> Imagine
            </p>
            <div className="px-6 py-1.5 border-2 border-[#d97706] rounded-full bg-white/80 backdrop-blur-sm shadow-sm">
              <span className="font-black text-[#b45309] text-sm md:text-base tracking-wide uppercase">Ethno-STEAM</span>
            </div>
          </div>

          {/* SCAN HERO CARD */}
          <div className="px-4 mb-6 relative">
            <button 
              className={`scan-hero relative w-full aspect-4/3 md:aspect-21/9 rounded-[2.5rem] overflow-hidden shadow-[0_10px_25px_rgba(15,118,110,0.4)] transition-transform hover:scale-[1.02] active:scale-95 ${scanStarted ? 'scan-active' : ''}`} 
              onClick={() => router.push('/scan')} 
              aria-label="Start AR and VR scanning"
            >
              <Image 
                src="/scan-card-content.webp" 
                alt="Background Scan AR Tugu Pahlawan" 
                fill 
                style={{ objectFit: 'cover', zIndex: 0 }} 
                priority
              />
              <ArrowRight className="hero-arrow relative z-10" />
            </button>
          </div>
          
          {/* TIP BOX */}
          <div className="px-5 mb-10">
            <div className="flex items-center gap-4 bg-[#e0f2fe] p-4 rounded-3xl shadow-sm border-2 border-white">
              <div className="bg-[#0ea5e9] rounded-full p-2.5 text-white shadow-md shrink-0 animate-pulse">
                <Lightbulb size={24} />
              </div>
              <p className="text-sm md:text-base font-bold text-[#0369a1] leading-snug">
                Point your camera at the image or object to explore in AR/VR!
              </p>
            </div>
          </div>

          {/* ======================================================== */}
          {/* BAGIAN BAWAH */}
          {/* ======================================================== */}

          <SectionTitle title="E-MODULE" action="View all" onAction={() => router.push('/toc')} />
          
          <div className="module-grid grid grid-cols-2 gap-3 md:gap-4 px-4 mb-8">
            {modules.map(({ label, imageSrc, path }) => (
              <button 
                key={label}
                className="relative w-full aspect-21/9 rounded-2xl md:rounded-3xl overflow-hidden transition-all duration-300 ease-out hover:scale-[1.03] hover:shadow-lg active:scale-95 active:shadow-sm focus:outline-none focus:ring-4 focus:ring-blue-300/50" 
                onClick={() => {
                  if (user) addProgress(label)
                  router.push(path)
                }}
              >
                <Image src={imageSrc} alt={label} fill className="object-cover" sizes="(max-width: 768px) 50vw, 33vw" />
                <div className="absolute inset-0 bg-white/0 hover:bg-white/10 active:bg-black/10 transition-colors pointer-events-none" />
              </button>
            ))}
          </div>

          <SectionTitle title="LEARNING MATERIALS" action="See all" onAction={() => router.push('/gallery')} />
          
          <div className="materials-row relative flex items-center mb-10 mt-2 px-2">
            <button className="carousel-arrow absolute left-0 z-10 bg-white p-2.5 rounded-full shadow-lg text-gray-700 hover:text-[#0d9488] transition-colors active:scale-95" onClick={() => setMaterialIndex(Math.max(materialIndex - 1, 0))}>
              <ChevronLeft size={24} />
            </button>
            
            <div className="materials-window overflow-hidden w-full px-6 py-2">
              <div className="materials-track flex transition-transform duration-500 ease-out gap-4" style={{ transform: `translateX(-${materialIndex * 100}%)` }}>
                {materials.map(({ title, imageSrc, path }) => (
                  <button 
                    key={title} 
                    className="relative shrink-0 w-full md:w-[85%] aspect-video rounded-3xl overflow-hidden transition-all duration-300 ease-out hover:scale-[1.02] hover:shadow-xl active:scale-95 active:shadow-md focus:outline-none focus:ring-4 focus:ring-[#0d9488]/50 bg-white" 
                    onClick={() => { 
                    if (user) addProgress(title);
                    if (path) router.push(path); // <-- Menambahkan perintah untuk berpindah halaman
                              }}
>
                    <Image src={imageSrc} alt={title} fill className="object-cover" sizes="(max-width: 768px) 100vw, 85vw" />
                    <div className="absolute bottom-3 left-3 bg-white/90 backdrop-blur-sm p-2 rounded-xl shadow-md text-[#0d9488]">
                      <ScanLine size={24} />
                    </div>
                    <div className="absolute inset-0 bg-white/0 hover:bg-white/10 active:bg-black/10 transition-colors pointer-events-none" />
                  </button>
                ))}
              </div>
            </div>
            
            <button className="carousel-arrow absolute right-0 z-10 bg-white p-2.5 rounded-full shadow-lg text-gray-700 hover:text-[#0d9488] transition-colors active:scale-95" onClick={() => setMaterialIndex(Math.min(materialIndex + 1, materials.length - 1))}>
              <ChevronRight size={24} />
            </button>
          </div>

          <SectionTitle title="QUICK ACCESS" />
          <div className="quick-grid px-4 mb-8 flex justify-between items-start">
            {quickAccess.map(({ label, imageSrc, path }) => (
              <button 
                className="quick-item group transition-all duration-200 active:scale-95 flex flex-col items-center gap-1.5 w-17.5" 
                key={label}
                onClick={() => path && router.push(path)}
              >
                <div className="relative w-12 h-12 md:w-16 md:h-16 transition-transform duration-300 group-hover:scale-110 drop-shadow-sm">
                  <Image 
                    src={imageSrc} 
                    alt={label} 
                    fill 
                    className="object-contain" 
                    sizes="(max-width: 768px) 48px, 64px" 
                  />
                </div>
                <strong className="text-[10px] md:text-xs text-center leading-tight text-slate-700 font-bold">{label}</strong>
              </button>
            ))}
          </div>
        </div>
      </div>

      <nav className="bottom-nav z-50 fixed bottom-0 w-full bg-white border-t border-gray-200" aria-label="Mobile navigation">
        {navItems.map(({ label, icon: Icon, path }) => (
          <button 
            key={label} 
            className={activeNav === label ? 'active' : ''} 
            onClick={() => {
              setActiveNav(label)
              if (path && path !== '#') router.push(path)
            }}
          >
            <Icon /><span>{label}</span>
          </button>
        ))}
      </nav>
    </main>
  )
}

function SectionTitle({ title, action, onAction }: { title: string; action?: string; onAction?: () => void }) {
  return (
    <div className="section-title px-5 mb-3 flex justify-between items-end">
      <h2 className="text-[#0d9488] font-black text-sm md:text-base tracking-wider uppercase opacity-90">{title}</h2>
      {action && <button onClick={onAction} className="text-gray-500 hover:text-[#0d9488] text-sm font-bold transition-colors flex items-center gap-1 active:scale-95">{action}<ArrowRight size={16} /></button>}
    </div>
  )
}
