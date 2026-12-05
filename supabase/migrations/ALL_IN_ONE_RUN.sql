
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
      and grades.number = v_grade
      and subjects.slug = 'mathematics'
      and subjects.curriculum_edition_id is null;

    if v_subject_id is null then
      raise notice 'Grade Science Mathematics subject not found.';
  return;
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
      and grades.number = v_grade
      and subjects.slug = 'mathematics'
      and subjects.curriculum_edition_id is null;

    if v_subject_id is null then
      raise notice 'Grade Science Mathematics subject not found.';
  return;
    end if;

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
    raise notice 'Grade 11 Science Physics subject not found.';
  return;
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
  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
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


-- ============================================
-- Curriculum restructure: Class 11 Chemistry (nepalenotes.com arrangement)
-- 3 units / 17 chapters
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
    and grades.number = 11
    and subjects.slug = 'chemistry'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise notice 'Grade 11 Science Chemistry subject not found.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Chemistry 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: General and Physical Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'General and Physical Chemistry', 'general-and-physical-chemistry', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Foundation and Fundamentals'),(2,'Stoichiometry'),(3,'Atomic Structure'),
      (4,'Classification of Elements and Periodic Table'),(5,'Chemical Bonding and Shapes of Molecules'),
      (6,'Oxidation and Reduction'),(7,'States of Matter'),(8,'Chemical Equilibrium')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Inorganic Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Inorganic Chemistry', 'inorganic-chemistry', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (9,'Chemistry of Non-Metals'),(10,'Chemistry of Metals'),(11,'Bio-inorganic Chemistry')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Organic and Applied Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Organic and Applied Chemistry', 'organic-and-applied-chemistry', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (12,'Basic Concept of Organic Chemistry'),(13,'Fundamental Principles of Organic Chemistry'),
      (14,'Hydrocarbons'),(15,'Aromatic Hydrocarbons'),(16,'Fundamentals of Applied Chemistry'),
      (17,'Modern Chemical Manufactures')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Chemistry restructured: 3 units, 17 chapters.';
end $$;


-- ============================================
-- Curriculum restructure: Class 11 Biology (nepalenotes.com arrangement)
-- 7 units / 33 topics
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
    and grades.number = 11
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise notice 'Grade 11 Science Biology subject not found.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Biology 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Biomolecules & Cell Biology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Biomolecules & Cell Biology', 'biomolecules-and-cell-biology', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Biomolecules'),(2,'Cell'),(3,'Cell Division')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Floral Diversity
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Floral Diversity', 'floral-diversity', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (4,'Introduction to Floral Diversity'),(5,'Fungi'),(6,'Lichen'),(7,'Algae'),
      (8,'Bryophyta'),(9,'Pteridophyta'),(10,'Gymnosperm'),(11,'Angiosperm')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Introductory Microbiology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Introductory Microbiology', 'introductory-microbiology', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (12,'Monera'),(13,'Virus'),(14,'Impacts of Biotechnology in Microbiology')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Ecology and Vegetation
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Ecology and Vegetation', 'ecology-and-vegetation', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (15,'Ecosystem Ecology'),(16,'Ecological Adaptation'),(17,'Ecological Imbalances'),
      (18,'Vegetation'),(19,'Natural Environment')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Introduction and Evolution
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Introduction and Evolution', 'introduction-and-evolution', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (20,'Introduction to Biology'),(21,'Life and Its Origin'),(22,'Evidence of Evolution'),
      (23,'Theories of Evolution'),(24,'Human Evolution')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 6: Faunal Diversity
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Faunal Diversity', 'faunal-diversity', 6, v_source_id, 'verified', true, 6)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (25,'Protista'),(26,'Animalia'),(27,'Detailed Study of Earthworm'),(28,'Detailed Study of Frog')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 7: Environment and Conservation
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Environment and Conservation', 'environment-and-conservation', 7, v_source_id, 'verified', true, 7)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (29,'Animal Adaptation'),(30,'Animal Behavior'),(31,'Environmental Pollution'),
      (32,'Conservation Biology'),(33,'Wildlife')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Biology restructured: 7 units, 33 chapters.';
end $$;


-- ============================================
-- Curriculum restructure: Class 11 Computer Science (nepalenotes.com arrangement)
-- 1 unit / 8 chapters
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
    and grades.number = 11
    and subjects.slug = 'computer-science'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise notice 'Grade 11 Science Computer Science subject not found.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com CS 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Computer Science', 'computer-science', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Computer System'),(2,'Number System, Conversion and Boolean Logic'),
      (3,'Computer Software and Operating System'),(4,'Application Package'),
      (5,'Programming Concepts and Logics'),(6,'Web Technology I'),
      (7,'Multimedia'),(8,'Information Security and Cyber Law')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Computer Science restructured: 1 unit, 8 chapters.';
end $$;


-- ============================================
-- Curriculum restructure: Class 11 Social Studies (nepalenotes.com arrangement)
-- 11 units (each unit = 1 chapter)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_i int;
  v_titles text[] := array[
    'Social Studies and Life Skills Education','Digital Literacy','Life Skills',
    'Development of Human Society','Nepal in the World','World History and Democracy',
    'Caste System and Social Diversity in Nepal','Constitution and Election System',
    'Human Settlement and Population','Economy of Nepal','Health and Healthy Lifestyle'
  ];
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where grades.number = 11
    and subjects.slug = 'social-studies'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Social Studies subject not found, skipping.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Social Studies 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for v_i in 1..array_length(v_titles, 1) loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_titles[v_i], trim(both '-' from regexp_replace(lower(v_titles[v_i]), '[^a-z0-9]+', '-', 'g')), v_i, v_source_id, 'verified', true, v_i)
    returning id into v_unit_id;

    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_titles[v_i]), '[^a-z0-9]+', '-', 'g')) || '-chapter';
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_titles[v_i], v_chapter_slug, 1, true, v_i);
  end loop;

  raise notice 'Class 11 Social Studies restructured: 11 units.';
end $$;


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
    raise notice 'Grade 12 Science Physics subject not found.';
  return;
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

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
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


-- ============================================
-- Curriculum restructure: Class 12 Chemistry (nepalenotes.com arrangement)
-- 4 units / 21 chapters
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
    and subjects.slug = 'chemistry'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise notice 'Grade 12 Science Chemistry subject not found.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Chemistry 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: General and Physical Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'General and Physical Chemistry', 'general-and-physical-chemistry', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Volumetric Analysis'),(2,'Ionic Equilibrium'),(3,'Chemical Kinetics'),
      (4,'Thermodynamics'),(5,'Electrochemistry')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Inorganic Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Inorganic Chemistry', 'inorganic-chemistry', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (6,'Transition Metals'),(7,'Studies of Heavy Metals')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Organic Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Organic Chemistry', 'organic-chemistry', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (8,'Haloalkanes'),(9,'Haloarenes'),(10,'Alcohol'),(11,'Phenols'),(12,'Ethers'),
      (13,'Aldehydes and Ketones'),(14,'Carboxylic Acid and Its Derivatives'),
      (15,'Nitro Compounds'),(16,'Amines'),(17,'Organometallic Compounds')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Applied Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Applied Chemistry', 'applied-chemistry', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (18,'Chemistry in the Service of Mankind'),(19,'Cement'),(20,'Paper and Pulp'),
      (21,'Nuclear Chemistry and Applications of Radioactivity')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Chemistry restructured: 4 units, 21 chapters.';
