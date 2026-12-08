/**
 * Ilustrasi vektor ringan (SVG) yang dipakai di dalam permainan. Semua
 * gambar diskalakan mengikuti kotak induknya (width/height 100%).
 */
import type { CSSProperties, ReactNode } from 'react'

/** Emoji yang diskalakan seperti gambar (berguna untuk ikon benda). */
export function Emo({ children, className, style }: { children: string; className?: string; style?: CSSProperties }) {
  return (
    <svg viewBox="0 0 100 100" className={className ?? 'h-full w-full'} style={style} aria-hidden="true">
      <text x="50" y="54" fontSize="78" textAnchor="middle" dominantBaseline="middle">{children}</text>
    </svg>
  )
}

export function Sprite({ src, alt, className, style }: { src: string; alt: string; className?: string; style?: CSSProperties }) {
  // eslint-disable-next-line @next/next/no-img-element
  return <img src={src} alt={alt} draggable={false} className={className ?? 'h-full w-full object-contain'} style={style} />
}

export function Fish({ color = 'blue', className, style }: { color?: 'blue' | 'red'; className?: string; style?: CSSProperties }) {
  return <Sprite src={color === 'red' ? '/game/fish-red.webp' : '/game/fish-blue.webp'} alt="ikan" className={className} style={style} />
}

/** Motif daun semanggi (4 daun berbentuk hati). `leaves` = jumlah daun yang tampil. */
export function Semanggi({ leaves = 4, color = '#2f9e5b', dark = '#1d6b3c', className, highlight }: { leaves?: number; color?: string; dark?: string; className?: string; highlight?: boolean }) {
  const heart = 'M0 -6 C -10 -22, -30 -14, -22 2 C -16 12, -4 18, 0 26 C 4 18, 16 12, 22 2 C 30 -14, 10 -22, 0 -6 Z'
  return (
    <svg viewBox="-60 -60 120 120" className={className ?? 'h-full w-full'} aria-hidden="true">
      <circle r="56" fill={highlight ? '#fff4c2' : 'transparent'} />
      {[0, 90, 180, 270].map((deg, i) => (
        <g key={deg} transform={`rotate(${deg}) translate(0 -26) rotate(180)`} opacity={i < leaves ? 1 : 0.18}>
          <path d={heart} fill={i < leaves ? color : '#9ca3af'} stroke={i < leaves ? dark : '#6b7280'} strokeWidth="3" strokeDasharray={i < leaves ? undefined : '5 4'} />
          {i < leaves && <path d="M0 -2 L0 20" stroke={dark} strokeWidth="2.5" strokeLinecap="round" opacity=".6" />}
        </g>
      ))}
      <circle r="7" fill="#f5b50a" stroke="#c48600" strokeWidth="2.5" />
    </svg>
  )
}

export function House({ wall = '#f8e3c4', roof = '#c2410c', door = '#2563eb', label, flower, className }: { wall?: string; roof?: string; door?: string; label?: string; flower?: boolean; className?: string }) {
  return (
    <svg viewBox="0 0 100 100" className={className ?? 'h-full w-full'} aria-hidden="true">
      <rect x="16" y="44" width="68" height="50" rx="4" fill={wall} stroke="#7c4a1e" strokeWidth="3" />
      <path d="M8 48 L50 12 L92 48 Z" fill={roof} stroke="#7c2d12" strokeWidth="3" strokeLinejoin="round" />
      <rect x="40" y="62" width="20" height="32" rx="3" fill={door} stroke="#1e293b" strokeWidth="2.5" />
      <circle cx="55" cy="79" r="2" fill="#fde68a" />
      <rect x="22" y="55" width="13" height="13" rx="2" fill="#bfe6ff" stroke="#7c4a1e" strokeWidth="2" />
      <rect x="65" y="55" width="13" height="13" rx="2" fill="#bfe6ff" stroke="#7c4a1e" strokeWidth="2" />
      {label && (
        <g>
          <circle cx="50" cy="36" r="9" fill="#fff" stroke="#7c2d12" strokeWidth="2" />
          <text x="50" y="40.5" fontSize="12" fontWeight="800" textAnchor="middle" fill="#7c2d12">{label}</text>
        </g>
      )}
      {flower && (
        <g>
          <circle cx="12" cy="88" r="6" fill="#ec4899" />
          <circle cx="12" cy="88" r="2.4" fill="#fde047" />
          <circle cx="88" cy="88" r="6" fill="#ec4899" />
          <circle cx="88" cy="88" r="2.4" fill="#fde047" />
        </g>
      )}
    </svg>
  )
}

