# Curriculum seed-data report

## Result

The catalogue migration is non-destructive: it inserts a requested subject only when that stream/grade/slug does not already exist, and candidate inserts use `ON CONFLICT DO NOTHING`. Existing subjects, chapters, and resource links are not replaced.

Counts below describe the expected state after applying all migrations in filename order. This workspace change does not update the live Supabase database.

| Record group | Expected from this seed | Verification / visibility |
| --- | ---: | --- |
| Science and Management streams | 0 new; 2 already present | Existing records retained |
| Grades 11 and 12 | 0 new; 2 already present | Existing records retained |
| Grade/stream-specific subjects | 18 after Computer Science is added | Catalogue entries; existing matches are skipped |
| User-supplied topic candidates | 589 | 144 verified; 10 remain pending; 435 rejected as non-headings |
| Verified units from official sources | 115 | Existing 83 Science/Business Studies units plus 32 Management units |
| Verified chapters from official sources | 231 | Existing 122 chapters plus 109 Management chapters |
| Curriculum sources | 7 | CDC sources include the three subject-specific Management curricula; the supplied Physics URL remains unavailable |

The initial read-only database check found 2 streams, 2 grades, 0 subjects, 0 chapters, and 0 resources. The initial seed added 151 candidates. Follow-up migrations replaced only the 23 original pending Grade 11 Physics candidates with 26 and the 17 original pending Grade 12 Physics candidates with 25. Later expansions brought the catalogue to 589 total candidates. The CDC verification migration records source evidence, promotes directly supported headings, and leaves genuine unresolved title mismatches pending. Lower-level syllabus details and unsupported proposed headings are rejected as candidates rather than kept in the public pending queue.

Migration [`20261127180000_public_provisional_curriculum.sql`](../supabase/migrations/20261127180000_public_provisional_curriculum.sql) allows the public app to read only pending candidate titles and unit labels. The app displays them separately as provisional, non-clickable entries; verification notes and other review details remain private. Apply all migrations in filename order for these entries to appear.

## Candidate verification by subject and grade

| Stream | Grade | Subject | Total candidates | Verified | Pending | Rejected |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| Science | 11 | Physics | 26 | 24 | 2 | 0 |
| Science | 12 | Physics | 25 | 19 | 6 | 0 |
| Science | 11 | Chemistry | 119 | 17 | 0 | 102 |
| Science | 12 | Chemistry | 151 | 21 | 0 | 130 |
| Science | 11 | Biology | 43 | 10 | 0 | 33 |
| Science | 12 | Biology | 37 | 9 | 1 | 27 |
| Science | 11 | Mathematics | 6 | 6 | 0 | 0 |
| Science | 12 | Mathematics | 6 | 6 | 0 | 0 |
| Science | 11 | Computer Science | 37 | 7 | 1 | 29 |
| Science | 12 | Computer Science | 79 | 7 | 0 | 72 |
| Management | 11 | Business Studies | 8 | 8 | 0 | 0 |
| Management | 12 | Business Studies | 10 | 10 | 0 | 0 |
| Management | 11 | Accountancy | 8 | 0 | 0 | 8 |
| Management | 12 | Accountancy | 6 | 0 | 0 | 6 |
| Management | 11 | Economics | 10 | 0 | 0 | 10 |
| Management | 12 | Economics | 8 | 0 | 0 | 8 |
| Management | 11 | Business Mathematics | 5 | 0 | 0 | 5 |
| Management | 12 | Business Mathematics | 5 | 0 | 0 | 5 |
| **Total** |  |  | **589** | **144** | **10** | **435** |

Verification uses each subject's CDC Scope and Sequence, not mere appearance elsewhere in a PDF. Physics has 43 supported chapter headings and 8 candidates whose wording is not a standalone scope heading. The Grade 12 Biology candidate “Development biology” remains pending because CDC says “Developmental Biology.” Computer Science candidate 2 in Grade 11 remains pending because the source itself says “Number system and conservation Boolean Logic,” not “Conversion.”

The 38 Chemistry candidate headings were reclassified from unit candidates to chapter candidates and linked to their already-imported official chapters. The 12 Mathematics topic groups were verified as official units. Biology has 19 verified unit headings; its detailed syllabus content is retained in candidate review but rejected from chapter-candidate status. Computer Science has 14 verified units; its detailed subdivisions are rejected from chapter-candidate status. The 18 Business Studies titles are CDC “Content Area” headings, so they were reclassified as units; no Business Studies chapter titles were promoted.