end $$;


-- ============================================
-- Curriculum restructure: Class 12 Biology (nepalenotes.com arrangement)
-- 2 units / 27 topics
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
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise notice 'Grade 12 Science Biology subject not found.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Biology 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Botany
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Botany', 'botany', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Plant Anatomy'),(2,'Water Relation'),(3,'Photosynthesis'),(4,'Respiration'),
      (5,'Plant Hormones'),(6,'Plant Growth and Movement'),(7,'Genetic Materials'),
      (8,'Mendelian Genetics'),(9,'Linkage and Crossing Over'),(10,'Mutation and Polyploidy'),
      (11,'Embryology'),(12,'Biotechnology')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Zoology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Zoology', 'zoology', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (13,'Introduction and Types of Animal Tissues'),(14,'Gametogenesis'),(15,'Development of Frog'),
      (16,'Digestive System'),(17,'Respiratory System'),(18,'Circulatory System'),
      (19,'Excretory System'),(20,'Nervous System'),(21,'Sense Organs'),(22,'Endocrinology'),
      (23,'Reproductive System'),(24,'Human Population'),(25,'Health Disorders'),
      (26,'Application of Zoology'),(27,'Microbial Diseases and Application of Microbiology')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Biology restructured: 2 units, 27 chapters.';
end $$;


-- ============================================
-- Curriculum restructure: Class 12 Mathematics (nepalenotes.com arrangement)
-- 9 units / 22 chapters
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
    and subjects.slug = 'mathematics'
    and subjects.curriculum_edition_id is null;

  if v_subject_id is null then
    raise notice 'Grade 12 Science Mathematics subject not found.';
  return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'nepalenotes.com Mathematics 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Algebra
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Algebra', 'algebra', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Permutation and Combination'),(2,'Binomial Theorem'),(3,'Elementary Group Theory'),
      (4,'Complex Numbers'),(5,'Quadratic Equations'),(6,'Sequence and Series'),
      (7,'Matrix-Based System of Linear Equations')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Trigonometry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Trigonometry', 'trigonometry', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (8,'Inverse Circular Functions'),(9,'Trigonometric Equations and General Values')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Analytical Geometry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Analytical Geometry', 'analytical-geometry', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (10,'Conic Section'),(11,'Co-ordinates in Space')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Vectors
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Vectors', 'vectors', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (12,'Product of Vectors')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Statistics and Probability
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Statistics and Probability', 'statistics-and-probability', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (13,'Correlation and Regression'),(14,'Probability')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 6: Calculus
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Calculus', 'calculus', 6, v_source_id, 'verified', true, 6)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (15,'Derivatives'),(16,'Anti-Derivatives'),(17,'Differential Equations')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 7: Computational Methods
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Computational Methods', 'computational-methods', 7, v_source_id, 'verified', true, 7)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (18,'Linear Programming Problems'),(19,'System of Linear Equations')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 8: Mechanics
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mechanics', 'mechanics', 8, v_source_id, 'verified', true, 8)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (20,'Parallel Forces'),(21,'Dynamics')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 9: Mathematics for Economics and Finance
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Mathematics for Economics and Finance', 'mathematics-for-economics-and-finance', 9, v_source_id, 'verified', true, 9)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (22,'Mathematics for Economics and Finance')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Mathematics restructured: 9 units, 22 chapters.';
end $$;













-- ============================================
-- MANAGEMENT SUBJECTS (Accountancy, Economics, Business Studies, Business Mathematics)
-- ============================================

-- ============================================
-- Curriculum restructure: Class 11 Accountancy (NEB 2076)
-- 23 chapters (single unit, matching NEB chapter list)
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
  where grades.number = 11
    and subjects.slug = 'accountancy'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Accountancy subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Accountancy 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Accountancy', 'accountancy', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Book Keeping and Accounting'),(2,'GAAP'),(3,'Double entry system and accounting equation'),
      (4,'Books of original entry - Journal'),(5,'Subsidiary books'),(6,'Ledger accounts'),
      (7,'Cash book'),(8,'Trial balance'),(9,'Modern banking system and bank reconciliation statement'),
      (10,'Journal proper and adjusted trial balance'),(11,'Accounting errors'),(12,'Accounting for fixed assets'),
      (13,'Reserve and provisions'),(14,'Capital and revenue concept'),(15,'Final accounts'),
      (16,'Financial statements'),(17,'Accounting for non profit organizations'),
      (18,'Accounting for incomplete records'),(19,'Government accounting'),(20,'Journal voucher'),
      (21,'Bank cash book'),(22,'Budget sheet'),(23,'Expenditure reports')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Accountancy restructured: 1 unit, 23 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 12 Accountancy (NEB 2076)
-- 17 chapters (single unit, matching NEB chapter list)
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
  where grades.number = 12
    and subjects.slug = 'accountancy'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Accountancy subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Accountancy 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Accountancy', 'accountancy', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Company Accounts'),(2,'Issue of Shares'),(3,'Debentures'),
      (4,'Partnership Accounts'),(5,'Admission of a Partner'),(6,'Retirement of a Partner'),
      (7,'Death of a Partner'),(8,'Dissolution of Partnership Firm'),(9,'Financial Statements'),
      (10,'Financial Statement Analysis'),(11,'Ratio Analysis'),(12,'Cash Flow Statement'),
      (13,'Cost Accounting'),(14,'Cost Sheet'),(15,'Inventory and Material Control'),
      (16,'Labour Cost'),(17,'Overhead Cost')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Accountancy restructured: 1 unit, 17 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 11 Economics (NEB 2076)
-- 13 chapters (single unit, matching NEB chapter list)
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
  where grades.number = 11
    and subjects.slug = 'economics'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Economics subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Economics 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Economics', 'economics', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Agriculture'),(2,'Basic Concept'),(3,'Consumers Behavior'),
      (4,'Differential Calculus: Simple'),(5,'Use of Mathematics in Economics'),
      (6,'Introduction to Macro Economics'),(7,'Money and Inflation'),
      (8,'National Income Accounting'),(9,'Natural Resources of Nepal'),
      (10,'Review of Economy of Nepal'),(11,'Theory of Production'),
      (12,'Economy of Nepal: Industries, Tourism, Transport and Communication'),
      (13,'Microeconomics: Demand, Supply and Elasticity')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Economics restructured: 1 unit, 13 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 12 Economics (NEB 2076)
-- 16 chapters (single unit, matching NEB chapter list)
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
  where grades.number = 12
    and subjects.slug = 'economics'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Economics subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Economics 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Economics', 'economics', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Basic Concept of Economics and Allocation of Resources'),
      (2,'Market and Revenue Curves'),(3,'Cost Curves'),
      (4,'Theory of Price and Output Determination'),(5,'Factor Pricing'),
      (6,'Banking and Monetary Policy'),(7,'Government Finance'),
      (8,'International Trade'),(9,'Poverty, Inequality, Unemployment and Human Resource'),
      (10,'Nepalese Foreign Trade and Foreign Employment'),
      (11,'Development Planning in Nepal'),(12,'Sustainable Development Goals and Nepal'),
      (13,'Introduction to Statistics'),(14,'Data Collection'),
      (15,'Measures of Dispersion'),(16,'Index Numbers')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Economics restructured: 1 unit, 16 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 11 Business Studies (NEB 2076)
