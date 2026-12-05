-- ============================================
-- Curriculum restructure: Class 11 English (NEB 2076)
-- 20 Language Development units + 4 Literature units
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
    and subjects.slug = 'english'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 English subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Language Development units (20)
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Education and Humanity'),(2,'Communication'),(3,'Media and Society'),
      (4,'History and Culture'),(5,'Life and Love'),(6,'Health and Exercise'),
      (7,'Ecology and Development'),(8,'Humour and Satire'),(9,'Democracy and Human Rights'),
      (10,'Home Life and Family Relationship'),(11,'Arts and Creation'),(12,'Fantasy'),
      (13,'Career and Entrepreneurship'),(14,'Power and Politics'),(15,'War and Peace'),
      (16,'Critical Thinking'),(17,'Globalization and Diaspora'),(18,'Immigration and Identity'),
      (19,'Travel and Tourism'),(20,'Science and Technology')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
    returning id into v_unit_id;
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
  end loop;

  -- Literature units (4)
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (21,'Short Stories'),(22,'Poems'),(23,'Essays'),(24,'One Act Plays')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
    returning id into v_unit_id;
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
  end loop;

  raise notice 'Class 11 English restructured: 24 units, 24 chapters.';
end $$;
