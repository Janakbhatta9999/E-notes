-- ============================================
-- Curriculum restructure: Class 12 Physics (nepalenotes.com arrangement)
-- 5 units / 25 chapters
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
    and subjects.slug = 'physics'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise exception 'Grade 12 Science Physics subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Physics 12')
    returning id into v_source_id;
  end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Mechanics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mechanics', 'mechanics', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Rotational Dynamics'),(2,'Periodic Motion'),(3,'Fluid Statics')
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
      (4,'First Law of Thermodynamics'),(5,'Second Law of Thermodynamics')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Wave and Optics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Wave and Optics', 'wave-and-optics', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (6,'Wave Motion'),(7,'Mechanical Waves'),(8,'Wave in Pipes and Strings'),
      (9,'Acoustic Phenomena'),(10,'Nature and Propagation of Light'),(11,'Interference'),
      (12,'Diffraction'),(13,'Polarization')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Electricity and Magnetism
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Electricity and Magnetism', 'electricity-and-magnetism', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (14,'Electrical Circuits'),(15,'Thermoelectric Effects'),(16,'Magnetic Field'),
      (17,'Magnetic Properties of Materials'),(18,'Electromagnetic Induction'),(19,'Alternating Currents')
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
      (20,'Electrons'),(21,'Photons'),(22,'Semiconductor Devices'),
      (23,'Quantization of Energy'),(24,'Radioactivity and Nuclear Reaction'),(25,'Recent Trends in Physics')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Physics restructured: 5 units, 25 chapters.';
end $$;
