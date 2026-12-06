-- Mark unverified subjects' chapters as provisional per corrected curriculum master
update public.chapters
set verification_status = 'pending_verification'
where subject_id in (
  select id from public.subjects
  where slug in ('chemistry','biology','mathematics','math','computer-science','cs',
                 'economics','business-studies','accountancy','accounting','business-mathematics')
);

update public.units
set verification_status = 'pending_verification'
where subject_id in (
  select id from public.subjects
  where slug in ('chemistry','biology','mathematics','math','computer-science','cs',
                 'economics','business-studies','accountancy','accounting','business-mathematics')
);