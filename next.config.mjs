/** @type {import('next').NextConfig} */
const nextConfig = {
  // Ekspor statis ke folder `out/` — dipakai Capacitor sebagai webDir aplikasi Android.
  output: 'export',
  images: {
    unoptimized: true,
  },
  // Jangan membuat AGENTS.md/CLAUDE.md otomatis saat `next dev`.
  agentRules: false,
  devIndicators: false,
  allowedDevOrigins: ['172.20.10.5'],
}

export default nextConfig