export function Tree({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 100 100" className={className ?? 'h-full w-full'} aria-hidden="true">
      <rect x="44" y="58" width="12" height="34" rx="3" fill="#8b5a2b" />
      <circle cx="50" cy="40" r="28" fill="#3fa34d" />
      <circle cx="32" cy="52" r="16" fill="#4cb85a" />
      <circle cx="68" cy="52" r="16" fill="#4cb85a" />
      <circle cx="42" cy="30" r="8" fill="#6fd17b" opacity=".8" />
    </svg>
  )
}

/** Siluet Tugu Pahlawan Surabaya (monumen berbentuk paku terbalik). */
export function Tugu({ className, color = '#f3efe6', stroke = '#5b6472' }: { className?: string; color?: string; stroke?: string }) {
  return (
    <svg viewBox="0 0 60 160" className={className ?? 'h-full w-full'} aria-hidden="true">
      <rect x="6" y="146" width="48" height="10" rx="2" fill="#cbd5e1" stroke={stroke} strokeWidth="2" />
      <rect x="14" y="136" width="32" height="12" rx="2" fill="#e2e8f0" stroke={stroke} strokeWidth="2" />
      <path d="M20 136 L24 30 Q30 18 36 30 L40 136 Z" fill={color} stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
      {[52, 72, 92, 112].map((y) => {
        const inset = ((136 - y) * 4) / 106
        return <path key={y} d={`M${20 + inset} ${y} L${40 - inset} ${y}`} stroke={stroke} strokeWidth="1.5" opacity=".35" />
      })}
      <path d="M24 30 Q30 8 36 30" fill="none" stroke={stroke} strokeWidth="2.5" />
    </svg>
  )
}

export function MerahPutih({ className, waving = true }: { className?: string; waving?: boolean }) {
  return (
    <svg viewBox="0 0 100 100" className={className ?? 'h-full w-full'} aria-hidden="true">
      <rect x="14" y="8" width="5" height="88" rx="2" fill="#78716c" />
      <circle cx="16.5" cy="8" r="4" fill="#f5b50a" />
      <g className={waving ? 'anim-flag' : undefined} style={{ transformOrigin: '19px 14px' }}>
        <path d="M19 12 Q45 4 70 12 T92 12 L92 34 Q70 26 45 34 T19 34 Z" fill="#e11d2a" />
        <path d="M19 34 Q45 26 70 34 T92 34 L92 56 Q70 48 45 56 T19 56 Z" fill="#fff" stroke="#e5e7eb" strokeWidth="1" />
      </g>
    </svg>
  )
}

/** Bendera kecil titik kumpul (hijau = aman). */
export function AssemblyFlag({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 100 100" className={className ?? 'h-full w-full'} aria-hidden="true">
      <ellipse cx="34" cy="92" rx="22" ry="6" fill="rgba(0,0,0,.18)" />
      <rect x="30" y="10" width="6" height="82" rx="3" fill="#475569" />
      <g className="anim-flag" style={{ transformOrigin: '36px 14px' }}>
        <path d="M36 12 L88 24 L36 44 Z" fill="#22c55e" stroke="#15803d" strokeWidth="3" strokeLinejoin="round" />
        <circle cx="52" cy="27" r="5" fill="#fff" />
      </g>
    </svg>
  )
}

