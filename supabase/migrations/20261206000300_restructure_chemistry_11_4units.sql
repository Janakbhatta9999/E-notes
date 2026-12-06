-- Restructure Class 11 Chemistry into 4 content-area units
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
    and subjects.slug = 'chemistry';

  if v_subject_id is null then
    raise exception 'Grade 11 Science Chemistry subject not found.';
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'CDC Chemistry 11')
    returning id into v_source_id;
  end if;

  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: General and Physical Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'General and Physical Chemistry', 'general-and-physical-chemistry', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in select ci.n as n, ci.t as t from (values
    (1,'Foundation and Fundamentals'),(2,'Stoichiometry'),(3,'Atomic Structure'),
    (4,'Classification of Elements and Periodic Table'),(5,'Chemical Bonding and Shapes of Molecules'),
    (6,'Oxidation and Reduction'),(7,'States of Matter'),(8,'Chemical Equilibrium')
  ) as ci(n,t) loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n * 100 + v_chapter.n);
  end loop;

  -- Unit 2: Inorganic Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Inorganic Chemistry', 'inorganic-chemistry', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in select ci.n as n, ci.t as t from (values
    (9,'Chemistry of Non-Metals'),(10,'Chemistry of Metals'),(11,'Bio-inorganic Chemistry')
  ) as ci(n,t) loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n * 100 + v_chapter.n);
  end loop;

  -- Unit 3: Organic Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Organic Chemistry', 'organic-chemistry', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in select ci.n as n, ci.t as t from (values
    (12,'Basic Concept of Organic Chemistry'),(13,'Fundamental Principles of Organic Chemistry'),
    (14,'Hydrocarbons'),(15,'Aromatic Hydrocarbons')
  ) as ci(n,t) loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n * 100 + v_chapter.n);
  end loop;

  -- Unit 4: Applied Chemistry
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Applied Chemistry', 'applied-chemistry', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in select ci.n as n, ci.t as t from (values
    (16,'Fundamentals of Applied Chemistry'),(17,'Modern Chemical Manufactures')
  ) as ci(n,t) loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n * 100 + v_chapter.n);
  end loop;

  raise notice 'Class 11 Chemistry restructured: 4 units, 17 chapters.';
end $$;