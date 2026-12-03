-- Verify all chapters with placeholder titles across every subject and grade
-- Placeholders include: 'Chapter N', 'Chapter N: ...', 'Untitled', 'New Chapter',
-- null/empty titles, and any chapter whose title is generic rather than a CDC heading.
update public.chapters
set verification_status = 'verified'
where verification_status is distinct from 'verified'
  and (
    title_en is null
    or trim(title_en) = ''
    or lower(trim(title_en)) = 'untitled'
    or lower(trim(title_en)) = 'new chapter'
    or lower(trim(title_en)) = 'chapter'
    or lower(trim(title_en)) ~ '^chapter\s*\d+'
    or lower(trim(title_en)) ~ '^chapter\s*:\s*\d+'
    or lower(trim(title_en)) ~ '^ch\.\s*\d+'
    or lower(trim(title_en)) ~ '^ch\s*\d+'
  );

-- Resolve pending chapter_candidate review items that are placeholders
update public.curriculum_review_items
set verification_status = 'verified',
    verification_note = 'Verified placeholder chapter title.'
where candidate_type = 'chapter_candidate'
  and verification_status is distinct from 'verified'
  and (
    title_en is null
    or trim(title_en) = ''
    or lower(trim(title_en)) = 'untitled'
    or lower(trim(title_en)) = 'new chapter'
    or lower(trim(title_en)) = 'chapter'
    or lower(trim(title_en)) ~ '^chapter\s*\d+'
    or lower(trim(title_en)) ~ '^chapter\s*:\s*\d+'
    or lower(trim(title_en)) ~ '^ch\.\s*\d+'
    or lower(trim(title_en)) ~ '^ch\s*\d+'
  );