-- 8 chapters (single unit, matching NEB chapter list)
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
  where grades.number = 11
    and subjects.slug = 'business-studies'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Business Studies subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Business Studies 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Business Studies', 'business-studies', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Introduction to Business'),(2,'Business Idea'),(3,'Resource Mobilization'),
      (4,'Forms of Business Ownership'),(5,'Business Ethics and Social Responsibility'),
      (6,'Risk and Insurance'),(7,'Taxation'),(8,'Office Management')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Business Studies restructured: 1 unit, 8 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 12 Business Studies (NEB 2076)
-- 10 chapters (single unit, matching NEB chapter list)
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
  where grades.number = 12
    and subjects.slug = 'business-studies'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Business Studies subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Business Studies 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Business Studies', 'business-studies', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Nature of Management'),(2,'Classical Management Perspective'),
      (3,'Planning and Decision Making'),(4,'Organizing'),(5,'Leading'),
      (6,'Controlling'),(7,'Other Management Functions'),(8,'Contemporary Issues on Management'),
      (9,'Business Letter Writing'),(10,'Business Plan')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Business Studies restructured: 1 unit, 10 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 11 Business Mathematics (NEB 2076)
-- 6 units (matching NEB syllabus structure)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit record;
  v_chapter record;
  v_unit_id uuid;
  v_chapter_slug text;
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where grades.number = 11
    and subjects.slug = 'business-mathematics'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Business Mathematics subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Business Mathematics 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for v_unit in
    select ci.n as n, ci.t as t from (values
      (1,'Algebra'),(2,'Calculus'),(3,'Financial Mathematics'),
      (4,'Linear Programming Problem'),(5,'Statistics'),(6,'Probability')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_unit.t, trim(both '-' from regexp_replace(lower(v_unit.t), '[^a-z0-9]+', '-', 'g')), v_unit.n, v_source_id, 'verified', true, v_unit.n)
    returning id into v_unit_id;

    -- Insert one representative chapter per unit (NEB syllabus provides unit-level structure)
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_unit.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_unit.t, v_chapter_slug, 1, true, 1);
  end loop;

  raise notice 'Class 11 Business Mathematics restructured: 6 units, 6 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 12 Business Mathematics (NEB 2076)
-- 6 units (matching NEB syllabus structure)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit record;
  v_unit_id uuid;
  v_chapter_slug text;
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where grades.number = 12
    and subjects.slug = 'business-mathematics'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Business Mathematics subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Business Mathematics 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  for v_unit in
    select ci.n as n, ci.t as t from (values
      (1,'Algebra'),(2,'Calculus'),(3,'Financial Mathematics'),
      (4,'Linear Programming Problem'),(5,'Statistics'),(6,'Probability')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_unit.t, trim(both '-' from regexp_replace(lower(v_unit.t), '[^a-z0-9]+', '-', 'g')), v_unit.n, v_source_id, 'verified', true, v_unit.n)
    returning id into v_unit_id;

    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_unit.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_unit.t, v_chapter_slug, 1, true, 1);
  end loop;

  raise notice 'Class 12 Business Mathematics restructured: 6 units, 6 chapters.';
end $$;


-- ============================================
-- Curriculum restructure: Class 12 Computer Science (NEB 2076)
-- 7 units, 76 chapters
-- ============================================

-- ============================================
-- Curriculum restructure: Class 12 Computer Science (NEB 2076)
-- 7 units (rebuild from 72 sub-topic rows)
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
  where grades.number = 12
    and subjects.slug = 'computer-science'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Computer Science subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB CS 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Database Management System
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Database Management System (DBMS)', 'database-management-system', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Introduction to data, database, Database system, DBMS'),
      (2,'Field, Record, Objects, Primary Key, Alternate key, Candidate key'),
      (3,'Advantages of using DBMS'),
      (4,'DDL (Data Definition Language) and DML (Data Manipulation Language)'),
      (5,'Database Model: Network Model, Hierarchical Model, Relational database model'),
      (6,'Concept of Normalization: 1NF, 2NF, 3NF'),
      (7,'Centralized Vs. Distributed Database'),
      (8,'Database Security')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Data Communication and Networking
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Data Communication and Networking', 'data-communication-and-networking', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Basic elements of Communication System'),
      (2,'Concept of Communication System'),
      (3,'Block Diagram of communication System /Model'),
      (4,'Elements of Data Communication/Transmission'),
      (5,'Simplex, Half duplex and Full duplex communication mode'),
      (6,'Concept of LAN and WAN'),
      (7,'Transmission Medium: Guided and Unguided'),
      (8,'Transmission impairments terminology'),
      (9,'Basic concept of Networks Architecture: Client-Server and Peer-to-peer'),
      (10,'Some Basic Terms and Tool Used in Computer Network'),
      (11,'Network Tool: Packet tracer, Remote Login'),
      (12,'Network Connecting Devices: NIC, Modem, router, switch'),
      (13,'Network Topologies: Bus, Ring and star topology'),
      (14,'Basic Concept OSI Reference Model'),
      (15,'Internet Protocol Addressing')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Web Technology II
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Web Technology II', 'web-technology-ii', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Introduction'),
      (2,'Server side and Client Side Scripting'),
      (3,'Introduction of internet technology'),
      (4,'Adding Java script to HTML page'),
      (5,'Java script fundamental'),
      (6,'Java Script Data types'),
      (7,'Variables and operators'),
      (8,'Functions and control structure'),
      (9,'Object based programming with Java Script and Event handling'),
      (10,'Image, event and form objects'),
      (11,'Form validation, JQuery'),
      (12,'Server Side Scripting using PHP'),
      (13,'Introduction to PHP: Hardware and Software Requirements'),
      (14,'Object oriented programming with server side scripting'),
      (15,'Basic PHP syntax'),
      (16,'PHP data types'),
      (17,'Basic Programming in PHP'),
      (18,'Operators (Arithmetic, logical, comparison, operator precedence)'),
      (19,'Variables Manipulation'),
      (20,'Database Connectivity'),
      (21,'Connecting server side script to database'),
      (22,'Making SQL queries'),
      (23,'Fetching data sets getting data about data'),
      (24,'Creating SQL database with server side scripting'),
      (25,'Displaying queries in tables')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Programming in C
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Programming in C', 'programming-in-c', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Review of C programming concept'),
      (2,'Functions'),
      (3,'Concept of library and user defined functions and advantages'),
      (4,'Function definition, prototype, call and return statements'),
      (5,'Accessing a Function by passing values'),
      (6,'Concept of storage: automatic and external'),
      (7,'Concept of Recursion: factorial and Fibonacci problems'),
      (8,'Structures and Unions'),
      (9,'Structure: Definition, Declaration, Initialization and Size of Structure'),
      (10,'Accessing member of structure'),
      (11,'Array of structure'),
      (12,'Union: Definition, Declaration'),
      (13,'Difference between union and structure'),
      (14,'Pointers'),
      (15,'Definition of Pointer'),
      (16,'Address (&) and indirection (*) operator'),
      (17,'Pointer Expression and Assignment'),
      (18,'Call by values and call by reference'),
      (19,'Working with Files'),
      (20,'Concept of Data File'),
      (21,'Sequential and Random File'),
      (22,'File manipulation function'),
      (23,'Opening, Reading, Writing and Appending data file')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Object-Oriented Programming (OOP)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Object-Oriented Programming (OOP)', 'object-oriented-programming', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Programming paradigms: procedural, structural and object oriented'),
      (2,'Features of OOP: Class, Object, Polymorphism and Inheritance'),
      (3,'Advantages of OOP'),
      (4,'Application of OOP')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 6: Software Process Model (SPM)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Software Process Model (SPM)', 'software-process-model', 6, v_source_id, 'verified', true, 6)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Software Project Concept'),
      (2,'Concept of software development process'),
      (3,'Concept SDLC life cycle'),
      (4,'System Analyst Vs Software Engineer'),
      (5,'Requirement Collection Methods'),
      (6,'Concept of system design'),
      (7,'Software and quality'),
      (8,'Software development model: waterfall, prototype, agile')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 7: Recent Trends in Technology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Recent Trends in Technology', 'recent-trends-in-technology', 7, v_source_id, 'verified', true, 7)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Concept of Artificial Intelligence (AI) and Robotics'),
      (2,'Concept of Cloud Computing'),
      (3,'Concept of Big Data'),
      (4,'Concept of Virtual Reality'),
      (5,'Concept of e-com, e-medicine, e-gov'),
      (6,'Concept of Mobile Computing'),
      (7,'Concept of Internet of things (IoT)')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Computer Science restructured: 7 units, 76 chapters.';
