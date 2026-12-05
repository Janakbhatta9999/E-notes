-- ============================================
-- Curriculum restructure: Class 11 Physics (nepalenotes.com arrangement)
-- 5 units / 26 chapters
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_unit record;
  v_chapter record;
  v_chapter_slug text;
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug = 'science'
    and grades.number = 11
    and subjects.slug = 'physics'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise exception 'Grade 11 Science Physics subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Physics 11')
    returning id into v_source_id;
  end if;

  -- Delete existing units/chapters for this subject to rebuild cleanly
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Mechanics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mechanics', 'mechanics', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Physical Quantities'),(2,'Vectors'),(3,'Kinematics'),(4,'Dynamics'),
      (5,'Work, Energy and Power'),(6,'Circular Motion'),(7,'Gravitation'),(8,'Elasticity')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Heat and Thermodynamics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Heat and Thermodynamics', 'heat-and-thermodynamics', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (9,'Heat and Temperature'),(10,'Thermal Expansion'),(11,'Quantity of Heat'),
      (12,'Rate of Heat Flow'),(13,'Ideal Gas')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Optics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Optics', 'optics', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (14,'Reflection at Curved Mirror'),(15,'Refraction at Plane Surface'),
      (16,'Refraction Through Prisms'),(17,'Lenses'),(18,'Dispersion')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Electricity
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Electricity', 'electricity', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (19,'Electric Charges'),(20,'Electric Field'),(21,'Electric Potential and Energy'),
      (22,'Capacitor'),(23,'DC Circuit')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Modern Physics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Modern Physics', 'modern-physics', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (24,'Nuclear Physics'),(25,'Solid'),(26,'Recent Trends in Physics')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Physics restructured: 5 units, 26 chapters.';
end $$;
