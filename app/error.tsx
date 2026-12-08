'use client'

import { useEffect } from 'react'
import Link from 'next/link'

export default function ErrorBoundary({ error, reset }: { error: Error & { digest?: string }; reset: () => void }) {
  useEffect(() => {
    console.error(error)
  }, [error])

  return (
    <main className="grid min-h-screen place-items-center bg-[#fffdfa] p-6 text-center">
      <div className="max-w-sm rounded-[2rem] border border-gray-100 bg-white p-8 shadow-sm">
        <h1 className="text-2xl font-black text-[#123d75]">Ups, ada yang tidak beres</h1>
        <p className="mt-2 text-slate-500">Tenang, progres belajarmu tetap aman. Coba muat ulang halaman ini.</p>
        <div className="mt-6 flex flex-col gap-3">
          <button type="button" onClick={reset} className="min-h-[52px] rounded-2xl bg-[#18a7a2] px-8 font-black text-white">
            Coba Lagi
          </button>
          <Link href="/" className="min-h-[52px] rounded-2xl bg-slate-100 px-8 py-3.5 font-bold text-slate-600">
            Ke Beranda
          </Link>
        </div>
      </div>
    </main>
  )
}
