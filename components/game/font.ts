import localFont from 'next/font/local'

/**
 * Baloo 2 (SIL Open Font License) dibundel lokal agar build & APK tidak
 * bergantung pada jaringan. Hanya dipakai di layar permainan.
 */
export const gameFont = localFont({
  src: './fonts/baloo2-latin.woff2',
  weight: '500 800',
  variable: '--font-game',
  display: 'swap',
  fallback: ['Arial Rounded MT Bold', 'Arial', 'sans-serif'],
})
