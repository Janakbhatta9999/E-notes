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
