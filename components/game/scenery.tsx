/**
 * Latar dunia permainan (dekoratif). Dibuat dengan CSS/SVG agar ringan,
 * tajam di semua resolusi, dan tetap jalan offline.
 */
import type { GameTheme } from './types'
import { Tugu } from './art'

export const THEMES = {
  sea: { accent: '#16a39b', accentDark: '#0d6e69', ink: '#12345a', background: '#bfeaff' },
  market: { accent: '#f08a24', accentDark: '#b35d0a', ink: '#40240a', background: '#ffe6bf' },
  batik: { accent: '#2f9e5b', accentDark: '#1d6b3c', ink: '#3b2410', background: '#f6e7cf' },
  kampung: { accent: '#3b82f6', accentDark: '#1d4ed8', ink: '#12345a', background: '#cdebff' },
  time: { accent: '#f59e0b', accentDark: '#b45309', ink: '#3a2a10', background: '#ffe8b8' },
  hero: { accent: '#16a34a', accentDark: '#15803d', ink: '#1f2a1a', background: '#fdf3e3' },
  quake: { accent: '#f08a24', accentDark: '#b35d0a', ink: '#2b2b2b', background: '#e8f4ea' },
  flood: { accent: '#2f80ed', accentDark: '#1b5bb5', ink: '#12345a', background: '#d9ecf7' },
  home: { accent: '#5b6ee1', accentDark: '#3b4bb0', ink: '#1f2547', background: '#f3ede4' },
} satisfies Record<string, GameTheme>

function Cloud({ top, delay, scale = 1, duration = 60 }: { top: string; delay: number; scale?: number; duration?: number }) {
  return (
    <div className="absolute left-0" style={{ top, animation: `g-drift ${duration}s linear ${delay}s infinite`, transform: `scale(${scale})` }}>
      <svg width="140" height="60" viewBox="0 0 140 60" aria-hidden="true">
        <g fill="#fff" opacity=".92">
          <ellipse cx="45" cy="38" rx="34" ry="18" />
          <ellipse cx="80" cy="28" rx="30" ry="22" />
          <ellipse cx="108" cy="40" rx="26" ry="15" />
        </g>
      </svg>
    </div>
  )
}

function Waves({ bottom, color, slow }: { bottom: string; color: string; slow?: boolean }) {
  const svg = encodeURIComponent(
    `<svg xmlns='http://www.w3.org/2000/svg' width='160' height='46' viewBox='0 0 160 46'><path d='M0 20 Q20 6 40 20 T80 20 T120 20 T160 20 V46 H0 Z' fill='${color}'/></svg>`,
  )
  return <div className={`g-waves ${slow ? 'slow' : ''}`} style={{ bottom, backgroundImage: `url("data:image/svg+xml,${svg}")` }} />
}

function Sun({ x = '82%', y = '9%', size = 90 }: { x?: string; y?: string; size?: number }) {
  return (
    <div className="absolute" style={{ left: x, top: y, width: size, height: size }}>
      <div className="anim-spin-slow absolute inset-[-30%] rounded-full" style={{ background: 'repeating-conic-gradient(rgba(255,214,64,.35) 0 10deg, transparent 10deg 24deg)' }} />
      <div className="absolute inset-0 rounded-full bg-[#ffd640] shadow-[0_0_40px_10px_rgba(255,214,64,.55)]" />
    </div>
  )
}

