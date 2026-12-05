-- ============================================
-- Curriculum restructure: Class 11 Social Studies (nepalenotes.com arrangement)
-- 11 units (each unit = 1 chapter)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_i int;
  v_titles text[] := array[
    'Social Studies and Life Skills Education','Digital Literacy','Life Skills',
    'Development of Human Society','Nepal in the World','World History and Democracy',
    'Caste System and Social Diversity in Nepal','Constitution and Election System',
    'Human Settlement and Population','Economy of Nepal','Health and Healthy Lifestyle'
  ];
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug in ('science','management')
    and grades.number = 11
    and subjects.slug = 'social-studies'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise exception 'Grade 11 Social Studies subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Social Studies 11')
    returning id into v_source_id;
  end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for v_i in 1..array_length(v_titles, 1) loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_titles[v_i], trim(both '-' from regexp_replace(lower(v_titles[v_i]), '[^a-z0-9]+', '-', 'g')), v_i, v_source_id, 'verified', true, v_i)
    returning id into v_unit_id;

    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_titles[v_i]), '[^a-z0-9]+', '-', 'g')) || '-chapter';
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_titles[v_i], v_chapter_slug, 1, true, v_i);
  end loop;

  raise notice 'Class 11 Social Studies restructured: 11 units.';
end $$;
