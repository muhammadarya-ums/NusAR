import type { Metadata, Viewport } from 'next'
import './globals.css'
import { UserProvider } from './context/UserContext'
import AppServices from '@/components/system/AppServices'

export const metadata: Metadata = {
  title: 'NusAR | Explore, Learn, Imagine',
  description: 'An immersive AR/VR learning experience for curious explorers.',
  icons: {
    icon: '/icon.png',
    apple: '/icon.png',
  },
  openGraph: {
    title: 'NusAR | Explore, Learn, Imagine',
    description: 'An immersive AR/VR learning experience for curious explorers.',
    url: 'https://nusar.vercel.app',
    siteName: 'NusAR',
    images: [
      {
        url: 'https://nusar.vercel.app/icon.png',
        width: 1200,
        height: 630,
        alt: 'NusAR Logo',
      },
    ],
    locale: 'id_ID',
    type: 'website',
  },
  twitter: {
    card: 'summary_large_image',
    title: 'NusAR | Explore, Learn, Imagine',
    description: 'An immersive AR/VR learning experience for curious explorers.',
    images: ['https://nusar.vercel.app/icon.png'],
  },
}

export const viewport: Viewport = {
  colorScheme: 'light',
  themeColor: '#fffdfa',
}

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode
}>) {
  return (
    <html lang="id">
      <body className="antialiased">
        <UserProvider>
          {children}
        </UserProvider>
        <AppServices />
      </body>
    </html>
  )
}