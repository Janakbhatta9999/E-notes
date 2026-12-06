# eNotes Nepal — Implementation Checklist

## Phase 0 — Audit
- [x] Produce docs/AUDIT.md
- [ ] Owner reviews audit

## Phase 1 — Trust and hygiene
- [x] Empty-state handling ("coming soon")
- [x] Data-driven counters (partially — grade page already computes)
- [x] "Coming soon" badge on subjects with 0 resources (grade page)
- [x] noindex on empty chapter pages
- [x] AI tutor feature flag (default off)
- [x] Legal pages: /privacy, /terms, /copyright (linked in footer)
- [x] About page exists
- [x] Fix duplicated brand in title
- [x] Unique title + description on every route (partial)
- [x] Remove keywords meta tag
- [ ] Reduce repeated "Browse resources" CTAs
- [x] docs/CURRICULUM_TODO.md
- [x] curriculumEdition field displayed on subject page

## Phase 2 — Content system
- [ ] Move to Markdown/MDX with front matter
- [ ] Front matter schema with CI validation
- [x] Standard chapter note template (docs/NOTE_TEMPLATE.md)
- [x] KaTeX server-side rendering
- [ ] Auto-generated TOC
- [ ] SVG diagrams with alt text
- [ ] Previous/Next chapter links (already in chapter page)
- [ ] Print styles
- [ ] Grade 11 Physics: all 26 chapters

## Phase 3 — SEO
- [x] sitemap.xml (already existed, includes chapters)
- [x] robots.txt (already existed, blocks /api/)
- [x] Canonical URLs on every page
- [ ] Open Graph / Twitter cards
- [x] JSON-LD structured data
- [x] hreflang (once /ne exists)
- [x] One <h1> per page
- [ ] Internal links (breadcrumbs, prev/next)
- [x] noindex for empty chapters
- [ ] All primary content in initial HTML

## Phase 4 — Performance & Accessibility
- [ ] Lighthouse >= 90 mobile
- [ ] Static generation / ISR
- [ ] next/image, SVG diagrams
- [ ] Self-hosted fonts
- [ ] Code-split, bundle size report
- [ ] Cache headers
- [ ] Skip-to-content, visible focus
- [ ] Keyboard operable
- [ ] Colour contrast >= 4.5:1
- [x] Meaningful link text
- [ ] aria-live loading states
- [ ] No duplicate landmarks
- [ ] lang on html

## Phase 5 — AI tutor
- [ ] Retrieval from published notes only
- [ ] Honest answers when no content
- [ ] Citations with links
- [ ] Rate limiting
- [ ] Server-side API key
- [ ] Prompt injection resistant
- [ ] Daily budget cap
- [ ] No personal data logging
- [ ] Privacy notice
- [ ] Nepali + English questions
- [ ] Evaluation test set
- [ ] Streaming, error states

## Phase 6 — Nepali i18n
- [ ] /ne route
- [ ] Message catalogue
- [x] Language toggle
- [ ] Devanagari font subsetting
- [ ] Native speaker review
- [ ] hreflang pairs

## Phase 7 — Past papers & legal
- [ ] No hosted third-party PDFs
- [ ] Link checker in CI
- [ ] Official sources
- [ ] Past paper pages with metadata
- [ ] Attribution for open-licensed
- [ ] Takedown request path

## Phase 8 — Search, analytics, reliability
- [ ] Search improvements
- [ ] Filters verified
- [x] Empty-results state
- [ ] Privacy-friendly analytics
- [x] Custom 404/error pages
- [x] Security headers
- [x] Sentry error reporting integrated
- [ ] Backups
- [x] Dependabot/Renovate
- [ ] Unit tests
- [ ] E2E tests
- [ ] CI pipeline
- [x] PR template

## Definition of done
- [ ] docs/AUDIT.md
- [ ] No empty page looks populated
- [ ] Unique title, description, canonical, OG
- [ ] sitemap.xml, robots.txt, JSON-LD
- [ ] Privacy, Terms, Copyright live
- [ ] Curriculum edition recorded
- [ ] Note schema validated in CI
- [ ] KaTeX renders
- [ ] Grade 11 Physics: 26 chapters
- [ ] Lighthouse >= 90
- [ ] WCAG 2.2 AA
- [ ] AI tutor hardened
- [ ] /ne interface
- [ ] Link checker, analytics, monitoring, CI
- [x] README updated
