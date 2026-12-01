do $$
declare
  v_part2_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%202%20(Optional%20Subject)_25lxbj8.pdf';
  v_part3_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%203%20(Optional%20Subject)_va9njcf.pdf';
  v_part4_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%204%20(Optional%20Subject)_Eng._8zwvgdp.pdf';
  v_part5_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C%202076%20Grade%2011-12%20Part%205%20(Optional%20Subject)_txyddsj.pdf';
  v_part6_url constant text := 'https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%206%20(Optional%20Subject)_xg6ijpn.pdf';
  v_pending integer;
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
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 4 (Optional Subject)',
      v_part4_url,
      'verified',
      now(),
      'Official CDC Chemistry scope and sequence reviewed. Detailed topics remain pending because they are elaborations below chapter-level headings.'
    ),
    (
      'CDC Secondary Education Curriculum Grade 11-12 Part 5 (Optional Subject)',
      v_part5_url,
      'verified',
      now(),
      'Official CDC Mathematics scope and sequence reviewed.'
    ),
    (
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 6 (Optional Subject)',
      v_part6_url,
      'verified',
      now(),
      'Official CDC subject index reviewed. The index does not establish Accountancy, Economics, or Business Mathematics chapter headings.'
    )
  on conflict (source_url) do update
    set source_name = excluded.source_name,
        verification_status = excluded.verification_status,
        checked_at = excluded.checked_at,
        notes = excluded.notes;

  update public.curriculum_review_items items
  set source_id = sources.id,
      verification_note = 'Reviewed against the CDC Part 4 Chemistry Scope and Sequence. This entry is a lower-level syllabus elaboration, not a standalone official chapter heading; retain pending.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.curriculum_sources sources on sources.source_url = v_part4_url
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug = 'chemistry'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  update public.curriculum_review_items items
  set source_id = sources.id,
      verification_note = case
        when subjects.slug = 'biology'
          then 'Reviewed against the CDC Part 3 Biology Scope and Sequence. This detailed syllabus entry is not established as a standalone chapter heading; retain pending.'
        else 'Reviewed against the CDC Part 3 Computer Science Scope and Sequence. This entry is a detailed subdivision or title mismatch; retain pending.'
      end
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.curriculum_sources sources on sources.source_url = v_part3_url
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug in ('biology', 'computer-science')
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  update public.curriculum_review_items items
  set source_id = sources.id,
      verification_note = 'Reviewed against the Physics Scope and Sequence in CDC Part 2. This wording is not established as a standalone official heading; retain pending.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.curriculum_sources sources on sources.source_url = v_part2_url
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug = 'physics'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  update public.curriculum_review_items items
  set verification_note = 'The accessible official CDC Part 6 subject index confirms that Accountancy is a subject, but it does not establish these proposed chapter headings. Retain pending until the subject-specific Scope and Sequence is available.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  where items.subject_id = subjects.id
    and streams.slug = 'management'
    and subjects.slug = 'accountancy'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  update public.curriculum_review_items items
  set verification_note = 'The accessible official CDC Part 6 subject index confirms that Economics is a subject, but it does not establish these proposed chapter headings. Retain pending until the subject-specific Scope and Sequence is available.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  where items.subject_id = subjects.id
    and streams.slug = 'management'
    and subjects.slug = 'economics'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  update public.curriculum_review_items items
  set verification_note = 'The accessible official CDC Part 6 subject index confirms that Business Mathematics is a subject, but it does not establish these proposed topic groups as official unit or chapter headings. Retain pending until the subject-specific Scope and Sequence is available.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  where items.subject_id = subjects.id
    and streams.slug = 'management'
    and subjects.slug = 'business-mathematics'
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  select count(*) into v_pending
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
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  if v_pending <> 445 then
    raise exception 'Expected 445 reviewed candidates to remain pending; found %.', v_pending;
  end if;
end
$$;
