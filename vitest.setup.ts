import '@testing-library/jest-dom'
import { vi } from 'vitest'
import React from 'react'

vi.mock('next/navigation', () => ({
  usePathname: () => '/en',
  useRouter: () => ({ push: vi.fn(), replace: vi.fn(), refresh: vi.fn() }),
  useSearchParams: () => ({ get: vi.fn() }),
  notFound: vi.fn(),
  redirect: vi.fn(),
}))

vi.mock('next/link', () => ({
  default: ({ children, href, ...props }: { children: React.ReactNode; href: string; [key: string]: unknown }) => {
    return React.createElement('a', { href, ...props }, children)
  },
}))

Object.defineProperty(window, 'matchMedia', {
  writable: true,
  value: vi.fn().mockImplementation(query => ({
    matches: false,
    media: query,
    onchange: null,
    addListener: vi.fn(),
    removeListener: vi.fn(),
    addEventListener: vi.fn(),
    removeEventListener: vi.fn(),
    dispatchEvent: vi.fn(),
  })),
})

Object.defineProperty(window, 'localStorage', {
  writable: true,
  value: {
    getItem: vi.fn(),
    setItem: vi.fn(),
    removeItem: vi.fn(),
    clear: vi.fn(),
  },
})

vi.mock('@/lib/supabase/browser', () => ({
  createBrowserSupabaseClient: () => null,
  useBrowserReady: () => true,
}))

vi.mock('@/lib/supabase/server', () => ({
  createPublicSupabaseClient: () => null,
}))

vi.mock('@/lib/auth/admin', () => ({
  requireAdminApi: vi.fn(),
  getAdminSession: vi.fn(),
  verifyAdminAccessToken: vi.fn(),
}))

HTMLCanvasElement.prototype.getContext = vi.fn()