'use client'

import { useState } from 'react'
import { useRouter } from 'next/navigation'
import Image from 'next/image'
import {
  ArrowRight,
  BarChart3,
  BookOpen,
  Bookmark,
  ChevronLeft,
  ChevronRight,
  CircleUserRound,
  Compass,
  Headphones,
  Image as ImageIcon,
  Lightbulb,
  Menu,
  QrCode,
  ScanLine,
  Settings,
  Sparkles,
  UsersRound,
  X,
} from 'lucide-react'
import { useUser } from './context/UserContext'

const modules = [
  { label: 'My Modules', imageSrc: '/mymodules.png', path: '/toc' },
  { label: 'Activities', imageSrc: '/activities.png', path: '/stage1' },
  { label: 'Quizzes', imageSrc: '/quizzes.png', path: '/quizzes' },
  { label: 'My Progress', imageSrc: '/myprogress.png', path: '/progress' },
]

// UPDATE: Array materials sekarang menggunakan gambar .png 3D utuh 16:9
const materials = [
  { title: 'Surabaya Heritage', imageSrc: '/heritage-3d.png' },
  { title: 'Animals Around Us', imageSrc: '/animals-3d.png' },
  { title: 'Simple Machines', imageSrc: '/machine-3d.png' },
]

const quickAccess = [
  { label: 'How to Use', icon: Headphones, tone: 'coral' },
  { label: 'Gallery', icon: ImageIcon, tone: 'yellow' },
  { label: 'Bookmarks', icon: Bookmark, tone: 'green' },
  { label: 'For Teachers', icon: UsersRound, tone: 'purple' },
  { label: 'Settings', icon: Settings, tone: 'blue' },
]

const navItems = [
  { label: 'Home', icon: Compass, path: '/' },
  { label: 'Modules', icon: BookOpen, path: '/toc' },
  { label: 'Scan', icon: ScanLine, path: '/scan' },
  { label: 'Progress', icon: BarChart3, path: '/progress' },
  { label: 'Profile', icon: CircleUserRound, path: '/profile' },
]

function Brand() {
  return (
    <div className="brand" aria-label="NusAR home">
      <span className="brand-mark">⌁</span>
      <span className="brand-nus">Nus</span><span className="brand-ar">AR</span>
    </div>
  )
}

