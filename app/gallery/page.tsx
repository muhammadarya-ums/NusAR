'use client'

import Image from 'next/image'
import Link from 'next/link'
import { ChevronRight } from 'lucide-react'
import AppShell, { ShellCard } from '@/components/shell/AppShell'

const ITEMS = [
  { src: '/game/boat.webp', title: 'Perahu Nelayan Kenjeran', text: 'Nelayan di Pantai Kenjeran berangkat melaut dengan perahu kayu berwarna cerah.', path: '/stage1/level1', w: 560, h: 394 },
  { src: '/game/market.webp', title: 'Pasar Ikan Kenjeran', text: 'Tempat warga menjual hasil laut: ikan, kerang, dan aneka olahan ikan asap.', path: '/stage1/level2', w: 760, h: 507 },
  { src: '/game/batik.webp', title: 'Batik Semanggi', text: 'Motif daun semanggi berhelai empat, terinspirasi dari kuliner khas Surabaya, Semanggi Suroboyo.', path: '/stage1/level3', w: 760, h: 507 },
  { src: '/main-hero.webp', title: 'Tugu Pahlawan', text: 'Monumen setinggi 41 meter untuk mengenang perjuangan arek-arek Suroboyo pada 10 November 1945.', path: '/stage2/level3', w: 1600, h: 478 },
  { src: '/scan-card-content.webp', title: 'Ikon Kota Surabaya', text: 'Tugu Pahlawan, Jembatan Suramadu, dan Kampung Peneleh — jejak sejarah dan kebanggaan kota.', path: '/stage2/level1', w: 1670, h: 942 },
  { src: '/game/klepon.webp', title: 'Kue Klepon', text: 'Kue tradisional dari tepung ketan berisi gula merah dan bertabur kelapa parut.', path: '/stage1/level2', w: 220, h: 222 },
  { src: '/game/lapis.webp', title: 'Kue Lapis', text: 'Kue berlapis-lapis warna yang lembut, sering hadir di pasar tradisional.', path: '/stage1/level2', w: 220, h: 218 },
]

export default function GalleryPage() {
  return (
    <AppShell eyebrow="GALERI" title="Budaya" titleEm="Surabaya." topTitle="Galeri" topSubtitle="Kenali budaya Surabaya">
      <div className="grid gap-4 sm:grid-cols-2">
        {ITEMS.map((item) => (
          <ShellCard key={item.title} className="!mt-0 overflow-hidden !p-0">
            <div className="relative aspect-video bg-slate-100">
              <Image src={item.src} alt={item.title} fill sizes="(max-width: 640px) 100vw, 50vw" className={item.w / item.h < 1.3 ? 'object-contain p-4' : 'object-cover'} />
            </div>
            <div className="p-5">
              <h2 className="text-lg font-black text-slate-800">{item.title}</h2>
              <p className="mt-1 text-sm leading-relaxed text-slate-600">{item.text}</p>
              <Link href={item.path} className="mt-3 inline-flex min-h-[44px] items-center gap-1 font-bold text-teal-600">
                Main di level terkait <ChevronRight size={18} />
              </Link>
            </div>
          </ShellCard>
        ))}
      </div>
    </AppShell>
  )
}
