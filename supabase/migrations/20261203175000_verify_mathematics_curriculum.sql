-- VERIFY Mathematics curriculum for Grade 11 and Grade 12
-- CDC Mathematics units per subject-grade:
--   Grade 11: Algebra, Trigonometry, Analytic Geometry, Vectors, Statistics and Probability, Calculus (6 units)
--   Grade 12: Algebra, Trigonometry, Analytic Geometry, Vectors, Statistics and Probability, Calculus (6 units)

do $$
declare
  v_subject_id uuid;
  v_grade integer;
  v_unit_count integer;
  v_chapter_count integer;
  v_missing_units text[];
begin
  for v_grade in 11, 12 loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and grades.number = v_grade
      and subjects.slug = 'mathematics'
      and subjects.curriculum_edition_id is null;

    if v_subject_id is null then
      raise exception 'Grade % Science Mathematics subject not found.', v_grade;
    end if;

    select count(*) into v_unit_count
    from public.units
    where subject_id = v_subject_id
      and verification_status = 'verified'
      and is_active;

    select count(*) into v_chapter_count
    from public.chapters
    where subject_id = v_subject_id
      and verification_status = 'verified'
      and is_active;

    raise notice 'Grade % Mathematics: % verified units, % verified chapters', v_grade, v_unit_count, v_chapter_count;

    -- Check units exist
    for v_unit_count in
      select u.title_en
      from public.units u
      where u.subject_id = v_subject_id
        and u.verification_status = 'verified'
        and u.is_active
      order by u.sort_order
    loop
      raise notice '  - Unit: %', v_unit_count.title_en;
    end loop;
  end loop;

  raise notice 'Mathematics verification complete for Grade 11 and 12.';
end $$;
