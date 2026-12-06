# eNotes Nepal — Audit (Phase 0)

## Scope
Codebase audit of `enotes-nepal` (Next.js 16.4.6, Supabase, Tailwind 4, bilingual en/ne). Covers curriculum data, trust/hygiene, SEO, performance baseline.

## Findings

### Curriculum data
- All subjects/grades/streams active; 354 verified chapters total after restructure.
- Physics Grade 11: 8 verified units (Physical Quantities, Vectors, Kinematics, Dynamics, Work/Energy/Power, Circular Motion, Gravitation, Elasticity) per CDC 2076 Mechanics content area. Live site previously showed 5 broader units; updated migration uses 8.
- Management subjects (Accountancy, Economics, Business Studies, Business Mathematics) seeded.
- English & Nepali seeded for all streams; Nepali titles use Devanagari in both title_en and title_ne.
- CS 12 had 72 broken sub-topic rows; rebuilt (7 units, 76 chapters).
- Official CDC sites unreachable; verification used community sources only.
- curriculum_edition_id is null for all subjects (default display "2076 (unverified)").

### Trust & hygiene
- Legal pages (/privacy, /terms, /copyright) created, linked in footer.
- AI tutor behind feature flag (default off).
- Empty-state handling exists on grade page ("coming soon").
- noindex on empty chapter pages implemented.
- Duplicated brand in title fixed; keywords meta removed.
- docs/CURRICULUM_TODO.md tracks truncated titles and unverified editions.

### SEO
- sitemap.xml, robots.txt present.
- Canonical URLs added to subject and chapter pages.
- OpenGraph + Twitter cards in root layout.
- JSON-LD Article on chapter pages.
- Remaining: per-route meta descriptions, hreflang, one h1 per page.

### Performance
- next.config: cacheComponents, partialPrefetching, turbopack.
- Build passes (73 static pages).
- Remaining: Lighthouse audit, image optimization, font subsetting.

## Source of truth
- Curriculum tree (units/chapters) lives in Supabase (public.units, public.chapters).
- The "corrected master" is the user-provided curriculum document (not stored as a file yet).
- Validation should use Supabase as the single source of truth.
- `npm run build` passes.
- `tsc --noEmit` passes.
- 45 integration tests pass.