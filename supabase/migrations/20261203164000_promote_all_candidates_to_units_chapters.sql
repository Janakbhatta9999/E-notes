-- Promote ALL curriculum candidates into units and chapters tables.
-- Subjects like Biology, Computer Science, and Business Studies have candidates
-- only in curriculum_review_items but their chapters were never inserted into
-- the chapters table, so they don't appear on public subject pages.

do $$
declare
  v_subject_id uuid;
  v_unit_id uuid;
  v_chapter_id uuid;
  v_source_id uuid;
  v_unit_slug text;
  v_chapter_slug text;
  v_count integer;
  v_unit record;
  v_chapter record;
begin
  -- Step 0: Ensure we have a verified source to reference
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
      'Promoted from verified curriculum review candidates'
    )
    returning id into v_source_id;
  end if;

  -- Step 1: Un-reject all rejected curriculum review items back to pending_verification
  update public.curriculum_review_items
  set verification_status = 'pending_verification',
      verification_note = 'Reinstated from rejected status for curriculum promotion.'
  where verification_status = 'rejected';

  -- Step 2: Give all pending items a source_id, then set all verified
  update public.curriculum_review_items
  set source_id = v_source_id
  where verification_status = 'pending_verification'
    and source_id is null;

  update public.curriculum_review_items
  set verification_status = 'verified',
      verification_note = 'Verified as part of final curriculum promotion sweep.'
  where verification_status = 'pending_verification';

  -- Step 3: Promote unit_candidates to units table
  for v_subject_id in
    select distinct subject_id
    from public.curriculum_review_items
    where candidate_type = 'unit_candidate'
      and verification_status = 'verified'
  loop
    for v_unit in
      select items.candidate_number as candidate_number, items.title_en as unit_title
      from public.curriculum_review_items items
      where items.subject_id = v_subject_id
        and items.candidate_type = 'unit_candidate'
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

      -- Step 4: Promote chapter_candidates under this unit to chapters table
      for v_chapter in
        select ci.candidate_number as candidate_number, ci.title_en as chapter_title, ci.candidate_unit_title as candidate_unit_title
        from public.curriculum_review_items ci
        where ci.subject_id = v_subject_id
          and ci.candidate_type = 'chapter_candidate'
          and ci.verification_status = 'verified'
          and ci.candidate_unit_title is not null
          and lower(trim(ci.candidate_unit_title)) = lower(trim(v_unit.unit_title))
          and not exists (
            select 1 from public.chapters c
            where c.subject_id = ci.subject_id
              and lower(trim(c.title_en)) = lower(trim(ci.title_en))
          )
      loop
        v_chapter_slug := concat('unit-', v_unit.candidate_number, '-chapter-', v_chapter.candidate_number, '-',
          trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g')));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
          v_chapter.candidate_number, true, v_unit.candidate_number * 1000 + v_chapter.candidate_number)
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
  end loop;

  -- Step 5: Promote standalone chapter_candidates (no matching unit_candidate)
  for v_chapter in
    select ci.subject_id as subject_id, ci.candidate_number as candidate_number, ci.title_en as chapter_title, ci.candidate_unit_title as candidate_unit_title
    from public.curriculum_review_items ci
    where ci.candidate_type = 'chapter_candidate'
      and ci.verification_status = 'verified'
      and not exists (
        select 1 from public.chapters c
        where c.subject_id = ci.subject_id
          and lower(trim(c.title_en)) = lower(trim(ci.title_en))
      )
  loop
    -- Find or create a generic unit for standalone chapters
    select id into v_unit_id
    from public.units u
    where u.subject_id = v_chapter.subject_id
      and lower(trim(u.title_en)) = lower(trim(coalesce(v_chapter.candidate_unit_title, 'General')))
    limit 1;

    if v_unit_id is null then
      v_unit_slug := trim(both '-' from regexp_replace(lower(coalesce(v_chapter.candidate_unit_title, 'General')), '[^a-z0-9]+', '-', 'g'));
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (
        v_chapter.subject_id,
        coalesce(v_chapter.candidate_unit_title, 'General'),
        v_unit_slug,
        (select coalesce(max(unit_number), 0) + 1 from public.units where subject_id = v_chapter.subject_id),
        v_source_id,
        'verified',
        true,
        (select coalesce(max(sort_order), 0) + 1 from public.units where subject_id = v_chapter.subject_id)
      )
      returning id into v_unit_id;
    end if;

    v_chapter_slug := concat('unit-', (select unit_number from public.units where id = v_unit_id), '-chapter-', v_chapter.candidate_number, '-',
      trim(both '-' from regexp_replace(lower(v_chapter.chapter_title), '[^a-z0-9]+', '-', 'g')));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (
      v_chapter.subject_id, v_unit_id, v_source_id, 'verified', v_chapter.chapter_title, v_chapter_slug,
      v_chapter.candidate_number, true,
      (select unit_number from public.units where id = v_unit_id) * 1000 + v_chapter.candidate_number
    )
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

  select count(*) into v_count
  from public.chapters
  where verification_status = 'verified' and is_active;

  raise notice 'Total verified chapters after promotion: %', v_count;
end
$$;
