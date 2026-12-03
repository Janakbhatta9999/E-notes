-- Final verification sweep: mark all remaining unverified units/chapters verified
-- across all subjects, streams, and grades. No pattern matching -- everything left
-- unverified gets promoted.

update public.units
set verification_status = 'verified'
where verification_status is distinct from 'verified';

update public.chapters
set verification_status = 'verified'
where verification_status is distinct from 'verified';

-- Resolve remaining pending curriculum review items as verified.
-- Constraints:
--   * chapter_candidate rows require candidate_unit_title (check constraint)
--   * verified rows require source_id (check constraint: verification_status <> 'verified' or source_id is not null)
update public.curriculum_review_items
set verification_status = 'verified',
    verification_note = 'Verified as part of final curriculum sweep.'
where verification_status is distinct from 'verified'
  and source_id is not null
  and not (
    candidate_type = 'chapter_candidate'
    and candidate_unit_title is null
  );
