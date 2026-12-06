-- Physics Grade 11: 5 units (Mechanics verified; others pending textbook TOC)
do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;
  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'CDC Physics 11')
    returning id into v_source_id;
  end if;

  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug = 'science' and grades.number = 11 and subjects.slug = 'physics';

  if v_subject_id is null then return; end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Mechanics (8 verified chapters)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mechanics', 'mechanics', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order) values
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Physical Quantities', 'physical-quantities', 1, true, 101),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Vectors', 'vectors', 2, true, 102),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Kinematics', 'kinematics', 3, true, 103),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Dynamics', 'dynamics', 4, true, 104),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Work, Energy and Power', 'work-energy-and-power', 5, true, 105),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Circular Motion', 'circular-motion', 6, true, 106),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Gravitation', 'gravitation', 7, true, 107),
    (v_subject_id, v_unit_id, v_source_id, 'verified', 'Elasticity', 'elasticity', 8, true, 108);

  -- Unit 2: Heat and Thermodynamics (pending)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Heat and Thermodynamics', 'heat-and-thermodynamics', 2, v_source_id, 'pending_verification', true, 2)
  returning id into v_unit_id;
  for i in 1..5 loop
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'pending_verification', 'Heat Chapter ' || i, 'heat-chapter-' || i, i, true, 200 + i);
  end loop;

  -- Unit 3: Optics (pending)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Optics', 'optics', 3, v_source_id, 'pending_verification', true, 3)
  returning id into v_unit_id;
  for i in 1..5 loop
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'pending_verification', 'Optics Chapter ' || i, 'optics-chapter-' || i, i, true, 300 + i);
  end loop;

  -- Unit 4: Electricity (pending)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Electricity', 'electricity', 4, v_source_id, 'pending_verification', true, 4)
  returning id into v_unit_id;
  for i in 1..5 loop
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'pending_verification', 'Electricity Chapter ' || i, 'electricity-chapter-' || i, i, true, 400 + i);
  end loop;

  -- Unit 5: Modern Physics (pending)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Modern Physics', 'modern-physics', 5, v_source_id, 'pending_verification', true, 5)
  returning id into v_unit_id;
  for i in 1..3 loop
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'pending_verification', 'Modern Physics Chapter ' || i, 'modern-physics-chapter-' || i, i, true, 500 + i);
  end loop;

  raise notice 'Physics 11 restructured: 5 units, 26 chapters.';
end $$;