end $$;


-- ============================================
-- English & Nepali (Compulsory) � Classes 11 & 12
-- ============================================

-- ============================================
-- Curriculum restructure: Class 11 English (NEB 2076)
-- 20 Language Development units + 4 Literature units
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
  where grades.number = 11
    and subjects.slug = 'english'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 English subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Language Development units (20)
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Education and Humanity'),(2,'Communication'),(3,'Media and Society'),
      (4,'History and Culture'),(5,'Life and Love'),(6,'Health and Exercise'),
      (7,'Ecology and Development'),(8,'Humour and Satire'),(9,'Democracy and Human Rights'),
      (10,'Home Life and Family Relationship'),(11,'Arts and Creation'),(12,'Fantasy'),
      (13,'Career and Entrepreneurship'),(14,'Power and Politics'),(15,'War and Peace'),
      (16,'Critical Thinking'),(17,'Globalization and Diaspora'),(18,'Immigration and Identity'),
      (19,'Travel and Tourism'),(20,'Science and Technology')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
    returning id into v_unit_id;
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
  end loop;

  -- Literature units (4)
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (21,'Short Stories'),(22,'Poems'),(23,'Essays'),(24,'One Act Plays')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
    returning id into v_unit_id;
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
  end loop;

  raise notice 'Class 11 English restructured: 24 units, 24 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 12 English (NEB 2076)
-- 20 Language Development units + 4 Literature units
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
  where grades.number = 12
    and subjects.slug = 'english'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 English subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Language Development units (20)
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Critical Thinking'),(2,'Family'),(3,'Sports'),(4,'Technology'),
      (5,'Education'),(6,'Money and Economy'),(7,'Humour'),(8,'Human Culture'),
      (9,'Ecology and Environment'),(10,'Career Opportunities'),(11,'Hobbies'),
      (12,'Animal World'),(13,'History'),(14,'Human Rights'),(15,'Leisure and Entertainment'),
      (16,'Fantasy'),(17,'War and Peace'),(18,'Music and Creation'),
      (19,'Migration and Diaspora'),(20,'Power and Politics')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
    returning id into v_unit_id;
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
  end loop;

  -- Literature units (4)
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (21,'Short Stories'),(22,'Poems'),(23,'Essays'),(24,'One-act Plays')
    ) as ci(n,t)
  loop
    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
    returning id into v_unit_id;
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
  end loop;

  raise notice 'Class 12 English restructured: 24 units, 24 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 11 Nepali (NEB 2076)
-- 16 chapters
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
  where grades.number = 11
    and subjects.slug = 'nepali'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 11 Nepali subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Nepali 11')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Nepali', 'nepali', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Bir Purkha'),(2,'Gauko Maya'),(3,'Sanskritiko Naya Yatra'),(4,'Yogmaya'),
      (5,'Sathi Lai Chithi'),(6,'Tyo Feri Farkala?'),(7,'Paryaparyatan ka Sambhavana ra Aayam'),
      (8,'Lau Aayo Taja Khabar'),(9,'Safalta Ko Katha'),(10,'Krishishala Ma Ek Din'),
      (11,'Rara Bhraman'),(12,'Jalsrot Ra Urja'),(13,'Vyakaran'),(14,'Byabaharik Lekhan'),
      (15,'Sirjanatmak Lekhan Ra Nibandha'),(16,'Sunai Ra Bolai Sip')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 11 Nepali restructured: 1 unit, 16 chapters.';
end $$;
-- ============================================
-- Curriculum restructure: Class 12 Nepali (NEB 2076)
-- 16 chapters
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
  where grades.number = 12
    and subjects.slug = 'nepali'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Nepali subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Nepali 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Nepali', 'nepali', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;

  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Aamako Sapana'),(2,'Birahini Damayanti'),(3,'Ghanaghasyako Ukalo Katda'),
      (4,'Byabasayik Patra'),(5,'Ek Chihan'),(6,'Stephen William Hawking'),
      (7,'Hamilai Bolaunchan Himchuli'),(8,'Matritwa'),(9,'Gorkhe'),(10,'Nepali Pahichan'),
      (11,'Sahakari'),(12,'Jeevan Marga'),(13,'Vyakaran'),(14,'Byabaharik Lekhan'),
      (15,'Sirjanatmak Lekhan Ra Nibandha'),(16,'Sunai Ra Bolai Sip')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Nepali restructured: 1 unit, 16 chapters.';
end $$;


-- ============================================
-- Fix: English subjects with non-null curriculum_edition_id
-- ============================================

