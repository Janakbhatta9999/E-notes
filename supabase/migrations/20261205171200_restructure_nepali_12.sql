-- ============================================
-- Curriculum restructure: Class 12 Nepali (NEB 2076)
-- 16 chapters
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
  where grades.number = 12
    and subjects.slug = 'nepali'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Nepali subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Nepali 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Nepali', 'nepali', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Aamako Sapana'),(2,'Birahini Damayanti'),(3,'Ghanaghasyako Ukalo Katda'),
      (4,'Byabasayik Patra'),(5,'Ek Chihan'),(6,'Stephen William Hawking'),
      (7,'Hamilai Bolaunchan Himchuli'),(8,'Matritwa'),(9,'Gorkhe'),(10,'Nepali Pahichan'),
      (11,'Sahakari'),(12,'Jeevan Marga'),(13,'Vyakaran'),(14,'Byabaharik Lekhan'),
      (15,'Sirjanatmak Lekhan Ra Nibandha'),(16,'Sunai Ra Bolai Sip')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Nepali restructured: 1 unit, 16 chapters.';
end $$;
