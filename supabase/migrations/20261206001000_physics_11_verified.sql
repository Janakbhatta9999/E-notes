-- Physics Grade 11 verified content areas (CDC 2076) - Mechanics
do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_items text[] := array['Physical Quantities','Vectors','Kinematics','Dynamics','Work, Energy and Power','Circular Motion','Gravitation','Elasticity'];
  i int;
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
  where streams.slug = 'science'
    and grades.number = 11
    and subjects.slug = 'physics';

  if v_subject_id is null then return; end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for i in 1..array_length(v_items,1) loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_items[i], trim(both '-' from regexp_replace(lower(v_items[i]), '[^a-z0-9]+', '-', 'g')), i, v_source_id, 'verified', true, i)
    returning id into v_unit_id;
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_items[i], trim(both '-' from regexp_replace(lower(v_items[i]), '[^a-z0-9]+', '-', 'g')), i, true, i * 100 + i);
  end loop;
  raise notice 'Physics 11 structured (8 verified units).';
end $$;