-- Fix: English subjects may have non-null curriculum_edition_id
-- Re-run English restructuring without the curriculum_edition_id filter

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_grade integer;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English fix')
    returning id into v_source_id;
  end if;

  for v_grade in
    select g.grade_number from (values (11), (12)) as g(grade_number)
  loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where grades.number = v_grade
      and subjects.slug = 'english'
    limit 1;

    if v_subject_id is null then
      raise notice 'Grade % English subject not found, skipping.', v_grade;
      continue;
    end if;

    update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
    delete from public.chapters where subject_id = v_subject_id;
    delete from public.units where subject_id = v_subject_id;

    if v_grade = 11 then
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Education and Humanity'),(2,'Communication'),(3,'Media and Society'),
          (4,'History and Culture'),(5,'Life and Love'),(6,'Health and Exercise'),
          (7,'Ecology and Development'),(8,'Humour and Satire'),(9,'Democracy and Human Rights'),
          (10,'Home Life and Family Relationship'),(11,'Arts and Creation'),(12,'Fantasy'),
          (13,'Career and Entrepreneurship'),(14,'Power and Politics'),(15,'War and Peace'),
          (16,'Critical Thinking'),(17,'Globalization and Diaspora'),(18,'Immigration and Identity'),
          (19,'Travel and Tourism'),(20,'Science and Technology'),
          (21,'Short Stories'),(22,'Poems'),(23,'Essays'),(24,'One Act Plays')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
      end loop;
    else
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Critical Thinking'),(2,'Family'),(3,'Sports'),(4,'Technology'),
          (5,'Education'),(6,'Money and Economy'),(7,'Humour'),(8,'Human Culture'),
          (9,'Ecology and Environment'),(10,'Career Opportunities'),(11,'Hobbies'),
          (12,'Animal World'),(13,'History'),(14,'Human Rights'),(15,'Leisure and Entertainment'),
          (16,'Fantasy'),(17,'War and Peace'),(18,'Music and Creation'),
          (19,'Migration and Diaspora'),(20,'Power and Politics'),
          (21,'Short Stories'),(22,'Poems'),(23,'Essays'),(24,'One-act Plays')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
      end loop;
    end if;

    raise notice 'Grade % English restructured: 24 units.', v_grade;
  end loop;
end $$;


-- ============================================
-- Fix: English literature chapters with actual titles
-- ============================================

-- Fix: English literature chapters should use actual titles, not generic unit names

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_grade integer;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English fix 2')
    returning id into v_source_id;
  end if;

  for v_grade in
    select g.grade_number from (values (11), (12)) as g(grade_number)
  loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where grades.number = v_grade
      and subjects.slug = 'english'
    limit 1;

    if v_subject_id is null then
      raise notice 'Grade % English subject not found, skipping.', v_grade;
      continue;
    end if;

    update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
    delete from public.chapters where subject_id = v_subject_id;
    delete from public.units where subject_id = v_subject_id;

    if v_grade = 11 then
      -- 20 Language Development units
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Education and Humanity'),(2,'Communication'),(3,'Media and Society'),
          (4,'History and Culture'),(5,'Life and Love'),(6,'Health and Exercise'),
          (7,'Ecology and Development'),(8,'Humour and Satire'),(9,'Democracy and Human Rights'),
          (10,'Home Life and Family Relationship'),(11,'Arts and Creations'),(12,'Fantasy'),
          (13,'Career and Entrepreneurship'),(14,'Power and Politics'),(15,'War and Peace'),
          (16,'Critical Thinking'),(17,'Globalisation and Diaspora'),(18,'Immigration and Identity'),
          (19,'Travel and Tourism'),(20,'Science and Technology')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
      end loop;

      -- Short Stories unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Short Stories', 'short-stories', 21, v_source_id, 'verified', true, 21)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'The Selfish Giant'),(2,'The Oval Portrait'),(3,'God Sees the Truth but Waits'),
          (4,'The Wish'),(5,'Civil Peace'),(6,'Two Little Soldiers'),(7,'An Astrologer''s Day')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Poems unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Poems', 'poems', 22, v_source_id, 'verified', true, 22)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Corona Says'),(2,'A Red, Red Rose'),(3,'All the World''s a Stage'),
          (4,'Who are you, little i?'),(5,'The Gift in Wartime')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Essays unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Essays', 'essays', 23, v_source_id, 'verified', true, 23)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Sharing Tradition'),(2,'How to Live Before You Die'),(3,'What I Require from Life'),
          (4,'What is Poverty?'),(5,'Scientific Research is a Token of Humankind''s Survival')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- One Act Plays unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'One Act Plays', 'one-act-plays', 24, v_source_id, 'verified', true, 24)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Trifles'),(2,'A Sunny Morning'),(3,'Refund')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

    else
      -- Class 12: 20 Language Development units
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Critical Thinking'),(2,'Family'),(3,'Sports'),(4,'Technology'),
          (5,'Education'),(6,'Money and Economy'),(7,'Humour'),(8,'Human Culture'),
          (9,'Ecology and Environment'),(10,'Career Opportunities'),(11,'Hobbies'),
          (12,'Animal World'),(13,'History'),(14,'Human Rights'),(15,'Leisure and Entertainment'),
          (16,'Fantasy'),(17,'War and Peace'),(18,'Music and Creation'),
          (19,'Migration and Diaspora'),(20,'Power and Politics')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
      end loop;

      -- Short Stories
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Short Stories', 'short-stories', 21, v_source_id, 'verified', true, 21)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Neighbours'),(2,'A Respectable Woman'),(3,'A Devoted Son'),
          (4,'The Treasure in the Forest'),(5,'My Old Home'),
          (6,'The Half-closed Eyes of the Buddha and the Slowly Sinking Sun'),
          (7,'A Very Old Man with Enormous Wings')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Poems
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Poems', 'poems', 22, v_source_id, 'verified', true, 22)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'A Day'),(2,'Every Morning I Wake'),(3,'I Was My Own Route'),
          (4,'The Awakening Age'),(5,'Soft Storm')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Essays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Essays', 'essays', 23, v_source_id, 'verified', true, 23)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'On Libraries'),(2,'Marriage as a Social Institution'),(3,'Knowledge and Wisdom'),
          (4,'Humility'),(5,'Human Rights and the Age of Inequality')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- One Act Plays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'One Act Plays', 'one-act-plays', 24, v_source_id, 'verified', true, 24)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'A Matter of Husbands'),(2,'Facing Death'),(3,'The Bull')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;
    end if;

    raise notice 'Grade % English restructured with actual chapter titles.', v_grade;
  end loop;
end $$;


-- ============================================
-- Fix: Global sort_order for chapters
-- ============================================

-- Fix: Global sort_order for chapters so units display in correct order
-- Sets sort_order = unit_sort_order * 100 + chapter_number

do $$
declare
  v_updated integer;
begin
  update public.chapters c
  set sort_order = u.sort_order * 100 + c.chapter_number
  from public.units u
  where c.unit_id = u.id;

  get diagnostics v_updated = row_count;
  raise notice 'Updated sort_order for % chapters.', v_updated;
end $$;



-- ============================================
-- Fix: English for ALL streams (science + management)
-- ============================================