export function Envelope({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 100 100" className={className ?? 'h-full w-full'} aria-hidden="true">
      <rect x="10" y="24" width="80" height="54" rx="6" fill="#fff" stroke="#f59e0b" strokeWidth="4" />
      <path d="M12 28 L50 56 L88 28" fill="none" stroke="#f59e0b" strokeWidth="4" strokeLinejoin="round" />
      <circle cx="74" cy="66" r="7" fill="#ef4444" />
    </svg>
  )
}

/** Token pemain: wajah maskot dalam lingkaran. */
export function MascotToken({ who = 'cak', ring = '#ffffff', badge }: { who?: 'cak' | 'ning'; ring?: string; badge?: ReactNode }) {
  return (
    <div className="relative h-full w-full">
      <div className="h-full w-full overflow-hidden rounded-full border-[3px] bg-[#fff4d6] shadow-[0_4px_8px_rgba(0,0,0,0.3)]" style={{ borderColor: ring }}>
        <Sprite src={`/game/${who}.webp`} alt={who === 'cak' ? 'Cak' : 'Ning'} className="h-full w-full object-cover" />
      </div>
      {badge && <div className="absolute -bottom-1 -right-1 h-[45%] w-[45%]">{badge}</div>}
    </div>
  )
}

/** Panel langit berdasarkan bagian hari. */
export type DayPart = 'pagi' | 'siang' | 'sore' | 'malam'

export const DAY_INFO: Record<DayPart, { label: string; sky: string; ground: string; sunY: number; sunX: number; night: boolean; sun: string }> = {
  pagi: { label: 'Pagi', sky: 'linear-gradient(#ffd7a8, #bfe6ff 70%)', ground: '#8fd16a', sunY: 62, sunX: 18, night: false, sun: '#ffb347' },
  siang: { label: 'Siang', sky: 'linear-gradient(#3fa9f5, #9fdcff)', ground: '#7cc95a', sunY: 14, sunX: 50, night: false, sun: '#ffe14d' },
  sore: { label: 'Sore', sky: 'linear-gradient(#ff9a5a, #ffd28a 70%)', ground: '#a6b85a', sunY: 60, sunX: 82, night: false, sun: '#ff7a3d' },
  malam: { label: 'Malam', sky: 'linear-gradient(#0f1d4a, #2b3f80)', ground: '#2f4a3a', sunY: 18, sunX: 72, night: true, sun: '#f6f1c7' },
}

export function SkyPanel({ part, className, children, showTugu = true }: { part: DayPart; className?: string; children?: ReactNode; showTugu?: boolean }) {
  const info = DAY_INFO[part]
  return (
    <div className={`relative overflow-hidden ${className ?? 'h-full w-full'}`} style={{ background: info.sky }}>
      {info.night &&
        [12, 28, 44, 60, 80, 90, 36, 70].map((x, i) => (
          <span key={i} className="anim-twinkle absolute h-1.5 w-1.5 rounded-full bg-white" style={{ left: `${x}%`, top: `${8 + ((i * 17) % 40)}%`, animationDelay: `${i * 0.3}s` }} />
        ))}
      <div
        className="absolute rounded-full"
        style={{
          left: `${info.sunX}%`, top: `${info.sunY}%`, width: '22%', aspectRatio: '1', transform: 'translate(-50%, 0)',
          background: info.sun, boxShadow: info.night ? '0 0 18px 4px rgba(246,241,199,.5)' : `0 0 30px 10px ${info.sun}88`,
        }}
      >
        {info.night && <span className="absolute right-[-12%] top-[-8%] h-[80%] w-[80%] rounded-full" style={{ background: '#1d2d63' }} />}
      </div>
      {showTugu && (
        <div className="absolute bottom-[14%] left-1/2 h-[62%] -translate-x-1/2" style={{ aspectRatio: '60/160', filter: info.night ? 'brightness(.55)' : undefined }}>
          <Tugu />
        </div>
      )}
      <div className="absolute inset-x-0 bottom-0 h-[18%]" style={{ background: info.ground }} />
      {children}
    </div>
  )
}
