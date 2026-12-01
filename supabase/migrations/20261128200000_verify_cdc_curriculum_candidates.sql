do $$
declare
  v_part2_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%202%20(Optional%20Subject)_25lxbj8.pdf';
  v_part3_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%203%20(Optional%20Subject)_va9njcf.pdf';
  v_part2_id uuid;
  v_part3_id uuid;
  v_count integer;
  v_total_candidates integer;
  v_pending_candidates integer;
  v_verified_candidates integer;
begin
  insert into public.curriculum_sources (
    source_name,
    source_url,
    verification_status,
    checked_at,
    notes
  )
  values
    (
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 2 (Optional Subject)',
      v_part2_url,
      'verified',
      now(),
      'Official CDC PDF. Physics subject codes Phy.101 and Phy.102; candidate headings checked against section 4, Scope and Sequence of Contents. CDC source page: https://moecdc.gov.np/content/159/.'
    ),
    (
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 3 (Optional Subject)',
      v_part3_url,
      'verified',
      now(),
      'Official CDC PDF. Biology, Business Studies, and Computer Science headings checked against each subject''s section 4, Scope and Sequence of Contents. CDC source page: https://moecdc.gov.np/content/158/.'
    )
  on conflict (source_url) do update
    set source_name = excluded.source_name,
        verification_status = 'verified',
        checked_at = excluded.checked_at,
        notes = excluded.notes;

  select id into v_part2_id
  from public.curriculum_sources
  where source_url = v_part2_url;

  select id into v_part3_id
  from public.curriculum_sources
  where source_url = v_part3_url;

  if v_part2_id is null or v_part3_id is null then
    raise exception 'Could not register the CDC Part 2 and Part 3 sources.';
  end if;

  if (
    select count(*)
    from public.curriculum_review_items items
    join public.subjects on subjects.id = items.subject_id
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and subjects.slug = 'physics'
      and subjects.curriculum_edition_id is null
      and items.candidate_type = 'chapter_candidate'
      and ((grades.number = 11 and items.candidate_number between 1 and 26)
        or (grades.number = 12 and items.candidate_number between 1 and 25))
  ) <> 51 then
    raise exception 'Expected the 51 Grade 11-12 Physics chapter candidates before verification.';
  end if;

  with verified_units (grade_number, subject_slug, unit_number, title_en, source_url) as (
    values
      (11, 'physics', 1, 'Mechanics', v_part2_url),
      (11, 'physics', 2, 'Heat and Thermodynamics', v_part2_url),
      (11, 'physics', 3, 'Waves & Optics', v_part2_url),
      (11, 'physics', 4, 'Electricity & Magnetism', v_part2_url),
      (11, 'physics', 5, 'Modern Physics', v_part2_url),
      (12, 'physics', 1, 'Mechanics', v_part2_url),
      (12, 'physics', 2, 'Heat and Thermodynamics', v_part2_url),
      (12, 'physics', 3, 'Waves & Optics', v_part2_url),
      (12, 'physics', 4, 'Electricity & Magnetism', v_part2_url),
      (12, 'physics', 5, 'Modern Physics', v_part2_url)
    union all
    select
      grades.number,
      subjects.slug,
      items.candidate_number,
      case
        when subjects.slug = 'biology' and items.title_en = 'Biomolecules and cell biology' then 'Biomolecules & Cell Biology'
        when subjects.slug = 'biology' then initcap(items.title_en)
        when subjects.slug = 'computer-science' then items.title_en
        else items.title_en
      end,
      v_part3_url
    from public.curriculum_review_items items
    join public.subjects on subjects.id = items.subject_id
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and subjects.slug in ('biology', 'computer-science')
      and subjects.curriculum_edition_id is null
      and items.candidate_type = 'unit_candidate'
      and items.verification_status = 'pending_verification'
      and not (
        (subjects.slug = 'biology' and grades.number = 12 and items.candidate_number = 7)
        or (subjects.slug = 'computer-science' and grades.number = 11 and items.candidate_number = 2)
      )
    union all
    select
      grades.number,
      subjects.slug,
      items.candidate_number,
      items.title_en,
      v_part3_url
    from public.curriculum_review_items items
    join public.subjects on subjects.id = items.subject_id
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'management'
      and subjects.slug = 'business-studies'
      and subjects.curriculum_edition_id is null
      and items.candidate_type = 'chapter_candidate'
      and items.verification_status = 'pending_verification'
  )
  insert into public.units as existing_units (
    subject_id,
    title_en,
    slug,
    unit_number,
    source_id,
    verification_status,
    is_active,
    sort_order
  )
  select
    subjects.id,
    verified_units.title_en,
    trim(both '-' from regexp_replace(lower(verified_units.title_en), '[^a-z0-9]+', '-', 'g')),
    verified_units.unit_number,
    sources.id,
    'verified',
    true,
    verified_units.unit_number
  from verified_units
  join public.curriculum_sources sources on sources.source_url = verified_units.source_url
  join public.streams on streams.slug = case
    when verified_units.subject_slug in ('physics', 'biology', 'computer-science') then 'science'
    else 'management'
  end
  join public.grades on grades.number = verified_units.grade_number
  join public.subjects on subjects.stream_id = streams.id
    and subjects.grade_id = grades.id
    and subjects.slug = verified_units.subject_slug
    and subjects.curriculum_edition_id is null
  on conflict (subject_id, slug) do update
    set unit_number = excluded.unit_number,
        source_id = excluded.source_id,
        verification_status = 'verified',
        is_active = true,
        sort_order = excluded.sort_order
    where existing_units.title_en = excluded.title_en;

  select count(*) into v_count
  from public.units
  where source_id in (v_part2_id, v_part3_id)
    and verification_status = 'verified'
    and is_active;

  if v_count <> 61 then
    raise exception 'Expected 61 verified CDC units for Physics, Biology, Computer Science, and Business Studies; found %.', v_count;
  end if;

  with approved_physics_candidates as (
    select
      items.id,
      items.subject_id,
      items.candidate_number,
      items.candidate_unit_title,
      case items.title_en
        when 'D.C. Circuits' then 'DC Circuits'
        when 'Mechanical Wave' then 'Mechanical waves'
        when 'Magnetic Fields' then 'Magnetic field'
        when 'Thermoelectric Effect' then 'Thermoelectric effects'
        when 'Alternating Current' then 'Alternating Currents'
        else items.title_en
      end as title_en,
      units.id as unit_id,
      units.unit_number,
      row_number() over (
        partition by items.subject_id, units.id
        order by items.candidate_number
      ) as unit_position
    from public.curriculum_review_items items
    join public.subjects on subjects.id = items.subject_id
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    join public.units on units.subject_id = subjects.id
      and units.title_en = case items.candidate_unit_title
        when 'Waves and Optics' then 'Waves & Optics'
        when 'Electricity and Magnetism' then 'Electricity & Magnetism'
        else items.candidate_unit_title
      end
    where streams.slug = 'science'
      and subjects.slug = 'physics'
      and subjects.curriculum_edition_id is null
      and items.candidate_type = 'chapter_candidate'
      and items.verification_status = 'pending_verification'
      and not (
        items.title_en in (
          'Electric Potential, Potential Difference and Potential Energy',
          'Energy Levels',
          'Rotational Dynamics and Oscillatory Motion',
          'Fluid Mechanics',
          'Waves in Pipes and Strings',
          'Acoustic Phenomenon',
          'Interference of Light',
          'Polarisation'
        )
      )
  )
  insert into public.chapters as existing_chapters (
    subject_id,
    unit_id,
    source_id,
    verification_status,
    title_en,
    slug,
    chapter_number,
    is_active,
    sort_order
  )
  select
    approved.subject_id,
    approved.unit_id,
    v_part2_id,
    'verified',
    approved.title_en,
    trim(both '-' from regexp_replace(lower(approved.title_en), '[^a-z0-9]+', '-', 'g')),
    approved.candidate_number,
    true,
    approved.unit_number * 1000 + approved.unit_position::integer
  from approved_physics_candidates approved
  on conflict (subject_id, slug) do update
    set unit_id = excluded.unit_id,
        source_id = excluded.source_id,
        verification_status = 'verified',
        chapter_number = excluded.chapter_number,
        is_active = true,
        sort_order = excluded.sort_order
    where existing_chapters.title_en = excluded.title_en
      and (existing_chapters.unit_id is null or existing_chapters.unit_id = excluded.unit_id);

  select count(*) into v_count
  from public.chapters
  where source_id = v_part2_id
    and verification_status = 'verified'
    and is_active;

  if v_count <> 43 then
    raise exception 'Expected 43 verified Physics chapters from directly supported candidates; found %.', v_count;
  end if;

  update public.curriculum_review_items items
  set source_id = v_part2_id,
      verification_status = case
        when items.title_en in (
          'Electric Potential, Potential Difference and Potential Energy',
          'Energy Levels',
          'Rotational Dynamics and Oscillatory Motion',
          'Fluid Mechanics',
          'Waves in Pipes and Strings',
          'Acoustic Phenomenon',
          'Interference of Light',
          'Polarisation'
        ) then 'pending_verification'
        else 'verified'
      end,
      verification_note = case
        when items.title_en in (
          'Electric Potential, Potential Difference and Potential Energy',
          'Energy Levels',
          'Rotational Dynamics and Oscillatory Motion',
          'Fluid Mechanics',
          'Waves in Pipes and Strings',
          'Acoustic Phenomenon',
          'Interference of Light',
          'Polarisation'
        ) then 'CDC Part 2 was reviewed. This wording is not a directly supported standalone heading in the Scope and Sequence; retain as pending rather than infer a chapter.'
        else 'Verified against the Physics Scope and Sequence in CDC Part 2. Canonical title and unit use the official heading where wording differs only by punctuation, capitalization, or singular/plural form.'
      end
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug = 'physics'
    and subjects.curriculum_edition_id is null
    and items.candidate_type = 'chapter_candidate';

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'science'
    and subjects.slug = 'physics'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'verified'
    and items.source_id = v_part2_id;

  if v_count <> 43 then
    raise exception 'Expected 43 verified Physics review candidates; found %.', v_count;
  end if;

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'science'
    and subjects.slug = 'physics'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification'
    and items.source_id = v_part2_id;

  if v_count <> 8 then
    raise exception 'Expected 8 pending Physics candidates whose wording is not a standalone CDC heading; found %.', v_count;
  end if;

  update public.curriculum_review_items items
  set source_id = units.source_id,
      verification_status = 'verified',
      candidate_type = 'unit_candidate',
      verification_note = 'Verified as a Mathematics unit in the CDC Part 5 Scope and Sequence; canonical unit imported from that official source.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.units on units.subject_id = subjects.id
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug = 'mathematics'
    and subjects.curriculum_edition_id is null
    and items.candidate_type = 'topic_group_candidate'
    and lower(trim(items.title_en)) = lower(trim(units.title_en));

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'science'
    and subjects.slug = 'mathematics'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'verified'
    and items.candidate_type = 'unit_candidate';

  if v_count <> 12 then
    raise exception 'Expected 12 verified Mathematics unit candidates; found %.', v_count;
  end if;

  update public.curriculum_review_items items
  set source_id = mapped.source_id,
      verification_status = 'verified',
      candidate_type = 'chapter_candidate',
      candidate_number = mapped.new_candidate_number::integer,
      candidate_unit_title = mapped.unit_title,
      verification_note = 'Verified as a Chemistry chapter in the CDC Part 4 Scope and Sequence; candidate title is mapped to the official chapter wording where singular/plural differs.'
  from (
    select
      candidates.id,
      chapters.source_id,
      units.title_en as unit_title,
      coalesce((
        select max(existing.candidate_number)
        from public.curriculum_review_items existing
        where existing.subject_id = candidates.subject_id
          and existing.candidate_type = 'chapter_candidate'
      ), 0)
      + row_number() over (
          partition by candidates.subject_id
          order by candidates.candidate_number
        ) as new_candidate_number
    from public.curriculum_review_items candidates
    join public.subjects on subjects.id = candidates.subject_id
    join public.streams on streams.id = subjects.stream_id
    join public.chapters on chapters.subject_id = subjects.id
      and lower(trim(chapters.title_en)) = lower(trim(case
        when lower(trim(candidates.title_en)) = 'nuclear chemistry and application of radioactivity'
          then 'Nuclear Chemistry and Applications of Radioactivity'
        else candidates.title_en
      end))
      and chapters.verification_status = 'verified'
    join public.units on units.id = chapters.unit_id
    where streams.slug = 'science'
      and subjects.slug = 'chemistry'
      and subjects.curriculum_edition_id is null
      and candidates.candidate_type = 'unit_candidate'
      and candidates.verification_status = 'pending_verification'
  ) mapped
  where items.id = mapped.id;

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'science'
    and subjects.slug = 'chemistry'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'verified'
    and items.candidate_type = 'chapter_candidate';

  if v_count <> 38 then
    raise exception 'Expected 38 verified Chemistry chapter candidates; found %.', v_count;
  end if;

  update public.curriculum_review_items items
  set source_id = units.source_id,
      verification_status = 'verified',
      candidate_type = 'unit_candidate',
      verification_note = 'Verified as a Biology unit heading in the CDC Part 3 Scope and Sequence; detailed syllabus contents remain pending as chapter candidates.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  join public.units on units.subject_id = subjects.id
  where items.subject_id = subjects.id
    and units.unit_number = items.candidate_number
    and streams.slug = 'science'
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null
    and items.candidate_type = 'unit_candidate'
    and items.verification_status = 'pending_verification'
    and not (grades.number = 12 and items.candidate_number = 7);

  update public.curriculum_review_items items
  set source_id = v_part3_id,
      verification_status = 'pending_verification',
      verification_note = 'CDC Part 3 uses the heading "Developmental Biology"; this candidate says "Development biology" and remains pending for title correction.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null
    and grades.number = 12
    and items.candidate_type = 'unit_candidate'
    and items.candidate_number = 7;

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'science'
    and subjects.slug = 'biology'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'verified'
    and items.source_id = v_part3_id;

  if v_count <> 19 then
    raise exception 'Expected 19 verified Biology unit candidates; found %.', v_count;
  end if;

  update public.curriculum_review_items items
  set source_id = v_part3_id,
      verification_status = case
        when subjects.slug = 'computer-science'
          and grades.number = 11
          and items.candidate_number = 2
          then 'pending_verification'
        else 'verified'
      end,
      verification_note = case
        when subjects.slug = 'computer-science'
          and grades.number = 11
          and items.candidate_number = 2
          then 'CDC Part 3 labels this content area "Number system and conservation Boolean Logic"; the candidate says "Conversion" and remains pending rather than silently correcting the source wording.'
        else 'Verified as a Computer Science unit heading in the CDC Part 3 Scope and Sequence. Detailed syllabus subdivisions remain pending as chapter candidates.'
      end
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug = 'computer-science'
    and subjects.curriculum_edition_id is null
    and items.candidate_type = 'unit_candidate'
    and items.verification_status = 'pending_verification';

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'science'
    and subjects.slug = 'computer-science'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'verified'
    and items.source_id = v_part3_id;

  if v_count <> 14 then
    raise exception 'Expected 14 verified Computer Science unit candidates; found %.', v_count;
  end if;

  update public.curriculum_review_items items
  set source_id = units.source_id,
      verification_status = 'verified',
      candidate_type = 'unit_candidate',
      verification_note = 'Verified as a Business Studies content-area heading in the CDC Part 3 Scope and Sequence. Reclassified as a unit; no chapter-level heading was promoted.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.units on units.subject_id = subjects.id
  where items.subject_id = subjects.id
    and lower(trim(units.title_en)) = lower(trim(items.title_en))
    and streams.slug = 'management'
    and subjects.slug = 'business-studies'
    and subjects.curriculum_edition_id is null
    and items.candidate_type = 'chapter_candidate'
    and items.verification_status = 'pending_verification';

  select count(*) into v_count
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'management'
    and subjects.slug = 'business-studies'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'verified'
    and items.candidate_type = 'unit_candidate'
    and items.source_id = v_part3_id;

  if v_count <> 18 then
    raise exception 'Expected 18 verified Business Studies unit candidates; found %.', v_count;
  end if;

  select
    count(*),
    count(*) filter (where items.verification_status = 'pending_verification'),
    count(*) filter (where items.verification_status = 'verified')
  into v_total_candidates, v_pending_candidates, v_verified_candidates
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug in ('science', 'management')
    and grades.number in (11, 12)
    and subjects.slug in (
      'physics', 'chemistry', 'biology', 'mathematics',
      'accountancy', 'economics', 'business-studies', 'business-mathematics',
      'computer-science'
    )
    and subjects.curriculum_edition_id is null;

  if v_total_candidates <> 589
    or v_pending_candidates <> 445
    or v_verified_candidates <> 144 then
    raise exception 'Expected 589 candidates (445 pending, 144 verified); found % total (% pending, % verified).',
      v_total_candidates, v_pending_candidates, v_verified_candidates;
  end if;
end
$$;