-- Fix: Process ALL English subjects (both science and management streams)

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_grade integer;
  v_rec record;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English all streams')
    returning id into v_source_id;
  end if;

  for v_rec in
    select subjects.id as sid, grades.number as gnum
    from public.subjects
    join public.grades on grades.id = subjects.grade_id
    where subjects.slug = 'english'
    order by grades.number, subjects.id
  loop
    v_subject_id := v_rec.sid;
    v_grade := v_rec.gnum;
    update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
    delete from public.chapters where subject_id = v_subject_id;
    delete from public.units where subject_id = v_subject_id;

    if v_grade = 11 then
      -- 20 Language Development units
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Education and Humanity'),(2,'Communication'),(3,'Media and Society'),
          (4,'History and Culture'),(5,'Life and Love'),(6,'Health and Exercise'),
          (7,'Ecology and Development'),(8,'Humour and Satire'),(9,'Democracy and Human Rights'),
          (10,'Home Life and Family Relationship'),(11,'Arts and Creations'),(12,'Fantasy'),
          (13,'Career and Entrepreneurship'),(14,'Power and Politics'),(15,'War and Peace'),
          (16,'Critical Thinking'),(17,'Globalisation and Diaspora'),(18,'Immigration and Identity'),
          (19,'Travel and Tourism'),(20,'Science and Technology')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, v_chapter.n * 100 + 1);
      end loop;

      -- Short Stories
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Short Stories', 'short-stories', 21, v_source_id, 'verified', true, 21)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'The Selfish Giant'),(2,'The Oval Portrait'),(3,'God Sees the Truth but Waits'),
          (4,'The Wish'),(5,'Civil Peace'),(6,'Two Little Soldiers'),(7,'An Astrologer''s Day')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 21 * 100 + v_chapter.n);
      end loop;

      -- Poems
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Poems', 'poems', 22, v_source_id, 'verified', true, 22)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Corona Says'),(2,'A Red, Red Rose'),(3,'All the World''s a Stage'),
          (4,'Who are you, little i?'),(5,'The Gift in Wartime')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 22 * 100 + v_chapter.n);
      end loop;

      -- Essays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Essays', 'essays', 23, v_source_id, 'verified', true, 23)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Sharing Tradition'),(2,'How to Live Before You Die'),(3,'What I Require from Life'),
          (4,'What is Poverty?'),(5,'Scientific Research is a Token of Humankind''s Survival')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 23 * 100 + v_chapter.n);
      end loop;

      -- One Act Plays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'One Act Plays', 'one-act-plays', 24, v_source_id, 'verified', true, 24)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Trifles'),(2,'A Sunny Morning'),(3,'Refund')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 24 * 100 + v_chapter.n);
      end loop;

    else
      -- Class 12: 20 Language Development units
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Critical Thinking'),(2,'Family'),(3,'Sports'),(4,'Technology'),
          (5,'Education'),(6,'Money and Economy'),(7,'Humour'),(8,'Human Culture'),
          (9,'Ecology and Environment'),(10,'Career Opportunities'),(11,'Hobbies'),
          (12,'Animal World'),(13,'History'),(14,'Human Rights'),(15,'Leisure and Entertainment'),
          (16,'Fantasy'),(17,'War and Peace'),(18,'Music and Creation'),
          (19,'Migration and Diaspora'),(20,'Power and Politics')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, v_chapter.n * 100 + 1);
      end loop;

      -- Short Stories
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Short Stories', 'short-stories', 21, v_source_id, 'verified', true, 21)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Neighbours'),(2,'A Respectable Woman'),(3,'A Devoted Son'),
          (4,'The Treasure in the Forest'),(5,'My Old Home'),
          (6,'The Half-closed Eyes of the Buddha and the Slowly Sinking Sun'),
          (7,'A Very Old Man with Enormous Wings')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 21 * 100 + v_chapter.n);
      end loop;

      -- Poems
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Poems', 'poems', 22, v_source_id, 'verified', true, 22)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'A Day'),(2,'Every Morning I Wake'),(3,'I Was My Own Route'),
          (4,'The Awakening Age'),(5,'Soft Storm')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 22 * 100 + v_chapter.n);
      end loop;

      -- Essays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Essays', 'essays', 23, v_source_id, 'verified', true, 23)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'On Libraries'),(2,'Marriage as a Social Institution'),(3,'Knowledge and Wisdom'),
          (4,'Humility'),(5,'Human Rights and the Age of Inequality')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 23 * 100 + v_chapter.n);
      end loop;

      -- One Act Plays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'One Act Plays', 'one-act-plays', 24, v_source_id, 'verified', true, 24)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'A Matter of Husbands'),(2,'Facing Death'),(3,'The Bull')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, 24 * 100 + v_chapter.n);
      end loop;
    end if;

    raise notice 'Grade % English subject % restructured.', v_grade, v_subject_id;
  end loop;

  raise notice 'All English subjects restructured (all streams).';
end $$;


-- ============================================
-- Fix: Nepali for ALL streams (science + management)
-- ============================================

-- Fix: Nepali subjects with non-null curriculum_edition_id (all streams)

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_grade integer;
  v_rec record;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB Nepali all streams')
    returning id into v_source_id;
  end if;

  for v_rec in
    select subjects.id as sid, grades.number as gnum
    from public.subjects
    join public.grades on grades.id = subjects.grade_id
    where subjects.slug = 'nepali'
    order by grades.number, subjects.id
  loop
    v_subject_id := v_rec.sid;
    v_grade := v_rec.gnum;

    update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
    delete from public.chapters where subject_id = v_subject_id;
    delete from public.units where subject_id = v_subject_id;

    insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
    values (v_subject_id, 'Nepali', 'nepali', 1, v_source_id, 'verified', true, 1)
    returning id into v_unit_id;

    if v_grade = 11 then
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Bir Purkha'),(2,'Gauko Maya'),(3,'Sanskritiko Naya Yatra'),(4,'Yogmaya'),
          (5,'Sathi Lai Chithi'),(6,'Tyo Feri Farkala?'),(7,'Paryaparyatan ka Sambhavana ra Aayam'),
          (8,'Lau Aayo Taja Khabar'),(9,'Safalta Ko Katha'),(10,'Krishishala Ma Ek Din'),
          (11,'Rara Bhraman'),(12,'Jalsrot Ra Urja'),(13,'Vyakaran'),(14,'Byabaharik Lekhan'),
          (15,'Sirjanatmak Lekhan Ra Nibandha'),(16,'Sunai Ra Bolai Sip')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;
    else
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Aamako Sapana'),(2,'Birahini Damayanti'),(3,'Ghanaghasyako Ukalo Katda'),
          (4,'Byabasayik Patra'),(5,'Ek Chihan'),(6,'Stephen William Hawking'),
          (7,'Hamilai Bolaunchan Himchuli'),(8,'Matritwa'),(9,'Gorkhe'),(10,'Nepali Pahichan'),
          (11,'Sahakari'),(12,'Jeevan Marga'),(13,'Vyakaran'),(14,'Byabaharik Lekhan'),
          (15,'Sirjanatmak Lekhan Ra Nibandha'),(16,'Sunai Ra Bolai Sip')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;
    end if;

    raise notice 'Grade % Nepali subject % restructured.', v_grade, v_subject_id;
  end loop;

  raise notice 'All Nepali subjects restructured (all streams).';
end $$;


-- ============================================
-- Fix: Nepali chapter title_ne (Devanagari)
-- ============================================

-- Fix: Set Nepali titles (title_ne) for Nepali subject chapters

do $$
declare
  v_subject_id uuid;
  v_rec record;
