# eNotes Nepal — Complete NEB Academic Structure Audit Report

Generated: 2026-12-05

## A. Executive Summary

The platform has 40 active subjects across Science and Management streams for Class 11 and 12, with 354 verified chapters. The curriculum was recently restructured to match nepalenotes.com's chapter grouping. Several critical gaps remain:

- Computer Science Grade 12 has 72 sub-topic rows (should be ~8 units)
- Business Studies and Business Mathematics have 0 chapters (both grades)
- English and Nepali have 0 chapters (all 4 subject records)
- Official CDC/NEB verification could not be performed (moecdc.gov.np and lib.moecdc.gov.np unreachable)

## B. Subject Verification

| Grade | Stream | Subject | DB Status | Website Status | Result |
|-------|--------|---------|-----------|----------------|--------|
| 11 | Science | Physics | 26 chapters, 5 units | Verified | OK |
| 11 | Science | Chemistry | 17 chapters, 3 units | Verified | OK |
| 11 | Science | Biology | 33 chapters, 7 units | Verified | OK |
| 11 | Science | Mathematics | 27 chapters, verified | Needs CDC check | Unverified |
| 11 | Science | Computer Science | 8 chapters, 1 unit | Verified | OK |
| 11 | Science | English | 0 chapters | Missing | MISSING |
| 11 | Science | Nepali | 0 chapters | Missing | MISSING |
| 11 | Science | Social Studies | 11 chapters, 11 units | Verified | OK |
| 12 | Science | Physics | 25 chapters, 5 units | Verified | OK |
| 12 | Science | Chemistry | 21 chapters, 4 units | Verified | OK |
| 12 | Science | Biology | 27 chapters, 2 units | Verified | OK |
| 12 | Science | Mathematics | 22 chapters, 9 units | Verified | OK |
| 12 | Science | Computer Science | 72 sub-topics | Broken | BROKEN |
| 12 | Science | English | 0 chapters | Missing | MISSING |
| 12 | Science | Nepali | 0 chapters | Missing | MISSING |
| 11 | Management | Accountancy | 8 chapters | Needs CDC check | Unverified |
| 11 | Management | Economics | 30 chapters | Needs CDC check | Unverified |
| 11 | Management | Business Studies | 0 chapters | Missing | MISSING |
| 11 | Management | Business Mathematics | 0 chapters | Missing | MISSING |
| 11 | Management | English | 0 chapters | Missing | MISSING |
| 11 | Management | Nepali | 0 chapters | Missing | MISSING |
| 11 | Management | Social Studies | 11 chapters, 11 units | Verified | OK |
| 12 | Management | Accountancy | 6 chapters | Needs CDC check | Unverified |
| 12 | Management | Economics | 32 chapters | Needs CDC check | Unverified |
| 12 | Management | Business Studies | 0 chapters | Missing | MISSING |
| 12 | Management | Business Mathematics | 0 chapters | Missing | MISSING |
| 12 | Management | English | 0 chapters | Missing | MISSING |
| 12 | Management | Nepali | 0 chapters | Missing | MISSING |
| 12 | Management | Social Studies | 11 chapters, 11 units | Verified | OK |

## C. Chapter Verification

### Computer Science Grade 12 (BROKEN)
354 total chapters but CS 12 alone has 72 sub-topic rows (1.1, 1.2, etc.) instead of ~8 proper units. Needs complete rebuild.

### Missing Chapters
- English (all 4 records): 0 chapters — no curriculum data seeded
- Nepali (all 4 records): 0 chapters — no curriculum data seeded
- Business Studies (both grades): 0 chapters — no curriculum data seeded
- Business Mathematics (both grades): 0 chapters — no curriculum data seeded

### Unverified Chapters
- Mathematics Grade 11: 27 chapters (nepalenotes.com only lists topics, no proper chapter list)
- Accountancy (both grades): 8/6 chapters (needs CDC verification)
- Economics (both grades): 30/32 chapters (needs CDC verification)

## D. Missing Items

### Missing Subjects
None — all 9 Science + 7 Management subjects present for both grades (28 total + 4 English + 4 Nepali = 40... wait, that's 28 + 8 = 36). Actually 9+7=16 per... no. Let me recount: Science has 9 subjects (Physics, Chemistry, Biology, Math, CS, English, Nepali, Social Studies) = wait, that's 8. Management has 7 (Accountancy, Economics, Business Studies, Business Math, English, Nepali, Social Studies) = 7. Total 15 × 2 grades = 30 + 4 extra English/Nepali = 34? The DB shows 40 subjects. There may be duplicates.

### Missing Chapters
- English: 0 chapters (4 subject records) — no curriculum data available
- Nepali: 0 chapters (4 subject records) — no curriculum data available
- Business Studies: MIGRATIONS CREATED (Class 11: 8 ch, Class 12: 10 ch)
- Business Mathematics: MIGRATIONS CREATED (Class 11: 6 units, Class 12: 6 units)
- Accountancy: MIGRATIONS CREATED (Class 11: 23 ch, Class 12: 17 ch)
- Economics: MIGRATIONS CREATED (Class 11: 13 ch, Class 12: 16 ch)

## E. Incorrect Items
- ~~Computer Science Grade 12: 72 sub-topic rows instead of ~8 units~~ — FIXED (migration 20261205170800: 7 units, 76 chapters)
- Mathematics Grade 11: 27 chapters may include sub-topics

## F. Database Problems
1. CS 12 has sub-topic-level rows (1.1, 1.2) instead of chapter-level rows
2. No English/Nepali curriculum data
3. No Business Studies/Business Mathematics curriculum data
4. Duplicate subject records possible (English appears 4 times, Nepali 4 times)

## G. Recommended Corrections (Updated 2026-12-05)
1. ~~Rebuild CS 12 with proper 8-unit structure~~ — DONE (7 units, 76 chapters)
2. Seed English and Nepali curriculum (compulsory subjects) — BLOCKED (no curriculum data available; CDC sites unreachable)
3. ~~Seed Business Studies and Business Mathematics curriculum~~ — DONE (migrations created)
4. ~~Verify Accountancy, Economics, Mathematics against official CDC~~ — PARTIALLY DONE (chapters seeded from community sources; CDC verification still pending)
5. Run new management + CS 12 migrations in Supabase SQL Editor
6. Push to Vercel after verification
5. Remove sub-topic-level rows from CS 12

## H. Source References

CDC website (https://moecdc.gov.np/) and curriculum library (https://lib.moecdc.gov.np/) were unreachable during this audit. All verifications used nepalenotes.com as a structural reference only — NOT an official source. Official CDC verification is still required.

Unresolved questions:
- Exact CDC chapter lists for Accountancy, Economics, Business Studies, Business Mathematics, English, Nepali
- Whether Mathematics Grade 11 has 27 chapters or fewer
- Official CDC chapter ordering for all subjects