/** Pantai Kenjeran dengan siluet Jembatan Suramadu di kejauhan. */
export function SeaScenery() {
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#7fd0ff 0%, #c6ecff 52%, #9fdcf0 52%, #3fb5d8 100%)' }}>
      <Sun />
      <Cloud top="8%" delay={-10} />
      <Cloud top="20%" delay={-38} scale={0.7} duration={80} />
      <svg className="absolute left-0 w-full" style={{ top: 'calc(52% - 46px)' }} height="48" viewBox="0 0 800 48" preserveAspectRatio="none" aria-hidden="true">
        <g fill="#7fa3b8" opacity=".75">
          <rect x="0" y="34" width="800" height="5" />
          <path d="M300 34 L330 4 L360 34 Z M440 34 L470 4 L500 34 Z" />
          <path d="M330 4 L300 34 M330 4 L270 34 M330 4 L360 34 M330 4 L390 34 M470 4 L440 34 M470 4 L410 34 M470 4 L500 34 M470 4 L530 34" stroke="#7fa3b8" strokeWidth="1.5" fill="none" />
          <rect x="326" y="2" width="8" height="32" />
          <rect x="466" y="2" width="8" height="32" />
        </g>
      </svg>
      <Waves bottom="40%" color="#7fd0ea" slow />
      <Waves bottom="24%" color="#4fc0e0" />
      <Waves bottom="8%" color="#2aa6cf" slow />
      <div className="absolute inset-x-0 bottom-0 h-[9%]" style={{ background: 'linear-gradient(#f7deb0, #eac58a)' }} />
    </div>
  )
}

/** Lapak Pasar Ikan Kenjeran: tenda bergaris & meja kayu. */
export function MarketScenery() {
  const awning = encodeURIComponent(
    `<svg xmlns='http://www.w3.org/2000/svg' width='80' height='70' viewBox='0 0 80 70'><rect width='40' height='50' fill='#f05a3c'/><rect x='40' width='40' height='50' fill='#fff7ec'/><path d='M0 50 Q20 74 40 50 Z' fill='#f05a3c'/><path d='M40 50 Q60 74 80 50 Z' fill='#fff7ec'/></svg>`,
  )
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#ffd9a0, #ffe9c9 60%)' }}>
      <div className="absolute inset-x-0 top-0 h-[70px]" style={{ backgroundImage: `url("data:image/svg+xml,${awning}")`, backgroundRepeat: 'repeat-x', filter: 'drop-shadow(0 6px 6px rgba(0,0,0,.15))' }} />
      {[18, 50, 82].map((x) => (
        <div key={x} className="anim-swing absolute top-[60px]" style={{ left: `${x}%` }}>
          <div className="mx-auto h-8 w-0.5 bg-[#5b3b20]" />
          <div className="h-6 w-10 -translate-x-[45%] rounded-b-full bg-[#ffd640] shadow-[0_8px_20px_8px_rgba(255,214,64,.35)]" />
        </div>
      ))}
      <div className="absolute inset-x-0 bottom-0 h-[16%]" style={{ background: 'repeating-linear-gradient(90deg, #b9783f 0 60px, #a9692f 60px 64px)', boxShadow: 'inset 0 8px 0 #8a5427' }} />
    </div>
  )
}

/** Sanggar batik: dinding hangat bermotif semanggi samar. */
export function BatikScenery() {
  const motif = encodeURIComponent(
    `<svg xmlns='http://www.w3.org/2000/svg' width='90' height='90' viewBox='-45 -45 90 90'><g fill='none' stroke='#c79a5a' stroke-width='2' opacity='.45'>${[0, 90, 180, 270]
      .map((d) => `<path transform='rotate(${d}) translate(0 -13) rotate(180) scale(.45)' d='M0 -6 C -10 -22, -30 -14, -22 2 C -16 12, -4 18, 0 26 C 4 18, 16 12, 22 2 C 30 -14, 10 -22, 0 -6 Z'/>`)
      .join('')}<circle r='3'/></g></svg>`,
  )
  return (
    <div className="absolute inset-0" style={{ backgroundColor: '#f6e7cf', backgroundImage: `url("data:image/svg+xml,${motif}")` }}>
      <div className="absolute inset-x-0 top-0 h-3 bg-[#8a5a2b]" />
      <div className="absolute inset-x-0 bottom-0 h-[14%]" style={{ background: 'repeating-linear-gradient(90deg, #9a6a3a 0 70px, #8a5a2b 70px 74px)', boxShadow: 'inset 0 8px 0 #6f4520' }} />
    </div>
  )
}

