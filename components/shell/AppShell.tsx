'use client'

/**
 * Kerangka halaman (sidebar, topbar, bottom-nav) yang sama persis dengan
 * halaman Profil & Progres, dipakai untuk halaman pendukung baru agar
 * tampilannya seragam.
 */
import { useState, type ReactNode } from 'react'
import { useRouter } from 'next/navigation'
import { BarChart3, BookOpen, ChevronRight, CircleUserRound, Compass, Menu, ScanLine, Sparkles, X } from 'lucide-react'
import { useUser } from '@/app/context/UserContext'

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

export interface AppShellProps {
  eyebrow: string
  title: string
  titleEm: string
  topTitle: string
  topSubtitle: string
  activeNav?: string
  children: ReactNode
}

export default function AppShell({ eyebrow, title, titleEm, topTitle, topSubtitle, activeNav = '', children }: AppShellProps) {
  const router = useRouter()
  const [menuOpen, setMenuOpen] = useState(false)
  const { user } = useUser()

  const go = (path: string) => {
    setMenuOpen(false)
    router.push(path)
  }

  return (
    <main className="nusar-shell">
      <aside className={`sidebar ${menuOpen ? 'sidebar-open' : ''}`}>
        <div className="sidebar-top"><Brand /><button className="close-menu" onClick={() => setMenuOpen(false)} aria-label="Close menu"><X /></button></div>
        <p className="sidebar-label">LEARN WITH NUSAR</p>
        <nav className="side-nav" aria-label="Main navigation">
          {navItems.map(({ label, icon: Icon, path }) => (
            <button key={label} className={activeNav === label ? 'active' : ''} onClick={() => go(path)}>
              <Icon /><span>{label}</span>
            </button>
          ))}
        </nav>
        <div className="sidebar-card"><Sparkles /><strong>Keep exploring!</strong><span>New adventures are waiting.</span></div>
      </aside>

      <div className="page-wrap">
        <header className="topbar">
          <button className="menu-button" onClick={() => setMenuOpen(true)} aria-label="Open menu"><Menu /></button>
          <div className="mobile-brand"><Brand /></div>
          <div className="topbar-copy"><p>{topTitle}</p><span>{topSubtitle}</span></div>
          <button className="profile-button" aria-label="Open profile" onClick={() => go('/profile')}>
            <span className="avatar-face">✦</span><span className="profile-name">{user ? user : 'Masuk'}</span><ChevronRight />
          </button>
        </header>

        <div className="content">
          <div className="intro">
            <div>
              <p className="eyebrow">{eyebrow}</p>
              <h1>{title} <em>{titleEm}</em></h1>
            </div>
          </div>
          {children}
        </div>
      </div>

      <nav className="bottom-nav" aria-label="Mobile navigation">
        {navItems.map(({ label, icon: Icon, path }) => (
          <button key={label} className={activeNav === label ? 'active' : ''} onClick={() => go(path)}>
            <Icon /><span>{label}</span>
          </button>
        ))}
      </nav>
    </main>
  )
}

/** Kartu konten dengan gaya yang sama seperti kartu Profil. */
export function ShellCard({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <section className={`mt-4 rounded-[2rem] border border-gray-100 bg-white/80 p-6 shadow-sm backdrop-blur-md ${className}`}>{children}</section>
}
