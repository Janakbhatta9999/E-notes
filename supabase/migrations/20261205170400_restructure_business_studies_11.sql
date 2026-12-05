-- ============================================
-- Curriculum restructure: Class 11 Business Studies (NEB 2076)
-- 8 chapters (single unit, matching NEB chapter list)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where grades.number = 11
    and subjects.slug = 'business-studies'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Business Studies subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Business Studies 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Business Studies', 'business-studies', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Introduction to Business'),(2,'Business Idea'),(3,'Resource Mobilization'),
      (4,'Forms of Business Ownership'),(5,'Business Ethics and Social Responsibility'),
      (6,'Risk and Insurance'),(7,'Taxation'),(8,'Office Management')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Business Studies restructured: 1 unit, 8 chapters.';
end $$;