The original generic Accountancy, Economics, and Business Mathematics candidates remain rejected because those proposed titles were not established by their sources. The new verified Management catalogue uses the subject-specific CDC scope-and-sequence headings instead. Lower-level syllabus elaborations are not promoted as standalone chapters.

## Management public catalogue

Management subjects are retained in the public catalogue. The old unsupported Accountancy, Economics, and Business Mathematics candidates remain rejected and hidden from the provisional list; their verified unit and chapter rows are seeded separately from subject-specific CDC scope-and-sequence sources.

The remaining-candidates migration records the official CDC source used for each review. The reduction migration removes unsupported or lower-level entries from pending status without deleting them. Migration [`20261201180000_verify_management_curriculum.sql`](../supabase/migrations/20261201180000_verify_management_curriculum.sql) then adds verified subject-specific headings:

- Chemistry detailed topics are reviewed against Part 4 and rejected from chapter-candidate status.
- Biology and Computer Science detailed subdivisions are reviewed against Part 3 and rejected from chapter-candidate status.
- Unsupported Physics wording remains pending against Part 2.
- Accountancy units and chapters are verified against Part 1, CDC Digital Library record 9694, pages 56-74.
- Economics units and chapters are verified against Part 3, CDC Digital Library record 9721, pages 66-81.
- Business Mathematics units and chapters are verified against Part 4, CDC Digital Library record 9740, pages 55-61.

## Chemistry syllabus expansion

The user supplied detailed Grade 11 and 12 Chemistry syllabus text. Migration [`20261126171500_expand_chemistry_candidates.sql`](../supabase/migrations/20261126171500_expand_chemistry_candidates.sql) replaces the old condensed Chemistry unit candidates with:

| Grade | Seeded unit candidates (now mapped to chapters) | Detailed chapter candidates rejected |
| ---: | ---: | ---: |
| 11 | 17 | 102 |
| 12 | 21 | 130 |

The nested topics in the syllabus are recorded as chapter candidates under their unit headings. The 38 official chapter headings are verified separately; the detailed topics are rejected from chapter-candidate status and are not published as verified chapters.

## Biology syllabus expansion

The user supplied detailed Grade 11 and 12 Biology syllabus text. Migration [`20261126172000_expand_biology_candidates.sql`](../supabase/migrations/20261126172000_expand_biology_candidates.sql) replaces the old broad topic-group candidates with:

| Grade | Seeded unit candidates | Detailed chapter candidates rejected |
| ---: | ---: | ---: |
| 11 | 10 | 33 |
| 12 | 10 | 27 |

After applying both subject-expansion migrations, the catalogue contains 589 total candidates. Biology's directly supported unit headings are verified by the CDC review migration; detailed syllabus content is rejected from standalone chapter-candidate status.

## Computer Science syllabus

The user supplied Grade 11 and 12 Computer Science content and chose to add Computer Science to the Science stream. Migration [`20261126172500_add_computer_science.sql`](../supabase/migrations/20261126172500_add_computer_science.sql) adds the two catalogue subjects and imports:

| Grade | Seeded unit candidates | Chapter candidates rejected | Nested details retained in review notes |
| ---: | ---: | ---: | ---: |
| 11 | 8 | 29 | 92 |
| 12 | 7 | 72 | 19 |

The direct subtopics become chapter candidates; deeper numbered details remain in their parent candidate's private review note. The CDC review verifies 14 official Computer Science content-area headings as units; detailed subtopics are rejected from chapter-candidate status, while the mismatched Grade 11 title remains pending.

## Source limitation

