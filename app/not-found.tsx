import Link from 'next/link'

export default function NotFound() {
  return (
    <main className="grid min-h-screen place-items-center bg-[#fffdfa] p-6 text-center">
      <div className="max-w-sm rounded-[2rem] border border-gray-100 bg-white p-8 shadow-sm">
        <p className="text-6xl font-black text-[#18a7a2]">404</p>
        <h1 className="mt-2 text-2xl font-black text-[#123d75]">Halaman tidak ditemukan</h1>
        <p className="mt-2 text-slate-500">Sepertinya Cak & Ning tersesat. Yuk kembali ke beranda.</p>
        <Link href="/" className="mt-6 inline-flex min-h-[52px] items-center justify-center rounded-2xl bg-[#18a7a2] px-8 font-black text-white">
          Ke Beranda
        </Link>
      </div>
    </main>
  )
}
