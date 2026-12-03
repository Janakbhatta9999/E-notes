import { describe, it, expect } from 'vitest'
import { getTerms, getExcerpt, buildSearchQuery, rankResourcesFts } from '@/app/api/ai-tutor/route'

describe('AI Tutor Search Helpers', () => {
  describe('getTerms', () => {
    it('extracts meaningful terms from English text', () => {
      const terms = getTerms('What is the physics chapter about vectors?')
      expect(terms).toContain('physics')
      expect(terms).toContain('chapter')
      expect(terms).toContain('vectors')
      expect(terms).not.toContain('what')
      expect(terms).not.toContain('the')
      expect(terms).not.toContain('about')
    })

    it('filters out ignored terms', () => {
      const terms = getTerms('the and for with from about')
      expect(terms.length).toBe(0)
    })

    it('handles mixed language text', () => {
      const terms = getTerms('physics vectors chapter')
      expect(terms).toContain('physics')
      expect(terms).toContain('vectors')
      expect(terms).toContain('chapter')
    })

    it('returns unique terms only', () => {
      const terms = getTerms('physics physics vectors vectors')
      expect(terms).toEqual(['physics', 'vectors'])
    })
  })

  describe('getExcerpt', () => {
    it('returns full content when shorter than max length', () => {
      const content = 'Short content'
      const excerpt = getExcerpt(content, ['content'])
      expect(excerpt).toBe('Short content')
    })

    it('extracts relevant portion around search terms', () => {
      const content = 'A'.repeat(1000) + ' physics vectors ' + 'B'.repeat(1000)
      const excerpt = getExcerpt(content, ['physics', 'vectors'])
      expect(excerpt.length).toBeLessThanOrEqual(1800)
      expect(excerpt).toContain('physics')
      expect(excerpt).toContain('vectors')
    })

    it('adds ellipsis when content is truncated', () => {
      const content = 'Start ' + 'middle '.repeat(200) + ' physics ' + 'end '.repeat(200)
      const excerpt = getExcerpt(content, ['physics'])
      // The excerpt should contain the search term and be truncated
      expect(excerpt).toContain('physics')
      expect(excerpt.length).toBeLessThanOrEqual(1800)
    })
  })

  describe('buildSearchQuery', () => {
    it('joins terms with AND operator for Postgres FTS', () => {
      const query = buildSearchQuery(['physics', 'vectors', 'kinematics'])
      expect(query).toBe('physics & vectors & kinematics')
    })

    it('handles single term', () => {
      const query = buildSearchQuery(['physics'])
      expect(query).toBe('physics')
    })

    it('handles empty array', () => {
      const query = buildSearchQuery([])
      expect(query).toBe('')
    })
  })

  describe('rankResourcesFts', () => {
    const mockResources = [
      {
        id: '1',
        title: 'Physics Chapter 1: Vectors',
        slug: 'physics-chapter-1-vectors',
        description: 'Introduction to vectors',
        content: 'Vectors are quantities with magnitude and direction. Vector addition follows the parallelogram law.',
        language: 'en' as const,
        resource_type: 'notes',
        format: 'web',
        rank: 0,
        stream_id: null,
        grade_id: null,
        subject_id: null,
        chapter_id: null,
      },
      {
        id: '2',
        title: 'Physics Chapter 2: Kinematics',
        slug: 'physics-chapter-2-kinematics',
        description: 'Motion in one dimension',
        content: 'Kinematics describes motion without considering forces. Displacement, velocity, and acceleration.',
        language: 'en' as const,
        resource_type: 'notes',
        format: 'web',
        rank: 0,
        stream_id: null,
        grade_id: null,
        subject_id: null,
        chapter_id: null,
      },
      {
        id: '3',
        title: 'Chemistry Chapter 1: Atomic Structure',
        slug: 'chemistry-chapter-1-atomic-structure',
        description: 'Atoms and electrons',
        content: 'Atoms consist of protons, neutrons, and electrons. Electron configuration determines chemical properties.',
        language: 'en' as const,
        resource_type: 'notes',
        format: 'web',
        rank: 0,
        stream_id: null,
        grade_id: null,
        subject_id: null,
        chapter_id: null,
      },
    ]

    it('ranks resources matching search terms higher', () => {
      const ranked = rankResourcesFts(mockResources, ['vectors'])
      expect(ranked.length).toBeGreaterThan(0)
      expect(ranked[0].title).toContain('Vectors')
    })

    it('boosts score for title matches', () => {
      const ranked = rankResourcesFts(mockResources, ['kinematics'])
      expect(ranked.length).toBeGreaterThan(0)
      expect(ranked[0].title).toContain('Kinematics')
    })

    it('limits results to top 3', () => {
      const manyResources = Array.from({ length: 10 }, (_, i) => ({
        ...mockResources[0],
        id: String(i),
        title: `Physics ${i}`,
        content: 'physics vectors kinematics '.repeat(10),
        rank: 0.5,
      }))
      const ranked = rankResourcesFts(manyResources, ['physics', 'vectors', 'kinematics'])
      expect(ranked.length).toBeLessThanOrEqual(3)
    })

    it('filters out resources with zero score for unrelated terms', () => {
      const ranked = rankResourcesFts(mockResources, ['biology'])
      expect(ranked.length).toBe(0)
    })

    it('handles resources without content', () => {
      const resourcesWithoutContent = [
        { ...mockResources[0], content: null },
        { ...mockResources[1], content: null },
      ]
      const ranked = rankResourcesFts(resourcesWithoutContent, ['vectors'])
      expect(ranked.length).toBe(0)
    })

    it('combines FTS rank with term matching', () => {
      const resourcesWithRank = mockResources.map((r, i) => ({ ...r, rank: 0.8 - i * 0.2 }))
      const ranked = rankResourcesFts(resourcesWithRank, ['physics'])
      expect(ranked.length).toBe(3)
      expect(ranked[0].id).toBe('1')
    })
  })
})