The user-supplied [CDC Physics PDF URL](https://moecdc.gov.np/storage/gallery/1674713349.pdf) returned HTTP 404 when checked. The CDC also published a [notice about download/upload problems caused by full server storage](https://moecdc.gov.np/content/707/regarding-the-blocking-of-downloading-and-uploading/). Physics was subsequently checked against the accessible official Part 2 PDF; only the eight unmatched candidates remain pending.

## Official curriculum verification

Migration [`20261128190000_import_verified_cdc_curriculum.sql`](../supabase/migrations/20261128190000_import_verified_cdc_curriculum.sql) imports 22 verified units and 79 verified chapter headings. Migration [`20261128200000_verify_cdc_curriculum_candidates.sql`](../supabase/migrations/20261128200000_verify_cdc_curriculum_candidates.sql) adds CDC Part 2/3 sources and promotes only directly supported headings. The resulting canonical counts are:

| Stream | Grade | Subject | Verified units | Verified chapters |
| --- | ---: | --- | ---: | ---: |
| Science | 11 | Physics | 5 | 24 |
| Science | 12 | Physics | 5 | 19 |
| Science | 11 | Chemistry | 4 | 17 |
| Science | 12 | Chemistry | 4 | 21 |
| Science | 11 | Biology | 10 | 0 |
| Science | 12 | Biology | 9 | 0 |
| Science | 11 | Mathematics | 7 | 23 |
| Science | 12 | Mathematics | 7 | 18 |
| Science | 11 | Computer Science | 7 | 0 |
| Science | 12 | Computer Science | 7 | 0 |
| Management | 11 | Business Studies | 8 | 0 |
| Management | 12 | Business Studies | 10 | 0 |
| Management | 11 | Accountancy | 4 | 10 |
| Management | 12 | Accountancy | 4 | 13 |
| Management | 11 | Economics | 6 | 21 |
| Management | 12 | Economics | 6 | 26 |
| Management | 11 | Business Mathematics | 6 | 22 |
| Management | 12 | Business Mathematics | 6 | 17 |
| **Total** |  |  | **115** | **231** |

- [CDC Part 2 page](https://moecdc.gov.np/content/159/) ([PDF](https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%202%20(Optional%20Subject)_25lxbj8.pdf)): Physics curriculum 2076, subject codes Phy.101/Phy.102, section 4 “Scope and Sequence of Contents”.
- [CDC Part 3 page](https://moecdc.gov.np/content/158/) ([PDF](https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%203%20(Optional%20Subject)_va9njcf.pdf)): Biology, Business Studies, and Computer Science headings checked in each subject's section 4, “Scope and Sequence of Contents”.
- [CDC Part 4 page](https://moecdc.gov.np/content/157/secondary-education-curriculum-2076-grade-11-12-part-4/) ([PDF](https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%204%20(Optional%20Subject)_Eng._8zwvgdp.pdf)): Chemistry curriculum 2076, subject codes Che.301/Che.302, section 4 “Scope and Sequence of Contents (Theory)”.
- [CDC Part 5 page](https://moecdc.gov.np/content/156/) ([PDF](https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C%202076%20Grade%2011-12%20Part%205%20(Optional%20Subject)_txyddsj.pdf)): Mathematics curriculum 2078, subject codes MTH.401/MTH.402, section 4 “Scope and Sequence of Contents”. Decimal section numbering is retained in chapter titles. The curriculum labels the final area “Computational Methods or Mechanics”; both alternatives are listed, with descriptions distinguishing the two branches.
- [CDC Digital Library, Accountancy record 9694](http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9694&ext=pdf): Part 1, pages 56-74, section 4 “Scope and Sequence of Contents”. English headings in the catalogue are translations of the Nepali source. The source labels the cost reconciliation heading 3.7 in its scope table and 3.6 in the learning-outcome list; the catalogue follows the scope table.
- [CDC Digital Library, Economics record 9721](http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9721&ext=pdf): Part 3, pages 66-81, section 4 “Scope and Sequence of Contents”. English headings in the catalogue are translations of the Nepali source.
- [CDC Digital Library, Business Mathematics record 9740](http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9740&ext=pdf): Part 4, pages 55-61, section 4 “Scope and Sequence of Contents”.

Physics groups use the CDC Part 2 content areas as canonical units. Part 3 Biology, Computer Science, and Business Studies rows are promoted only at the official unit/content-area level; they do not imply that detailed topics are chapters. Management chapter headings are taken from the subject-specific scope-and-sequence sections, not from the Part 6 subject index. The official Computer Engineering curriculum is not treated as Computer Science.

## Live database report query

Do not paste this Markdown report into Supabase. After applying the migrations, open [`supabase/queries/curriculum_seed_report.sql`](../supabase/queries/curriculum_seed_report.sql) and run only that file's contents in the SQL Editor; the query begins with `with scope_subjects as (`.

If Supabase reports a syntax error near `#`, the Markdown heading was pasted instead of the SQL query. Clear the editor and use the standalone SQL file.
