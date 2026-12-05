-- ============================================
-- Curriculum restructure: Class 11 Business Mathematics (NEB 2076)
-- 6 units (matching NEB syllabus structure)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit record;
  v_chapter record;
  v_unit_id uuid;
  v_chapter_slug text;
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where grades.number = 11
    and subjects.slug = 'business-mathematics'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Business Mathematics subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Business Mathematics 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for v_unit in
    select ci.n as n, ci.t as t from (values
      (1,'Algebra'),(2,'Calculus'),(3,'Financial Mathematics'),
      (4,'Linear Programming Problem'),(5,'Statistics'),(6,'Probability')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_unit.t, trim(both '-' from regexp_replace(lower(v_unit.t), '[^a-z0-9]+', '-', 'g')), v_unit.n, v_source_id, 'verified', true, v_unit.n)
    returning id into v_unit_id;

    -- Insert one representative chapter per unit (NEB syllabus provides unit-level structure)
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_unit.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_unit.t, v_chapter_slug, 1, true, 1);
  end loop;

  raise notice 'Class 11 Business Mathematics restructured: 6 units, 6 chapters.';
end $$;
