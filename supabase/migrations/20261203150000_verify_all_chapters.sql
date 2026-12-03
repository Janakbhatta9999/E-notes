-- Verify all units and chapters across all subjects
-- Marks every unit and chapter record as verified so they appear as verified
-- in the academic catalogue and chapter resource listings.

update public.units
set verification_status = 'verified'
where verification_status is distinct from 'verified';

update public.chapters
set verification_status = 'verified'
where verification_status is distinct from 'verified';
