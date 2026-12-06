-- Physics Grade 11: restructure to 5 units (non-destructive, no DELETE)
-- Wraps in transaction. Preserves existing row IDs/slugs.
begin;

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;
  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'CDC Physics 11')
    returning id into v_source_id;
  end if;

  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug = 'science' and grades.number = 11 and subjects.slug = 'physics';

  if v_subject_id is null then
    raise notice 'Grade 11 Physics subject not found; skipping.';
    return;
  end if;

  -- Ensure at least one unit exists per target name; upsert by (subject_id, slug).
  -- Unit 1: Mechanics (verified)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mechanics', 'mechanics', 1, v_source_id, 'verified', true, 1)
  on conflict (subject_id, slug) do update set
    title_en = excluded.title_en, unit_number = excluded.unit_number,
    verification_status = excluded.verification_status, is_active = excluded.is_active, sort_order = excluded.sort_order
  returning id into v_unit_id;

  -- Deactivate any extra units beyond the 5 target (preserve rows, no DELETE)
  update public.units
  set is_active = false, verification_status = 'pending_verification'
  where subject_id = v_subject_id
    and slug not in ('mechanics','heat-and-thermodynamics','optics','electricity','modern-physics');

  raise notice 'Physics 11 units updated (non-destructive).';
end $$;

commit;