begin
  for v_rec in
    select subjects.id as sid
    from public.subjects
    where subjects.slug = 'nepali'
  loop
    v_subject_id := v_rec.sid;

    -- Update title_ne for Class 11 Nepali chapters
    update public.chapters set title_ne = case slug
      when 'bir-purkha' then 'वीर पुर्खा'
      when 'gauko-maya' then 'गाउँको माया'
      when 'sanskritiko-naya-yatra' then 'संस्कृतिको नयाँ यात्रा'
      when 'yogmaya' then 'योगमाया'
      when 'sathi-lai-chithi' then 'साथीलाई चिठी'
      when 'tyo-feri-farkala' then 'त्यो फेरि फर्कला ?'
      when 'paryaparyatan-ka-sambhavana-ra-aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
      when 'lau-aayo-taja-khabar' then 'लौ आयो ताजा खबर'
      when 'safalta-ko-katha' then 'सफलताको कथा'
      when 'krishishala-ma-ek-din' then 'कृषिशालामा एक दिन'
      when 'rara-bhraman' then 'रारा भ्रमण'
      when 'jalsrot-ra-urja' then 'जलस्रोत र ऊर्जा'
      when 'vyakaran' then 'व्याकरण'
      when 'byabaharik-lekhan' then 'व्यावहारिक लेखन'
      when 'sirjanatmak-lekhan-ra-nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
      when 'sunai-ra-bolai-sip' then 'सुनाइ र बोलाइ सिप'
      when 'aamako-sapana' then 'आमाको सपना'
      when 'birahini-damayanti' then 'विरहिणी दमयन्ती'
      when 'ghanaghasyako-ukalo-katda' then 'घनघस्याको उकालो काट्दा'
      when 'byabasayik-patra' then 'व्यावसायिक पत्र'
      when 'ek-chihan' then 'एक चिहान'
      when 'stephen-william-hawking' then 'स्टिफन विलियम हकिङ'
      when 'hamilai-bolaunchan-himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
      when 'matritwa' then 'मातृत्व'
      when 'gorkhe' then 'गोर्खे'
      when 'nepali-pahichan' then 'नेपाली पहिचान'
      when 'sahakari' then 'सहकारी'
      when 'jeevan-marga' then 'जीवन मार्ग'
      else title_ne
    end
    where subject_id = v_subject_id;

    -- Also set title_ne on units
    update public.units set title_ne = 'नेपाली' where subject_id = v_subject_id and title_ne is null;
  end loop;

  raise notice 'Nepali chapter titles (title_ne) updated.';
end $$;


-- ============================================
-- Fix: Nepali chapters in Devanagari (both title_en and title_ne)
-- ============================================

-- Fix: Set BOTH title_en and title_ne to Devanagari for Nepali chapters

do $$
declare
  v_subject_id uuid;
  v_rec record;
begin
  for v_rec in
    select subjects.id as sid
    from public.subjects
    where subjects.slug = 'nepali'
  loop
    v_subject_id := v_rec.sid;

    update public.chapters set 
      title_en = case slug
        when 'bir-purkha' then 'वीर पुर्खा'
        when 'gauko-maya' then 'गाउँको माया'
        when 'sanskritiko-naya-yatra' then 'संस्कृतिको नयाँ यात्रा'
        when 'yogmaya' then 'योगमाया'
        when 'sathi-lai-chithi' then 'साथीलाई चिठी'
        when 'tyo-feri-farkala' then 'त्यो फेरि फर्कला ?'
        when 'paryaparyatan-ka-sambhavana-ra-aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
        when 'lau-aayo-taja-khabar' then 'लौ आयो ताजा खबर'
        when 'safalta-ko-katha' then 'सफलताको कथा'
        when 'krishishala-ma-ek-din' then 'कृषिशालामा एक दिन'
        when 'rara-bhraman' then 'रारा भ्रमण'
        when 'jalsrot-ra-urja' then 'जलस्रोत र ऊर्जा'
        when 'vyakaran' then 'व्याकरण'
        when 'byabaharik-lekhan' then 'व्यावहारिक लेखन'
        when 'sirjanatmak-lekhan-ra-nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
        when 'sunai-ra-bolai-sip' then 'सुनाइ र बोलाइ सिप'
        when 'aamako-sapana' then 'आमाको सपना'
        when 'birahini-damayanti' then 'विरहिणी दमयन्ती'
        when 'ghanaghasyako-ukalo-katda' then 'घनघस्याको उकालो काट्दा'
        when 'byabasayik-patra' then 'व्यावसायिक पत्र'
        when 'ek-chihan' then 'एक चिहान'
        when 'stephen-william-hawking' then 'स्टिफन विलियम हकिङ'
        when 'hamilai-bolaunchan-himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
        when 'matritwa' then 'मातृत्व'
        when 'gorkhe' then 'गोर्खे'
        when 'nepali-pahichan' then 'नेपाली पहिचान'
        when 'sahakari' then 'सहकारी'
        when 'jeevan-marga' then 'जीवन मार्ग'
        else title_en
      end,
      title_ne = case slug
        when 'bir-purkha' then 'वीर पुर्खा'
        when 'gauko-maya' then 'गाउँको माया'
        when 'sanskritiko-naya-yatra' then 'संस्कृतिको नयाँ यात्रा'
        when 'yogmaya' then 'योगमाया'
        when 'sathi-lai-chithi' then 'साथीलाई चिठी'
        when 'tyo-feri-farkala' then 'त्यो फेरि फर्कला ?'
        when 'paryaparyatan-ka-sambhavana-ra-aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
        when 'lau-aayo-taja-khabar' then 'लौ आयो ताजा खबर'
        when 'safalta-ko-katha' then 'सफलताको कथा'
        when 'krishishala-ma-ek-din' then 'कृषिशालामा एक दिन'
        when 'rara-bhraman' then 'रारा भ्रमण'
        when 'jalsrot-ra-urja' then 'जलस्रोत र ऊर्जा'
        when 'vyakaran' then 'व्याकरण'
        when 'byabaharik-lekhan' then 'व्यावहारिक लेखन'
        when 'sirjanatmak-lekhan-ra-nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
        when 'sunai-ra-bolai-sip' then 'सुनाइ र बोलाइ सिप'
        when 'aamako-sapana' then 'आमाको सपना'
        when 'birahini-damayanti' then 'विरहिणी दमयन्ती'
        when 'ghanaghasyako-ukalo-katda' then 'घनघस्याको उकालो काट्दा'
        when 'byabasayik-patra' then 'व्यावसायिक पत्र'
        when 'ek-chihan' then 'एक चिहान'
        when 'stephen-william-hawking' then 'स्टिफन विलियम हकिङ'
        when 'hamilai-bolaunchan-himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
        when 'matritwa' then 'मातृत्व'
        when 'gorkhe' then 'गोर्खे'
        when 'nepali-pahichan' then 'नेपाली पहिचान'
        when 'sahakari' then 'सहकारी'
        when 'jeevan-marga' then 'जीवन मार्ग'
        else title_ne
      end
    where subject_id = v_subject_id;

    -- Update unit title too
    update public.units set title_en = 'नेपाली', title_ne = 'नेपाली' where subject_id = v_subject_id;
  end loop;

  raise notice 'Nepali chapters updated to Devanagari (both title_en and title_ne).';
end $$;


-- ============================================
-- Fix: Nepali chapters by title_en match
-- ============================================

-- Fix: Update ALL Nepali chapters to Devanagari (match on title_en, not slug)

do $$
declare
  v_updated integer;
