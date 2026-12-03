import { describe, it, expect } from 'vitest'
import { validateResourcePayload, slugify } from '@/lib/validation/resource'
import type { ResourceRow } from '@/lib/supabase/database.types'

const createValidPayload = (overrides: Partial<Record<string, unknown>> = {}) => ({
  title: 'Test Resource',
  slug: 'test-resource',
  description: 'Test description',
  language: 'en' as ResourceRow['language'],
  resource_type: 'notes' as ResourceRow['resource_type'],
  format: 'web' as ResourceRow['format'],
  stream_id: null,
  grade_id: null,
  subject_id: null,
  chapter_id: null,
  content: 'Test content for web notes',
  storage_path: null,
  external_url: null,
  file_size_bytes: null,
  exam_year: null,
  source_name: null,
  source_url: null,
  rights_status: 'original' as ResourceRow['rights_status'],
  status: 'draft' as ResourceRow['status'],
  ...overrides,
})

describe('validateResourcePayload', () => {
  it('validates a correct web resource payload', () => {
    const payload = createValidPayload()
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(true)
    if (result.ok) {
      expect(result.data.title).toBe('Test Resource')
      expect(result.data.format).toBe('web')
      expect(result.data.content).toBe('Test content for web notes')
    }
  })

  it('validates a correct PDF resource payload with storage_path', () => {
    const payload = createValidPayload({
      format: 'pdf',
      storage_path: 'uploads/test.pdf',
      content: null,
    })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(true)
    if (result.ok) {
      expect(result.data.format).toBe('pdf')
      expect(result.data.storage_path).toBe('uploads/test.pdf')
      expect(result.data.content).toBeNull()
    }
  })

  it('rejects web resource without content', () => {
    const payload = createValidPayload({ content: '' })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Web notes must include non-empty note content')
    }
  })

  it('rejects PDF resource without storage_path or external_url', () => {
    const payload = createValidPayload({
      format: 'pdf',
      storage_path: null,
      external_url: null,
      content: null,
    })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('PDF resources require either an uploaded PDF file OR an external PDF URL')
    }
  })

  it('rejects PDF resource with both storage_path and external_url', () => {
    const payload = createValidPayload({
      format: 'pdf',
      storage_path: 'uploads/test.pdf',
      external_url: 'https://example.com/test.pdf',
      content: null,
    })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('PDF resources require either an uploaded PDF file OR an external PDF URL (not both)')
    }
  })

  it('rejects published resource with needs_review rights status', () => {
    const payload = createValidPayload({
      status: 'published',
      rights_status: 'needs_review',
    })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Verify rights status before publishing')
    }
  })

  it('rejects invalid language', () => {
    const payload = createValidPayload({ language: 'fr' as ResourceRow['language'] })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Language must be English (en) or Nepali (ne)')
    }
  })

  it('rejects invalid resource_type', () => {
    const payload = createValidPayload({ resource_type: 'invalid' as ResourceRow['resource_type'] })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Invalid resource type')
    }
  })

  it('rejects invalid format', () => {
    const payload = createValidPayload({ format: 'doc' as ResourceRow['format'] })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Format must be Web notes or PDF')
    }
  })

  it('rejects invalid rights_status', () => {
    const payload = createValidPayload({ rights_status: 'invalid' as ResourceRow['rights_status'] })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Invalid rights status')
    }
  })

  it('rejects invalid status', () => {
    const payload = createValidPayload({ status: 'invalid' as ResourceRow['status'] })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Invalid publication status')
    }
  })

  it('rejects title too short', () => {
    const payload = createValidPayload({ title: 'A' })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Title must be between 2 and 200 characters')
    }
  })

  it('rejects title too long', () => {
    const payload = createValidPayload({ title: 'A'.repeat(201) })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Title must be between 2 and 200 characters')
    }
  })

  it('rejects invalid exam year', () => {
    const payload = createValidPayload({ exam_year: 1900 })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Exam year must be a whole number between 1950 and 2200')
    }
  })

  it('rejects invalid source URL', () => {
    const payload = createValidPayload({ source_url: 'not-a-url' })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(false)
    if (!result.ok) {
      expect(result.error).toContain('Source URL must start with http:// or https://')
    }
  })

  it('generates slug from title when slug not provided', () => {
    const payload = createValidPayload({ slug: '', title: 'My Test Resource' })
    const result = validateResourcePayload(payload)
    expect(result.ok).toBe(true)
    if (result.ok) {
      expect(result.data.slug).toBe('my-test-resource')
    }
  })
})

describe('slugify', () => {
  it('converts title to lowercase slug', () => {
    expect(slugify('Hello World')).toBe('hello-world')
  })

  it('removes special characters', () => {
    expect(slugify('Test@#$%^&*()Resource')).toBe('test-resource')
  })

  it('handles multiple spaces', () => {
    expect(slugify('Test   Resource')).toBe('test-resource')
  })

  it('trims leading/trailing hyphens', () => {
    expect(slugify('---test---')).toBe('test')
  })

  it('truncates to 96 characters', () => {
    const long = 'a'.repeat(100)
    expect(slugify(long).length).toBe(96)
  })

  it('handles Nepali characters by removing them', () => {
    expect(slugify('परीक्षा')).toBe('')
  })
})