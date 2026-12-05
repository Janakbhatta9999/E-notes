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
