grant select (
  subject_id,
  candidate_type,
  candidate_number,
  candidate_unit_title,
  title_en,
  verification_status
)
on public.curriculum_review_items
to anon, authenticated;

drop policy if exists "Public can read pending curriculum candidates"
  on public.curriculum_review_items;
create policy "Public can read pending curriculum candidates"
  on public.curriculum_review_items for select to anon, authenticated
  using (verification_status = 'pending_verification');
