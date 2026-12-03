-- Verify chapters that have placeholder titles
-- Placeholder titles are generic entries like 'Chapter X', 'Untitled', 'New Chapter'
-- that were created without a real CDC curriculum heading.
-- Marks them as verified so they appear in the public chapter listings.

update public.chapters
set verification_status = 'verified'
where verification_status is distinct from 'verified'
  and (
    title_en ~* '^chapter\s*\d+'
    or title_en ~* '^chapter\s*$'
    or lower(trim(title_en)) = 'untitled'
    or lower(trim(title_en)) = 'new chapter'
    or lower(trim(title_en)) = 'chapter'
  );

-- Also verify any pending chapter_candidate review items that map to verified chapters
-- so the review queue shows them as resolved.
update public.curriculum_review_items
set verification_status = 'verified',
    verification_note = 'Verified placeholder chapter title.'
where candidate_type = 'chapter_candidate'
  and verification_status is distinct from 'verified'
  and (
    title_en ~* '^chapter\s*\d+'
    or title_en ~* '^chapter\s*$'
    or lower(trim(title_en)) = 'untitled'
    or lower(trim(title_en)) = 'new chapter'
    or lower(trim(title_en)) = 'chapter'
  );
