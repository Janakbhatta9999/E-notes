-- Mathematics curriculum chapters per unit (CDC Nepal)
-- Grade 11 & Grade 12 Mathematics chapters within each unit

do $$
declare
  v_subject_id uuid;
  v_grade integer;
  v_unit_id uuid;
  v_chapter_id uuid;
  v_chapter_slug text;
  v_unit record;
  v_chapter record;
  v_source_id uuid;
begin
  -- Get verified source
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
      'Mathematics chapters per unit'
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

    -- Helper to insert a chapter
    for v_unit in
      select u.id as unit_id, u.title_en as unit_title, u.sort_order as unit_sort
      from public.units u
      where u.subject_id = v_subject_id
        and u.verification_status = 'verified'
        and u.is_active
      order by u.sort_order
    loop
      if v_grade = 11 then
        case v_unit.unit_title
          when 'Algebra' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Complex Numbers'),
                (2, 'Quadratic Equations'),
                (3, 'Arithmetic Progression'),
                (4, 'Geometric Progression'),
                (5, 'Harmonic Progression'),
                (6, 'Permutation and Combination'),
                (7, 'Binomial Theorem')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Trigonometry' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Trigonometric Functions'),
                (2, 'Trigonometric Equations'),
                (3, 'Inverse Trigonometric Functions'),
                (4, 'Properties of Triangles'),
                (5, 'Height and Distance')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Analytic Geometry' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Straight Lines'),
                (2, 'Pair of Straight Lines'),
                (3, 'Circle'),
                (4, 'Conic Sections')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Vectors' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Vector Algebra'),
                (2, 'Scalar and Vector Products'),
                (3, 'Applications of Vectors')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Statistics and Probability' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Measures of Dispersion'),
                (2, 'Correlation and Regression'),
                (3, 'Probability')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Calculus' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Limits and Continuity'),
                (2, 'Derivatives'),
                (3, 'Applications of Derivatives'),
                (4, 'Integration'),
                (5, 'Applications of Integration')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
        else null;
        end case;
      else
        -- Grade 12 Mathematics chapters per unit
        case v_unit.unit_title
          when 'Algebra' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Permutation and Combination'),
                (2, 'Binomial Theorem'),
                (3, 'Complex Numbers'),
                (4, 'De Moivre Theorem'),
                (5, 'Quadratic Equations'),
                (6, 'Polynomial Equations'),
                (7, 'Inequalities')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Trigonometry' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Inverse Trigonometric Functions'),
                (2, 'General Values and Solutions'),
                (3, 'Properties of Triangles'),
                (4, 'Height and Distance')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Analytic Geometry' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Straight Lines'),
                (2, 'Pair of Straight Lines'),
                (3, 'Circle'),
                (4, 'Conic Sections'),
                (5, 'Three Dimensional Geometry')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Vectors' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Vector Algebra'),
                (2, 'Scalar and Vector Products'),
                (3, 'Vector Triple Product'),
                (4, 'Applications of Vectors')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Statistics and Probability' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Measures of Dispersion'),
                (2, 'Correlation and Regression'),
                (3, 'Probability'),
                (4, 'Random Variables and Distributions')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
          when 'Calculus' then
            for v_chapter in
              select ci.candidate_number as candidate_number, ci.chapter_title as chapter_title
              from (values
                (1, 'Limits and Continuity'),
                (2, 'Derivatives'),
                (3, 'Applications of Derivatives'),
                (4, 'Integration'),
                (5, 'Definite Integrals'),
                (6, 'Applications of Integration'),
                (7, 'Differential Equations')
              ) as ci(candidate_number, chapter_title)
            loop
              v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g'));
              insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
              values (v_subject_id, v_unit.unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
                v_chapter.candidate_number, true, v_unit.unit_sort * 1000 + v_chapter.candidate_number)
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
        else null;
        end case;
      end if;
    end loop;
  end loop;

  raise notice 'Mathematics chapters per unit added for Grade 11 and 12.';
end $$;



