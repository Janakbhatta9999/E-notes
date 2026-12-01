do $$
declare
  v_pending_management integer;
begin
  update public.curriculum_review_items items
  set verification_status = 'pending_verification',
      source_id = null,
      verification_note = 'Management chapter candidate: this title is shown provisionally in the public curriculum because the accessible CDC subject-index source does not establish a subject-specific scope or official chapter heading.'
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where items.subject_id = subjects.id
    and streams.slug = 'management'
    and subjects.slug in ('accountancy', 'economics', 'business-mathematics')
    and subjects.curriculum_edition_id is null
    and items.candidate_type in ('chapter_candidate', 'topic_group_candidate');

  select count(*)
  into v_pending_management
  from public.curriculum_review_items items
  join public.subjects on subjects.id = items.subject_id
  join public.streams on streams.id = subjects.stream_id
  where streams.slug = 'management'
    and subjects.slug in ('accountancy', 'economics', 'business-mathematics')
    and subjects.curriculum_edition_id is null
    and items.verification_status = 'pending_verification';

  if v_pending_management <> 42 then
    raise exception 'Expected 42 provisional Management chapter/topic candidates; found %.', v_pending_management;
  end if;
end
$$;
