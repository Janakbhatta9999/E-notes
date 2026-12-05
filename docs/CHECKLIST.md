# eNotes Nepal — Implementation Checklist

Based on: eNotes Nepal Complete Instructions for the Coding Agent

## Phase 0 — Audit (read-only)
- [ ] Produce docs/AUDIT.md with stack, versions, data model, rendering, env vars, Lighthouse, accessibility, dead links, deps, tests
- [ ] Owner reviews audit before proceeding

## Phase 1 — Trust and hygiene
- [ ] Empty-state handling ("coming soon" for 0 resources)
- [ ] Data-driven counters (not hard-coded)
- [ ] "Coming soon" badge on subjects with 0 resources
- [ ] noindex on empty chapter pages
- [ ] AI tutor feature flag (default off)
- [ ] Legal pages: /privacy, /terms, /copyright (linked in footer)
- [ ] About page (who runs, how notes written, curriculum edition)
- [ ] Fix duplicated brand in title (template %s | eNotes Nepal)
- [ ] Unique title + description on every route
- [ ] Remove keywords meta tag
- [ ] Reduce repeated "Browse resources" CTAs
- [ ] docs/CURRICULUM_TODO.md (truncated titles, unverified editions)
- [ ] curriculumEdition field on subjects

## Phase 2 — Content system and note template
- [ ] Content storage: Markdown/MDX with front matter
- [ ] Front matter schema with CI validation (zod)
- [ ] Standard chapter note template (docs/NOTE_TEMPLATE.md)
- [ ] KaTeX server-side rendering for math
- [ ] Auto-generated TOC from headings
- [ ] SVG diagrams with alt text
- [ ] Previous/Next chapter links
- [ ] Print styles
- [ ] Grade 11 Physics: all 26 chapters written and reviewed

## Phase 3 — SEO and discoverability
- [ ] sitemap.xml from content
- [ ] robots.txt (allow crawling, point to sitemap, block /api/)
- [ ] Canonical URLs on every page
- [ ] Open Graph / Twitter cards with share images
- [ ] JSON-LD: BreadcrumbList, LearningResource, WebSite with SearchAction
- [ ] hreflang (once /ne exists)
- [ ] One <h1> per page, ordered headings
- [ ] Internal links: breadcrumbs, prev/next, related chapters
- [ ] noindex for empty chapters and search results
- [ ] All primary content in initial HTML (SSR/SSG)

## Phase 4 — Performance, accessibility, offline
- [ ] LCP < 2.5s, CLS < 0.1, INP < 200ms on mobile
- [ ] Static generation or ISR for content pages
- [ ] next/image with proper sizes, SVG for diagrams
- [ ] Self-hosted subset fonts with font-display: swap
- [ ] Code-split, minimal client JS, bundle size report
- [ ] Cache headers for static assets
- [ ] Skip-to-content link, visible focus, landmark roles
- [ ] Keyboard-operable navigation, toggle, search, chat
- [ ] Colour contrast >= 4.5:1
- [ ] Meaningful link text (not "Read →" alone)
- [ ] Loading states with aria-live
- [ ] No duplicate landmarks from desktop/mobile nav
- [ ] lang on <html> matching page language
- [ ] (Optional) PWA: service worker, save for offline

## Phase 5 — AI tutor hardening
- [ ] Retrieval from published notes only, chunked by heading
- [ ] Honest answers when no relevant content found
- [ ] Citations with links to notes
- [ ] Rate limiting per IP/session, message length caps
- [ ] Server-side API key only
- [ ] Prompt-injection resistant
- [ ] Daily budget cap with alarm and fallback
- [ ] No personal data logging
- [ ] Privacy notice above chat box
- [ ] Accept Nepali and English questions
- [ ] Evaluation test set (30-50 Q/A pairs + injection cases)
- [ ] Streaming responses, error states, keyboard accessible

## Phase 6 — Nepali language (i18n)
- [ ] /ne route with framework i18n routing
- [ ] Message catalogue (JSON), no hard-coded strings
- [ ] Language toggle preserves page, falls back gracefully
- [ ] Devanagari font with subsetting
- [ ] Native speaker review of translations [HUMAN]
- [ ] hreflang pairs and translated metadata

## Phase 7 — Past papers, model questions, legal
- [ ] No hosted third-party PDFs without permission
- [ ] Link checker in CI (weekly)
- [ ] Prefer official sources (NEB, CDC) [HUMAN]
- [ ] Past paper pages: year (BS/AD), subject code, stream/grade, source
- [ ] Attribution for open-licensed material (CC BY)
- [ ] Takedown request path (copyright page + contact form)

## Phase 8 — Search, analytics, reliability, quality
- [ ] Search: titles, chapters, headings, keywords, typo tolerance, Nepali
- [ ] Filters: stream, grade, subject, type, language (verify + URL reflect)
- [ ] Empty-results state with suggestions
- [ ] Privacy-friendly analytics (Vercel/Plausible)
- [ ] Track: top pages, search queries, zero-result searches, tutor usage, outbound clicks
- [ ] Custom 404 and error pages
- [ ] Security headers: CSP, X-Content-Type-Options, Referrer-Policy, Permissions-Policy, HSTS
- [ ] Uptime check and error monitoring
- [ ] Backups of content and database
- [ ] Dependabot/Renovate
- [ ] Unit tests: data validation, slug generation, counters
- [ ] E2E tests: home→grade→subject→chapter→note, search, language switch, report issue, empty states
- [ ] CI pipeline: lint, type-check, tests, build, schema validation, link check, Lighthouse CI
- [ ] PR template with checklist

## Definition of done (final)
- [ ] docs/AUDIT.md written and reviewed
- [ ] No empty page looks populated; counters data-driven
- [ ] Unique title, description, canonical, OG on every page
- [ ] sitemap.xml, robots.txt, JSON-LD validated
- [ ] Privacy, Terms, Copyright live and linked
- [ ] Curriculum edition recorded per subject, verified by owner
- [ ] Note schema validated in CI; template documented
- [ ] KaTeX renders; TOC and prev/next work
- [ ] Grade 11 Physics: all 26 chapters written, reviewed, published
- [ ] Lighthouse mobile >= 90 all four categories on key pages
- [ ] WCAG 2.2 AA passes on key pages
- [ ] AI tutor: grounded, cited, rate limited, evaluated, documented
- [ ] /ne interface live with hreflang
- [ ] Link checker, analytics, monitoring, CI running
- [ ] README updated: setup, scripts, content workflow, how to add a note

## Questions for the owner (ask before doing related work)
- Which curriculum edition applies to Grade 11 and 12 for each subject? (CDC PDFs)
- Correct official titles for truncated chapters (start with Physics G11 "Solid")?
- Where should content live (database, files, CMS)?
- Who writes and who reviews notes? Named reviewer?
- Which AI provider/model and monthly budget cap?
- Approved sources for past papers and model questions?
- Domain name planned?
- Who reviews Nepali translations?
- Contact email and privacy contact for legal pages?
- Monetisation planned (donations, sponsors, ads)?
