do $$
declare
  v_rejected integer;
  v_pending integer;
begin
  update public.curriculum_review_items items
  set verification_status = 'rejected',
      verification_note = 'Rejected as a curriculum candidate: this is a lower-level syllabus elaboration rather than a standalone official unit or chapter heading.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  where items.subject_id = subjects.id
    and streams.slug = 'science'
    and subjects.slug in ('chemistry', 'biology', 'computer-science')
    and subjects.curriculum_edition_id is null
    and items.candidate_type = 'chapter_candidate'
    and items.verification_status = 'pending_verification';

  update public.curriculum_review_items items
  set verification_status = 'rejected',
      verification_note = 'Rejected as an unsupported Management chapter candidate: the accessible CDC source does not establish a subject-specific official chapter heading.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  where items.subject_id = subjects.id
    and streams.slug = 'management'
    and subjects.slug in ('accountancy', 'economics', 'business-mathematics')
    and subjects.curriculum_edition_id is null
    and items.candidate_type in ('chapter_candidate', 'topic_group_candidate')
    and items.verification_status = 'pending_verification';

  select count(*)
  into v_rejected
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
    and items.verification_status = 'rejected';

  select count(*)
  into v_pending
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

  if v_rejected <> 435 then
    raise exception 'Expected 435 rejected non-heading candidates; found %.', v_rejected;
  end if;

  if v_pending <> 10 then
    raise exception 'Expected 10 unresolved title/source candidates to remain pending; found %.', v_pending;
  end if;
end
$$;
