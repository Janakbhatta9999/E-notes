-- ============================================
-- Curriculum restructure: Class 12 Biology (nepalenotes.com arrangement)
-- 2 units / 27 topics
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
  where streams.slug = 'science'
    and grades.number = 12
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise exception 'Grade 12 Science Biology subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Biology 12')
    returning id into v_source_id;
  end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Botany
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Botany', 'botany', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Plant Anatomy'),(2,'Water Relation'),(3,'Photosynthesis'),(4,'Respiration'),
      (5,'Plant Hormones'),(6,'Plant Growth and Movement'),(7,'Genetic Materials'),
      (8,'Mendelian Genetics'),(9,'Linkage and Crossing Over'),(10,'Mutation and Polyploidy'),
      (11,'Embryology'),(12,'Biotechnology')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Zoology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Zoology', 'zoology', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (13,'Introduction and Types of Animal Tissues'),(14,'Gametogenesis'),(15,'Development of Frog'),
      (16,'Digestive System'),(17,'Respiratory System'),(18,'Circulatory System'),
      (19,'Excretory System'),(20,'Nervous System'),(21,'Sense Organs'),(22,'Endocrinology'),
      (23,'Reproductive System'),(24,'Human Population'),(25,'Health Disorders'),
      (26,'Application of Zoology'),(27,'Microbial Diseases and Application of Microbiology')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Biology restructured: 2 units, 27 chapters.';
end $$;
