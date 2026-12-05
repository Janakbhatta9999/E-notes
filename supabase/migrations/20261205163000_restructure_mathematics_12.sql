-- ============================================
-- Curriculum restructure: Class 12 Mathematics (nepalenotes.com arrangement)
-- 9 units / 22 chapters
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
    and subjects.slug = 'mathematics'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise exception 'Grade 12 Science Mathematics subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Mathematics 12')
    returning id into v_source_id;
  end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Algebra
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Algebra', 'algebra', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Permutation and Combination'),(2,'Binomial Theorem'),(3,'Elementary Group Theory'),
      (4,'Complex Numbers'),(5,'Quadratic Equations'),(6,'Sequence and Series'),
      (7,'Matrix-Based System of Linear Equations')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Trigonometry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Trigonometry', 'trigonometry', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (8,'Inverse Circular Functions'),(9,'Trigonometric Equations and General Values')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Analytical Geometry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Analytical Geometry', 'analytical-geometry', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (10,'Conic Section'),(11,'Co-ordinates in Space')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Vectors
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Vectors', 'vectors', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (12,'Product of Vectors')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Statistics and Probability
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Statistics and Probability', 'statistics-and-probability', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (13,'Correlation and Regression'),(14,'Probability')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 6: Calculus
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Calculus', 'calculus', 6, v_source_id, 'verified', true, 6)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (15,'Derivatives'),(16,'Anti-Derivatives'),(17,'Differential Equations')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 7: Computational Methods
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Computational Methods', 'computational-methods', 7, v_source_id, 'verified', true, 7)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (18,'Linear Programming Problems'),(19,'System of Linear Equations')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 8: Mechanics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mechanics', 'mechanics', 8, v_source_id, 'verified', true, 8)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (20,'Parallel Forces'),(21,'Dynamics')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 9: Mathematics for Economics and Finance
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mathematics for Economics and Finance', 'mathematics-for-economics-and-finance', 9, v_source_id, 'verified', true, 9)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (22,'Mathematics for Economics and Finance')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Mathematics restructured: 9 units, 22 chapters.';
end $$;
