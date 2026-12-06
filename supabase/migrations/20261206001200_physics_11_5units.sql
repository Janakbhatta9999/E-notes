-- Physics Grade 11: 5 units per CDC 2076 (Mechanics, Heat, Optics, Electricity, Modern Physics)
do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_grade int := 11;
  v_units text[] := array['Mechanics','Heat and Thermodynamics','Optics','Electricity','Modern Physics'];
  v_counts int[] := array[8,5,5,5,3];
  i int;
  j int;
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
  where streams.slug = 'science' and grades.number = v_grade and subjects.slug = 'physics';

  if v_subject_id is null then return; end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for i in 1..array_length(v_units,1) loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_units[i], trim(both '-' from regexp_replace(lower(v_units[i]), '[^a-z0-9]+', '-', 'g')), i, v_source_id, 'pending_verification', true, i)
    returning id into v_unit_id;
    for j in 1..v_counts[i] loop
      insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
      values (v_subject_id, v_unit_id, v_source_id, 'pending_verification', v_units[i] || ' Chapter ' || j, trim(both '-' from regexp_replace(lower(v_units[i]), '[^a-z0-9]+', '-', 'g')) || '-' || j, j, true, i * 100 + j);
    end loop;
  end loop;
  raise notice 'Physics 11 restructured: 5 units, 26 chapters (pending verification).';
end $$;