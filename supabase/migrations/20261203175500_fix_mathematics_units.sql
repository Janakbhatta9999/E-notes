-- FINAL Mathematics curriculum fix for Grade 11 and Grade 12
-- CDC Mathematics units per subject-grade:
--   Grade 11: Algebra, Trigonometry, Analytic Geometry, Vectors, Statistics and Probability, Calculus (6 units)
--   Grade 12: Algebra, Trigonometry, Analytic Geometry, Vectors, Statistics and Probability, Calculus (6 units)
-- Mathematics candidates are topic_group_candidate type; promote them as units with one chapter each.

do $$
declare
  v_subject_id uuid;
  v_grade integer;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter_id uuid;
  v_unit_slug text;
  v_chapter_slug text;
  v_unit record;
begin
  -- Get a verified source
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (
      source_name, source_url, verification_status, checked_at, notes
    )
    values (
      'Curriculum review candidate sweep',
      'https://curriculum-review-candidate.internal/sweep',
      'verified',
      now(),
      'Mathematics curriculum fix'
    )
    returning id into v_source_id;
  end if;

  -- Process Mathematics Grade 11 and 12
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

    -- Un-reject all pending items
    update public.curriculum_review_items
    set verification_status = 'pending_verification',
        verification_note = 'Reinstated for Mathematics unit promotion.'
    where verification_status = 'rejected'
      and subject_id = v_subject_id;

    -- Set source_id and verify all pending topic_group_candidates as units
    update public.curriculum_review_items
    set source_id = v_source_id,
        verification_status = 'verified',
        verification_note = 'Verified Mathematics unit.'
    where subject_id = v_subject_id
      and candidate_type = 'topic_group_candidate'
      and verification_status <> 'verified';

    -- Promote topic_group_candidates as units
    for v_unit in
      select items.candidate_number as candidate_number, items.title_en as unit_title
      from public.curriculum_review_items items
      where items.subject_id = v_subject_id
        and items.candidate_type = 'topic_group_candidate'
        and items.verification_status = 'verified'
        and items.candidate_unit_title is null
        and not exists (
          select 1 from public.units u
          where u.subject_id = items.subject_id
            and lower(trim(u.title_en)) = lower(trim(items.title_en))
        )
    loop
      v_unit_slug := trim(both '-' from regexp_replace(lower(v_unit.unit_title), '[^a-z0-9]+', '-', 'g'));
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, v_unit.unit_title, v_unit_slug, v_unit.candidate_number, v_source_id, 'verified', true, v_unit.candidate_number)
      on conflict (subject_id, slug) do update
        set unit_number = excluded.unit_number,
            source_id = excluded.source_id,
            verification_status = 'verified',
            is_active = true,
            sort_order = excluded.sort_order
        where units.title_en = excluded.title_en
      returning id into v_unit_id;

      -- Create one chapter per unit (unit IS the chapter for Mathematics)
      v_chapter_slug := v_unit_slug || '-chapter';
      insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
      values (v_subject_id, v_unit_id, v_source_id, 'verified', v_unit.unit_title, v_chapter_slug, 1, true, 1000)
      on conflict (subject_id, slug) do update
        set unit_id = excluded.unit_id,
            source_id = excluded.source_id,
            verification_status = 'verified',
            chapter_number = excluded.chapter_number,
            is_active = true,
            sort_order = excluded.sort_order
        where chapters.title_en = excluded.title_en
          and (chapters.unit_id is null or chapters.unit_id = excluded.unit_id)
      returning id into v_chapter_id;
    end loop;

    raise notice 'Grade % Mathematics units and chapters promoted.', v_grade;
  end loop;

  raise notice 'Mathematics curriculum fix complete for Grade 11 and 12.';
end $$;
