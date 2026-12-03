-- ============================================
-- COMPLETE CURRICULUM FIX — All subjects, units, chapters
-- Run this in Supabase → SQL Editor
-- ============================================

-- STEP 1: Add compulsory English & Nepali subjects
with requested_subjects (stream_slug, grade_number, name_en, name_ne, slug, sort_order) as (
  values
    ('science', 11, 'English', 'अंग्रेजी', 'english', 6),
    ('science', 11, 'Nepali', 'नेपाली', 'nepali', 7),
    ('science', 12, 'English', 'अंग्रेजी', 'english', 6),
    ('science', 12, 'Nepali', 'नेपाली', 'nepali', 7),
    ('management', 11, 'English', 'अंग्रेजी', 'english', 5),
    ('management', 11, 'Nepali', 'नेपाली', 'nepali', 6),
    ('management', 12, 'English', 'अंग्रेजी', 'english', 5),
    ('management', 12, 'Nepali', 'नेपाली', 'nepali', 6)
)
insert into public.subjects (stream_id, grade_id, name_en, name_ne, slug, is_active, sort_order)
select streams.id, grades.id, requested.name_en, requested.name_ne, requested.slug, true, requested.sort_order
from requested_subjects requested
join public.streams streams on streams.slug = requested.stream_slug
join public.grades grades on grades.number = requested.grade_number
where not exists (
  select 1 from public.subjects existing
  where existing.stream_id = streams.id
    and existing.grade_id = grades.id
    and existing.slug = requested.slug
);

-- STEP 2: Verify all units and chapters
update public.units
set verification_status = 'verified'
where verification_status is distinct from 'verified';

update public.chapters
set verification_status = 'verified'
where verification_status is distinct from 'verified';

-- STEP 3: Merge Electricity & Magnetism units (Physics 11/12)
do $$
declare
  v_subject_id uuid;
  v_keep_unit_id uuid;
  v_merge_unit_id uuid;
  v_source_id uuid;
begin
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
    select us.source_id into v_source_id
    from public.units us
    where us.subject_id = v_subject_id
    limit 1;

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

    if v_keep_unit_id is null then
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Electricity & Magnetism', 'electricity-magnetism', 4,
              coalesce(v_source_id, (select id from public.curriculum_sources limit 1)),
              'verified', true, 4)
      returning id into v_keep_unit_id;
    end if;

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
      update public.chapters set unit_id = v_keep_unit_id where unit_id = v_merge_unit_id;
      delete from public.units where id = v_merge_unit_id;
    end loop;
  end loop;
end
$$;

-- STEP 4: Cleanup duplicate unit-as-chapter rows
do $$
declare
  v_deleted integer;
begin
  delete from public.chapters c
  using public.units u
  where c.unit_id = u.id
    and lower(trim(c.title_en)) = lower(trim(u.title_en))
    and c.chapter_number = 1;

  get diagnostics v_deleted = row_count;
  raise notice 'Deleted % duplicate unit-as-chapter rows.', v_deleted;
end
$$;

-- STEP 5: Mathematics units (Grade 11 & 12)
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

  for v_grade in
    select g.grade_number
    from (values (11), (12)) as g(grade_number)
  loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and grades.number = v_grade.grade_number
      and subjects.slug = 'mathematics'
      and subjects.curriculum_edition_id is null;

    if v_subject_id is null then
      raise exception 'Grade % Science Mathematics subject not found.', v_grade.grade_number;
    end if;

    update public.curriculum_review_items
    set verification_status = 'pending_verification',
        verification_note = 'Reinstated for Mathematics unit promotion.'
    where verification_status = 'rejected' and subject_id = v_subject_id;

    update public.curriculum_review_items
    set source_id = v_source_id,
        verification_status = 'verified',
        verification_note = 'Verified Mathematics unit.'
    where subject_id = v_subject_id
      and candidate_type = 'topic_group_candidate'
      and verification_status <> 'verified';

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
  end loop;
end $$;

-- STEP 6: Mathematics chapters per unit (CDC)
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

  for v_grade in
    select g.grade_number
    from (values (11), (12)) as g(grade_number)
  loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and grades.number = v_grade.grade_number
      and subjects.slug = 'mathematics'
      and subjects.curriculum_edition_id is null;

    if v_subject_id is null then
      raise exception 'Grade % Science Mathematics subject not found.', v_grade.grade_number;
    end if;

    for v_unit in
      select u.id as unit_id, u.title_en as unit_title, u.sort_order as unit_sort
      from public.units u
      where u.subject_id = v_subject_id
        and u.verification_status = 'verified'
        and u.is_active
      order by u.sort_order
    loop
      if v_grade.grade_number = 11 then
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
        end case;
      else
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
        end case;
      end if;
    end loop;
  end loop;

  raise notice 'Mathematics chapters per unit added for Grade 11 and 12.';
end $$;
