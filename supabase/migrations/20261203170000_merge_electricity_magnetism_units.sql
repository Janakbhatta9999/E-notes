-- Merge separate Electricity and Magnetism units into one CDC-standard unit
-- for Physics Class 11 and Class 12.
-- CDC Part 2 lists exactly ONE unit: "Electricity & Magnetism" (unit 4).
-- Chapters remain under the merged unit; any duplicate unit rows are removed.

do $$
declare
  v_subject_id uuid;
  v_keep_unit_id uuid;
  v_merge_unit_id uuid;
  v_source_id uuid;
begin
  -- Process Physics Class 11 and Class 12
  for v_subject_id in
    select subjects.id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and grades.number in (11, 12)
      and subjects.slug = 'physics'
      and subjects.curriculum_edition_id is null
  loop
    -- Get any source for this subject
    select us.source_id into v_source_id
    from public.units us
    where us.subject_id = v_subject_id
    limit 1;

    -- Find the unit to keep (prefer 'Electricity & Magnetism', else 'Electricity and Magnetism')
    select id into v_keep_unit_id
    from public.units
    where subject_id = v_subject_id
      and lower(trim(title_en)) in ('electricity & magnetism', 'electricity and magnetism')
    order by
      case lower(trim(title_en))
        when 'electricity & magnetism' then 1
        when 'electricity and magnetism' then 2
      end
    limit 1;

    -- If no standard unit exists, create one
    if v_keep_unit_id is null then
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Electricity & Magnetism', 'electricity-magnetism', 4,
              coalesce(v_source_id, (select id from public.curriculum_sources limit 1)),
              'verified', true, 4)
      returning id into v_keep_unit_id;
    end if;

    -- Find any OTHER electricity/magnetism units to merge into the kept one
    for v_merge_unit_id in
      select id
      from public.units
      where subject_id = v_subject_id
        and id <> v_keep_unit_id
        and (
          lower(trim(title_en)) = 'electricity'
          or lower(trim(title_en)) = 'magnetism'
          or lower(trim(title_en)) = 'electricity and magnetism'
          or lower(trim(title_en)) = 'electricity & magnetism'
        )
    loop
      -- Move all chapters from the merge unit to the keep unit
      update public.chapters
      set unit_id = v_keep_unit_id
      where unit_id = v_merge_unit_id;

      -- Delete the merge unit
      delete from public.units
      where id = v_merge_unit_id;
    end loop;
  end loop;

  raise notice 'Merged Electricity and Magnetism units for Physics Class 11 and 12.';
end
$$;
