import { describe, it, expect, vi, beforeEach } from 'vitest'

vi.mock('next/cache', () => ({ revalidateTag: vi.fn() }))

vi.mock('@/lib/auth/admin', () => ({
  requireAdminApi: vi.fn(),
  getAdminSession: vi.fn(),
  verifyAdminAccessToken: vi.fn(),
}))

vi.mock('@/lib/supabase/admin', () => ({
  createAdminScopedSupabaseClient: vi.fn(() => ({
    from: vi.fn(() => ({
      select: vi.fn(() => ({
        eq: vi.fn(() => ({
          maybeSingle: vi.fn(() => Promise.resolve({ data: { user_id: 'admin-user-id', role: 'admin' }, error: null })),
        })),
      })),
      update: vi.fn(() => ({
        eq: vi.fn(() => Promise.resolve({ error: null })),
      })),
      delete: vi.fn(() => ({
        eq: vi.fn(() => Promise.resolve({ error: null })),
      })),
      insert: vi.fn(() => ({
        select: vi.fn(() => ({
          single: vi.fn(() => Promise.resolve({ data: { id: 'new-resource-id' }, error: null })),
        })),
      })),
      storage: {
        from: vi.fn(() => ({
          upload: vi.fn(() => Promise.resolve({ error: null })),
          remove: vi.fn(() => Promise.resolve({ error: null })),
        })),
      },
    })),
    auth: {
      getUser: vi.fn(() => Promise.resolve({
        data: { user: { id: 'admin-user-id', email: 'admin@test.com' } },
        error: null,
      })),
    },
  })),
  createServiceRoleSupabaseClient: vi.fn(() => null),
  getSupabasePublicConfig: vi.fn(() => ({ url: 'https://test.supabase.co', publishableKey: 'test-key' })),
}))

function createMockSupabase(resourceData: unknown) {
  return {
    from: vi.fn(() => ({
      select: vi.fn(() => ({
        eq: vi.fn(() => ({
          maybeSingle: vi.fn(() => Promise.resolve({
            data: resourceData,
            error: null,
          })),
        })),
      })),
      update: vi.fn(() => ({
        eq: vi.fn(() => Promise.resolve({ error: null })),
      })),
      delete: vi.fn(() => ({
        eq: vi.fn(() => Promise.resolve({ error: null })),
      })),
      storage: {
        from: vi.fn(() => ({
          remove: vi.fn(() => Promise.resolve({ error: null })),
        })),
      },
    })),
    storage: {
      from: vi.fn(() => ({
        remove: vi.fn(() => Promise.resolve({ error: null })),
      })),
    },
  }
}

describe('Admin Resource API - Publish/Unpublish Flow', () => {
  let mockRequireAdminApi: ReturnType<typeof vi.fn<() => Promise<unknown>>>

  beforeEach(async () => {
    vi.clearAllMocks()
    const { requireAdminApi } = await import('@/lib/auth/admin')
    mockRequireAdminApi = requireAdminApi as unknown as typeof mockRequireAdminApi

    mockRequireAdminApi.mockResolvedValue({
      ok: true,
      supabase: createMockSupabase({
        id: 'resource-1',
        title: 'Test Resource',
        slug: 'test-resource',
        status: 'draft',
        rights_status: 'original',
        storage_path: null,
        published_at: null,
      }),
    })
  })

  it('should publish a draft resource with valid rights_status', async () => {
    const { PATCH } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ quickStatus: 'published' }),
    })
    const response = await PATCH(request, { params: Promise.resolve({ id: 'resource-1' }) })
    const data = await response.json()
    expect(response.status).toBe(200)
    expect(data.ok).toBe(true)
  })

  it('should not publish a resource with needs_review rights_status', async () => {
    mockRequireAdminApi.mockResolvedValue({
      ok: true,
      supabase: createMockSupabase({
        id: 'resource-1',
        title: 'Test Resource',
        slug: 'test-resource',
        status: 'draft',
        rights_status: 'needs_review',
        storage_path: null,
        published_at: null,
      }),
    })

    const { PATCH } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ quickStatus: 'published' }),
    })
    const response = await PATCH(request, { params: Promise.resolve({ id: 'resource-1' }) })
    const data = await response.json()
    expect(response.status).toBe(400)
    expect(data.error).toContain('Open the resource editor to verify rights status before publishing')
  })

  it('should unpublish a published resource', async () => {
    mockRequireAdminApi.mockResolvedValue({
      ok: true,
      supabase: createMockSupabase({
        id: 'resource-1',
        title: 'Test Resource',
        slug: 'test-resource',
        status: 'published',
        rights_status: 'original',
        storage_path: null,
        published_at: '2024-01-01T00:00:00Z',
      }),
    })

    const { PATCH } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ quickStatus: 'draft' }),
    })
    const response = await PATCH(request, { params: Promise.resolve({ id: 'resource-1' }) })
    const data = await response.json()
    expect(response.status).toBe(200)
    expect(data.ok).toBe(true)
  })

  it('should archive a resource', async () => {
    mockRequireAdminApi.mockResolvedValue({
      ok: true,
      supabase: createMockSupabase({
        id: 'resource-1',
        title: 'Test Resource',
        slug: 'test-resource',
        status: 'published',
        rights_status: 'original',
        storage_path: null,
        published_at: '2024-01-01T00:00:00Z',
      }),
    })

    const { PATCH } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ quickStatus: 'archived' }),
    })
    const response = await PATCH(request, { params: Promise.resolve({ id: 'resource-1' }) })
    const data = await response.json()
    expect(response.status).toBe(200)
    expect(data.ok).toBe(true)
  })

  it('should delete a resource and its storage files', async () => {
    mockRequireAdminApi.mockResolvedValue({
      ok: true,
      supabase: createMockSupabase({
        id: 'resource-1',
        storage_path: 'uploads/test.pdf',
      }),
    })

    const { DELETE } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', { method: 'DELETE' })
    const response = await DELETE(request, { params: Promise.resolve({ id: 'resource-1' }) })
    const data = await response.json()
    expect(response.status).toBe(200)
    expect(data.ok).toBe(true)
  })

  it('should return 401 when not authenticated', async () => {
    mockRequireAdminApi.mockResolvedValue({
      ok: false,
      response: new Response(JSON.stringify({ error: 'Admin authentication required.' }), { status: 401 }),
    })

    const { PATCH } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ quickStatus: 'published' }),
    })
    const response = await PATCH(request, { params: Promise.resolve({ id: 'resource-1' }) })
    expect(response.status).toBe(401)
  })

  it('should return 404 when resource not found', async () => {
    mockRequireAdminApi.mockResolvedValue({
      ok: true,
      supabase: createMockSupabase(null),
    })

    const { PATCH } = await import('@/app/api/admin/resources/[id]/route')
    const request = new Request('http://localhost:3000/api/admin/resources/resource-1', {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ quickStatus: 'published' }),
    })
    const response = await PATCH(request, { params: Promise.resolve({ id: 'resource-1' }) })
    expect(response.status).toBe(404)
  })
})
