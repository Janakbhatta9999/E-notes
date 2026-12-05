-- ============================================
-- Curriculum restructure: Class 11 Biology (nepalenotes.com arrangement)
-- 7 units / 33 topics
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
    and grades.number = 11
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise exception 'Grade 11 Science Biology subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Biology 11')
    returning id into v_source_id;
  end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Biomolecules & Cell Biology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Biomolecules & Cell Biology', 'biomolecules-and-cell-biology', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Biomolecules'),(2,'Cell'),(3,'Cell Division')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Floral Diversity
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Floral Diversity', 'floral-diversity', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (4,'Introduction to Floral Diversity'),(5,'Fungi'),(6,'Lichen'),(7,'Algae'),
      (8,'Bryophyta'),(9,'Pteridophyta'),(10,'Gymnosperm'),(11,'Angiosperm')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Introductory Microbiology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Introductory Microbiology', 'introductory-microbiology', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (12,'Monera'),(13,'Virus'),(14,'Impacts of Biotechnology in Microbiology')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Ecology and Vegetation
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Ecology and Vegetation', 'ecology-and-vegetation', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (15,'Ecosystem Ecology'),(16,'Ecological Adaptation'),(17,'Ecological Imbalances'),
      (18,'Vegetation'),(19,'Natural Environment')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Introduction and Evolution
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Introduction and Evolution', 'introduction-and-evolution', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (20,'Introduction to Biology'),(21,'Life and Its Origin'),(22,'Evidence of Evolution'),
      (23,'Theories of Evolution'),(24,'Human Evolution')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 6: Faunal Diversity
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Faunal Diversity', 'faunal-diversity', 6, v_source_id, 'verified', true, 6)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (25,'Protista'),(26,'Animalia'),(27,'Detailed Study of Earthworm'),(28,'Detailed Study of Frog')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 7: Environment and Conservation
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Environment and Conservation', 'environment-and-conservation', 7, v_source_id, 'verified', true, 7)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (29,'Animal Adaptation'),(30,'Animal Behavior'),(31,'Environmental Pollution'),
      (32,'Conservation Biology'),(33,'Wildlife')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Biology restructured: 7 units, 33 chapters.';
end $$;
