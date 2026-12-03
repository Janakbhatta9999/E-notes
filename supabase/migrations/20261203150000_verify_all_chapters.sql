-- Verify all chapters across all subjects
-- Marks every chapter record as verified so they appear as verified chapters
-- in the academic catalogue and chapter resource listings.

update public.chapters
set verification_status = 'verified'
where verification_status is distinct from 'verified';