/** Kampung Peneleh: deretan rumah lama & pepohonan. */
export function KampungScenery() {
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#8fd3ff, #d9f1ff 70%)' }}>
      <Sun x="8%" y="7%" size={70} />
      <Cloud top="10%" delay={-20} />
      <Cloud top="22%" delay={-50} scale={0.6} duration={90} />
      <svg className="absolute bottom-0 left-0 h-[34%] w-full" viewBox="0 0 800 200" preserveAspectRatio="xMidYMax slice" aria-hidden="true">
        <g fill="#a7c7dd">
          <path d="M0 120 L40 90 L80 120 V200 H0 Z M90 110 H170 V200 H90 Z M100 110 L130 80 L160 110 Z M190 100 L240 60 L290 100 V200 H190 Z M310 115 H400 V200 H310 Z M300 115 L355 78 L410 115 Z M430 95 L480 55 L530 95 V200 H430 Z M550 112 H640 V200 H550 Z M540 112 L595 76 L650 112 Z M670 100 L720 64 L770 100 V200 H670 Z" />
        </g>
        <rect y="170" width="800" height="30" fill="#8fd16a" />
      </svg>
    </div>
  )
}

/** Lapangan Tugu Pahlawan saat pagi cerah. */
export function HeroScenery() {
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#ffd7a8 0%, #ffeccc 45%, #fdf3e3 100%)' }}>
      <Cloud top="12%" delay={-15} scale={0.8} />
      <div className="absolute bottom-[12%] right-[6%] h-[55%] opacity-15" style={{ aspectRatio: '60/160' }}>
        <Tugu />
      </div>
      <svg className="absolute left-0 top-0 h-16 w-full" viewBox="0 0 800 60" preserveAspectRatio="none" aria-hidden="true">
        <path d="M0 6 Q200 40 400 6 T800 6" fill="none" stroke="#9ca3af" strokeWidth="2" />
        {Array.from({ length: 16 }, (_, i) => {
          const x = 25 + i * 50
          const t = x / 400
          const y = Math.round((6 + 17 * Math.sin(Math.PI * (t % 1))) * 10) / 10
          return <path key={i} d={`M${x - 12} ${y} L${x + 12} ${y} L${x} ${y + 22} Z`} fill={i % 2 ? '#fff' : '#e11d2a'} stroke="#e5e7eb" strokeWidth="1" />
        })}
      </svg>
      <div className="absolute inset-x-0 bottom-0 h-[12%] bg-[#cfe8b0]" />
    </div>
  )
}

/** Pesisir Kenjeran dengan bukit (Unit 3 — nuansa tenang). */
export function CoastScenery() {
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#bfe3f2, #e8f4ea 70%)' }}>
      <Cloud top="9%" delay={-25} scale={0.9} duration={95} />
      <svg className="absolute bottom-0 left-0 h-[36%] w-full" viewBox="0 0 800 200" preserveAspectRatio="none" aria-hidden="true">
        <path d="M0 200 V120 Q160 40 330 110 T800 70 V200 Z" fill="#a8d5a2" />
        <path d="M0 200 V160 Q200 120 400 160 T800 150 V200 Z" fill="#8cc788" />
      </svg>
    </div>
  )
}

/** Langit mendung + gerimis ringan untuk banjir rob. */
export function RainScenery() {
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#a9bfd0, #d9ecf7 70%)' }}>
      <Cloud top="6%" delay={-5} duration={120} />
      <Cloud top="14%" delay={-60} scale={0.8} duration={140} />
      <div
        className="absolute inset-0 opacity-30"
        style={{ backgroundImage: 'repeating-linear-gradient(105deg, transparent 0 22px, rgba(255,255,255,.9) 22px 23px)', animation: 'g-wave-x 3s linear infinite', width: '200%' }}
      />
      <Waves bottom="0" color="#7fb7d9" slow />
    </div>
  )
}

/** Ruang dalam rumah (dapur/kamar). */
export function HomeScenery() {
  return (
    <div className="absolute inset-0" style={{ background: 'linear-gradient(#f7efe2, #efe4d2)' }}>
      <div className="absolute inset-0 opacity-40" style={{ backgroundImage: 'repeating-linear-gradient(90deg, transparent 0 46px, rgba(170,140,100,.25) 46px 48px)' }} />
      <div className="absolute inset-x-0 bottom-0 h-[14%]" style={{ background: 'repeating-linear-gradient(90deg, #d7c3a3 0 56px, #cbb592 56px 58px)' }} />
    </div>
  )
}