export default function Page() {
  const router = useRouter()
  const [menuOpen, setMenuOpen] = useState(false)
  const [activeNav, setActiveNav] = useState('Home')
  const [scanStarted, setScanStarted] = useState(false)
  const [materialIndex, setMaterialIndex] = useState(0)

  const { user, addProgress } = useUser()

  return (
    <main className="nusar-shell relative bg-[#f8fafc] min-h-screen pb-24 overflow-x-hidden">
      
      {/* Background Ornamen Transparan (Sura, Baya, Rumah Adat) */}
      <div className="absolute top-0 left-0 w-full h-[40vh] z-0 pointer-events-none opacity-40 mix-blend-multiply">
        <Image src="/bg-ornament.png" alt="Background" fill className="object-cover object-top" priority />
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
        
        {/* HEADER BARU (Sesuai Foto Kedua) */}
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
            {/* Foto Profil */}
            <Image src="/avatar-boy.png" alt="Profile" fill className="object-cover" />
          </button>
        </header>

        <div className="content">
          
          {/* INTRO TEXT BARU (Sesuai Foto Kedua) */}
          <div className="flex flex-col items-center text-center mt-2 mb-6 px-4">
            <p className="text-[#38bdf8] font-bold text-sm md:text-base tracking-widest mb-3 flex items-center gap-2">
              Explore <span className="text-[#94a3b8]">&bull;</span> Learn <span className="text-[#94a3b8]">&bull;</span> Imagine
            </p>
            <div className="px-6 py-1.5 border-2 border-[#d97706] rounded-full bg-white/80 backdrop-blur-sm shadow-sm">
              <span className="font-black text-[#b45309] text-sm md:text-base tracking-wide uppercase">Ethno-STEAM</span>
            </div>
          </div>

          <button 
            className={`scan-hero relative overflow-hidden ${scanStarted ? 'scan-active' : ''}`} 
            onClick={() => router.push('/scan')} 
            aria-label="Start AR and VR scanning"
          >
            <Image 
              src="/main-hero.png" 
              alt="Background Scan AR Tugu Pahlawan" 
              fill 
              style={{ objectFit: 'cover', zIndex: 0 }} 
              priority
            />
            <div className="scan-copy relative z-10">
              <div className="scan-icon"><QrCode /></div>
              <div>
                <h2>SCAN MODUL</h2>
                <p>Ketuk untuk membuka kamera AR</p>
              </div>
            </div>
            <ArrowRight className="hero-arrow relative z-10" />
          </button>
          
          <div className="tip">
            <span className="tip-icon"><Lightbulb /></span>
            <p><strong>Point your camera</strong> at the image or object to explore in AR/VR!</p>
            <span className="bot">●</span>
          </div>

          <SectionTitle title="E-MODULE" action="View all" />
          
          {/* Area E-Module menggunakan Full Image 3D */}
          <div className="module-grid grid grid-cols-2 gap-3 md:gap-4">
            {modules.map(({ label, imageSrc, path }) => (
              <button 
                key={label}
                className="relative w-full aspect-[21/9] rounded-2xl md:rounded-3xl overflow-hidden transition-all duration-300 ease-out hover:scale-[1.03] hover:shadow-lg active:scale-95 active:shadow-sm focus:outline-none focus:ring-4 focus:ring-blue-300/50" 
                onClick={() => {
                  if (user) {
                    addProgress(label)
                  }
                  router.push(path)
                }}
                aria-label={`Menu ${label}`}
              >
                <Image 
                  src={imageSrc} 
                  alt={label} 
                  fill 
                  className="object-cover"
                  sizes="(max-width: 768px) 50vw, 33vw"
                />
                <div className="absolute inset-0 bg-white/0 hover:bg-white/10 active:bg-black/10 transition-colors pointer-events-none" />
              </button>
            ))}
          </div>

          <SectionTitle title="LEARNING MATERIALS" action="See all" />
          
          {/* UPDATE: Area Learning Materials sekarang menggunakan Full Image 3D (16:9) PNG */}
          <div className="materials-row relative flex items-center mb-6 mt-4">
            <button 
              className="carousel-arrow absolute -left-2 z-10 bg-white/90 p-2 rounded-full shadow-md text-gray-700 hover:text-[#0d9488] transition-colors" 
              onClick={() => setMaterialIndex(Math.max(materialIndex - 1, 0))} 
              aria-label="Previous materials"
            >
              <ChevronLeft size={24} />
            </button>
            
            <div className="materials-window overflow-hidden w-full px-8 py-2">
              <div 
                className="materials-track flex transition-transform duration-500 ease-out gap-4" 
                style={{ transform: `translateX(-${materialIndex * 100}%)` }}
              >
                {materials.map(({ title, imageSrc }) => (
                  <button 
                    key={title} 
                    className="relative flex-shrink-0 w-full md:w-[85%] aspect-[16/9] rounded-3xl overflow-hidden transition-all duration-300 ease-out hover:scale-[1.02] hover:shadow-xl active:scale-95 active:shadow-md focus:outline-none focus:ring-4 focus:ring-[#0d9488]/50 bg-white" 
                    onClick={() => { if (user) addProgress(title); }}
                  >
                    <Image 
                      src={imageSrc} 
                      alt={title} 
                      fill 
                      className="object-cover"
                      sizes="(max-width: 768px) 100vw, 85vw"
                    />
                    {/* Ikon Scan mengambang agar anak tahu ini bisa di-scan */}
                    <div className="absolute bottom-3 left-3 bg-white/90 backdrop-blur-sm p-2 rounded-xl shadow-md text-[#0d9488]">
                      <ScanLine size={24} />
                    </div>
                    <div className="absolute inset-0 bg-white/0 hover:bg-white/10 active:bg-black/10 transition-colors pointer-events-none" />
                  </button>
                ))}
              </div>
            </div>
            
            <button 
              className="carousel-arrow absolute -right-2 z-10 bg-white/90 p-2 rounded-full shadow-md text-gray-700 hover:text-[#0d9488] transition-colors" 
              onClick={() => setMaterialIndex(Math.min(materialIndex + 1, materials.length - 1))} 
              aria-label="Next materials"
            >
              <ChevronRight size={24} />
            </button>
          </div>

          <SectionTitle title="QUICK ACCESS" />
          <div className="quick-grid">
            {quickAccess.map(({ label, icon: Icon, tone }) => (
              <button className="quick-item group transition-all duration-200 active:scale-95" key={label}>
                <span className={`quick-icon ${tone} transition-transform group-hover:scale-110`}><Icon /></span>
                <strong>{label}</strong>
              </button>
            ))}
          </div>
        </div>
      </div>

      <nav className="bottom-nav" aria-label="Mobile navigation">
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

function SectionTitle({ title, action }: { title: string; action?: string }) {
  return (
    <div className="section-title">
      <h2>{title}</h2>
      {action && <button className="hover:text-blue-600 transition-colors">{action}<ArrowRight /></button>}
    </div>
  )
}