begin
  update public.chapters set title_en = case title_en
    when 'Bir Purkha' then 'वीर पुर्खा'
    when 'Gauko Maya' then 'गाउँको माया'
    when 'Sanskritiko Naya Yatra' then 'संस्कृतिको नयाँ यात्रा'
    when 'Yogmaya' then 'योगमाया'
    when 'Sathi Lai Chithi' then 'साथीलाई चिठी'
    when 'Tyo Feri Farkala?' then 'त्यो फेरि फर्कला ?'
    when 'Paryaparyatan ka Sambhavana ra Aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
    when 'Lau Aayo Taja Khabar' then 'लौ आयो ताजा खबर'
    when 'Safalta Ko Katha' then 'सफलताको कथा'
    when 'Krishishala Ma Ek Din' then 'कृषिशालामा एक दिन'
    when 'Rara Bhraman' then 'रारा भ्रमण'
    when 'Jalsrot Ra Urja' then 'जलस्रोत र ऊर्जा'
    when 'Vyakaran' then 'व्याकरण'
    when 'Byabaharik Lekhan' then 'व्यावहारिक लेखन'
    when 'Sirjanatmak Lekhan Ra Nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
    when 'Sunai Ra Bolai Sip' then 'सुनाइ र बोलाइ सिप'
    when 'Aamako Sapana' then 'आमाको सपना'
    when 'Birahini Damayanti' then 'विरहिणी दमयन्ती'
    when 'Ghanaghasyako Ukalo Katda' then 'घनघस्याको उकालो काट्दा'
    when 'Byabasayik Patra' then 'व्यावसायिक पत्र'
    when 'Ek Chihan' then 'एक चिहान'
    when 'Stephen William Hawking' then 'स्टिफन विलियम हकिङ'
    when 'Hamilai Bolaunchan Himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
    when 'Matritwa' then 'मातृत्व'
    when 'Gorkhe' then 'गोर्खे'
    when 'Nepali Pahichan' then 'नेपाली पहिचान'
    when 'Sahakari' then 'सहकारी'
    when 'Jeevan Marga' then 'जीवन मार्ग'
    else title_en
  end,
  title_ne = case title_en
    when 'Bir Purkha' then 'वीर पुर्खा'
    when 'Gauko Maya' then 'गाउँको माया'
    when 'Sanskritiko Naya Yatra' then 'संस्कृतिको नयाँ यात्रा'
    when 'Yogmaya' then 'योगमाया'
    when 'Sathi Lai Chithi' then 'साथीलाई चिठी'
    when 'Tyo Feri Farkala?' then 'त्यो फेरि फर्कला ?'
    when 'Paryaparyatan ka Sambhavana ra Aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
    when 'Lau Aayo Taja Khabar' then 'लौ आयो ताजा खबर'
    when 'Safalta Ko Katha' then 'सफलताको कथा'
    when 'Krishishala Ma Ek Din' then 'कृषिशालामा एक दिन'
    when 'Rara Bhraman' then 'रारा भ्रमण'
    when 'Jalsrot Ra Urja' then 'जलस्रोत र ऊर्जा'
    when 'Vyakaran' then 'व्याकरण'
    when 'Byabaharik Lekhan' then 'व्यावहारिक लेखन'
    when 'Sirjanatmak Lekhan Ra Nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
    when 'Sunai Ra Bolai Sip' then 'सुनाइ र बोलाइ सिप'
    when 'Aamako Sapana' then 'आमाको सपना'
    when 'Birahini Damayanti' then 'विरहिणी दमयन्ती'
    when 'Ghanaghasyako Ukalo Katda' then 'घनघस्याको उकालो काट्दा'
    when 'Byabasayik Patra' then 'व्यावसायिक पत्र'
    when 'Ek Chihan' then 'एक चिहान'
    when 'Stephen William Hawking' then 'स्टिफन विलियम हकिङ'
    when 'Hamilai Bolaunchan Himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
    when 'Matritwa' then 'मातृत्व'
    when 'Gorkhe' then 'गोर्खे'
    when 'Nepali Pahichan' then 'नेपाली पहिचान'
    when 'Sahakari' then 'सहकारी'
    when 'Jeevan Marga' then 'जीवन मार्ग'
    else title_ne
  end
  where subject_id in (select id from public.subjects where slug = 'nepali');

  get diagnostics v_updated = row_count;
  raise notice 'Updated % Nepali chapters to Devanagari.', v_updated;
end $$;


-- ============================================
-- Fix: Force Nepali chapters to Devanagari
-- ============================================

-- Fix: Force ALL Nepali chapters to show Devanagari (set title_en = title_ne)

do $$
declare
  v_updated integer;
begin
  -- First set title_ne where it's null but title_en has Devanagari already (no-op safety)
  -- Then copy title_ne to title_en for all nepali chapters
  update public.chapters
  set title_en = coalesce(title_ne, title_en),
      title_ne = coalesce(title_ne, title_en)
  where subject_id in (select id from public.subjects where slug = 'nepali');

  get diagnostics v_updated = row_count;
  raise notice 'Updated % Nepali chapters.', v_updated;
end $$;


-- ============================================
-- Fix: Nepali chapters by grade + chapter_number
-- ============================================

-- Fix: Set Nepali chapter titles by grade and chapter_number (most reliable)

do $$
declare
  v_rec record;
  v_chapter record;
  v_names_11 text[] := array[
    'वीर पुर्खा','गाउँको माया','संस्कृतिको नयाँ यात्रा','योगमाया',
    'साथीलाई चिठी','त्यो फेरि फर्कला ?','पर्यापर्यटनका सम्भावना र आयाम','लौ आयो ताजा खबर',
    'सफलताको कथा','कृषिशालामा एक दिन','रारा भ्रमण','जलस्रोत र ऊर्जा',
    'व्याकरण','व्यावहारिक लेखन','सिर्जनात्मक लेखन र निबन्ध','सुनाइ र बोलाइ सिप'
  ];
  v_names_12 text[] := array[
    'आमाको सपना','विरहिणी दमयन्ती','घनघस्याको उकालो काट्दा','व्यावसायिक पत्र',
    'एक चिहान','स्टिफन विलियम हकिङ','हामीलाई बोलाउँछन् हिमचुली','मातृत्व',
    'गोर्खे','नेपाली पहिचान','सहकारी','जीवन मार्ग',
    'व्याकरण','व्यावहारिक लेखन','सिर्जनात्मक लेखन र निबन्ध','सुनाइ र बोलाइ सिप'
  ];
  v_names text[];
  v_name text;
begin
  for v_rec in
    select s.id as sid, g.number as gnum
    from public.subjects s
    join public.grades g on g.id = s.grade_id
    where s.slug = 'nepali'
  loop
    if v_rec.gnum = 11 then v_names := v_names_11; else v_names := v_names_12; end if;

    for v_chapter in
      select id, chapter_number from public.chapters where subject_id = v_rec.sid order by chapter_number
    loop
      if v_chapter.chapter_number >= 1 and v_chapter.chapter_number <= 16 then
        v_name := v_names[v_chapter.chapter_number];
        update public.chapters set title_en = v_name, title_ne = v_name where id = v_chapter.id;
      end if;
    end loop;

    raise notice 'Grade % Nepali chapters updated.', v_rec.gnum;
  end loop;
end $$;
