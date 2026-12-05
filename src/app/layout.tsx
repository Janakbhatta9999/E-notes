import type { Metadata } from 'next'
import { Inter, Noto_Sans_Devanagari } from 'next/font/google'
import { siteConfig } from '@/config/site'
import './globals.css'

const inter = Inter({
  subsets: ['latin'],
  variable: '--font-inter',
  display: 'swap',
})

const notoDevanagari = Noto_Sans_Devanagari({
  subsets: ['devanagari'],
  weight: ['400', '500', '600', '700'],
  variable: '--font-devanagari',
  display: 'swap',
})

export const metadata: Metadata = {
  metadataBase: new URL(process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000"),
  title: {
    template: `%s | ${siteConfig.name}`,
    default: `Free NEB Grade 11 & 12 Notes, Past Papers | ${siteConfig.name}`,
  },
  description:
    'Free notes, past papers and model questions for Nepal NEB Grade 11 and 12 Science and Management students.',
  openGraph: {
    type: "website",
    siteName: siteConfig.name,
    title: `Free NEB Grade 11 & 12 Notes, Past Papers | ${siteConfig.name}`,
    description:
      'Free notes, past papers and model questions for Nepal NEB Grade 11 and 12 Science and Management students.',
  },
  twitter: {
    card: "summary_large_image",
    title: `Free NEB Grade 11 & 12 Notes, Past Papers | ${siteConfig.name}`,
    description:
      'Free notes, past papers and model questions for Nepal NEB Grade 11 and 12 Science and Management students.',
  },
}

const themeInitScript = `
(function() {
  try {
    var theme = localStorage.getItem('enotes-theme');
    var prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
    var isDark = theme === 'dark' || ((theme === 'system' || !theme) && false);
    if (theme === 'dark' || (theme === 'system' && prefersDark)) {
      document.documentElement.classList.add('dark');
    } else {
      document.documentElement.classList.remove('dark');
    }
    var textSize = localStorage.getItem('enotes-text-size');
    if (textSize === 'large') {
      document.documentElement.setAttribute('data-text-size', 'large');
    }
  } catch (e) {}
})();
`;

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html
      lang="en"
      data-scroll-behavior="smooth"
      suppressHydrationWarning
      className={`${inter.variable} ${notoDevanagari.variable}`}
    >
      <head>
        <script dangerouslySetInnerHTML={{ __html: themeInitScript }} />
      </head>
      <body className="flex flex-col min-h-screen">
        <a href="#main" className="sr-only focus:not-sr-only focus:absolute focus:top-2 focus:left-2 focus:z-50 focus:bg-white focus:px-3 focus:py-2 focus:rounded">
          Skip to content
        </a>
        {children}
      </body>
    </html>
  )
}