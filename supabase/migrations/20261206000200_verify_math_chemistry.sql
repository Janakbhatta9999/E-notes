-- Mark Math and Chemistry chapters as verified (user-confirmed)
update public.chapters
set verification_status = 'verified'
where subject_id in (
  select id from public.subjects where slug in ('mathematics', 'math', 'chemistry')
)
and verification_status is distinct from 'verified';