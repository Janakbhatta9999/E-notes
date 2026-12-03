-- Fix unit/chapter distinction across all subjects.
-- Problem: Chemistry, Biology, Computer Science had TOPICS (1.1, 1.2, etc.)
-- inserted as chapter_candidate rows, then promoted into the chapters table.
-- Topics are NOT chapters — they are content within a unit chapter.
-- CDC Physics has real chapters within units; Chemistry/Biology/CS do not.
--
-- Fix:
-- 1. Delete topic-based chapter rows (titles starting with numbered pattern like '1.1 ', '2.1 ')
-- 2. For units with no real chapters (Chemistry, Biology, Computer Science),
--    create one chapter per unit where the chapter title = unit title

do $$
declare
  v_subject_id uuid;
  v_unit_id uuid;
  v_chapter_id uuid;
  v_source_id uuid;
  v_count integer;
  v_unit record;
  v_chapter record;
  v_chapter_slug text;
begin
  -- Step 1: Delete topic-based chapter rows (topics are not chapters)
  -- Topics have titles like '1.1 General introduction of chemistry', '1.2 Importance...'
  delete from public.chapters
  where title_en ~ '^\s*\d+\.\d+\s';

  -- Step 2: For each subject, ensure every unit has at least one chapter
  -- (the unit itself serves as the chapter when CDC doesn't define separate chapters)
  for v_subject_id in
    select distinct subject_id
    from public.units
    where verification_status = 'verified'
      and is_active
  loop
    -- Get a source_id for this subject
    select source_id into v_source_id
    from public.units
    where subject_id = v_subject_id
      and verification_status = 'verified'
    limit 1;

    for v_unit in
      select u.id as unit_id, u.title_en as unit_title, u.slug as unit_slug
      from public.units u
      where u.subject_id = v_subject_id
        and u.verification_status = 'verified'
        and u.is_active
        and not exists (
          select 1 from public.chapters c
          where c.unit_id = u.id
            and c.is_active
            and c.verification_status = 'verified'
        )
    loop
      -- Create one chapter for this unit (unit IS the chapter when CDC has no separate chapters)
      v_chapter_slug := v_unit.unit_slug || '-chapter';
      insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
      values (v_subject_id, v_unit.unit_id, v_source_id, 'verified',
              v_unit.unit_title, v_chapter_slug, 1, true, 1000)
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

  select count(*) into v_count
  from public.chapters
  where verification_status = 'verified' and is_active;

  raise notice 'Fixed unit/chapter distinction. Total verified chapters: %', v_count;
end
$$;
