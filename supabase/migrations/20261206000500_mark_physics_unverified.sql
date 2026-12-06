-- Per corrected curriculum master: only "Physical Quantities" is CDC-verified for Grade 11 Physics.
-- Other Physics 11/12 headings are not verified textbook chapter labels.
update public.chapters
set verification_status = 'pending_verification'
where subject_id in (
  select id from public.subjects where slug in ('physics')
)
and slug <> 'physical-quantities';

update public.units
set verification_status = 'pending_verification'
where subject_id in (
  select id from public.subjects where slug in ('physics')
)
and slug <> 'mechanics';