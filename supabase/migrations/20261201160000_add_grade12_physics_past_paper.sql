do $$
declare
  v_stream_id uuid;
  v_grade_id uuid;
  v_subject_id uuid;
begin
  select streams.id, grades.id, subjects.id
  into v_stream_id, v_grade_id, v_subject_id
  from public.streams
  join public.subjects on subjects.stream_id = streams.id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug = 'science'
    and grades.number = 12
    and subjects.slug = 'physics'
    and subjects.is_active;

  if v_subject_id is null then
    raise exception 'Active Grade 12 Science Physics subject was not found.';
  end if;

  insert into public.resources (
    title,
    slug,
    description,
    language,
    resource_type,
    format,
    stream_id,
    grade_id,
    subject_id,
    external_url,
    exam_year,
    source_name,
    source_url,
    rights_status,
    status,
    published_at
  )
  values (
    'Grade 12 Physics Past Paper (2080 / 2023) - External',
    'grade-12-physics-past-paper-2080',
    'Third-party source identifies this as the 2080 (2023) NEB Grade 12 Physics general-stream paper, subject code 1021 “Q”. The source notes it applies to general-stream students with registration numbers beginning 78 or 79. This external copy is not hosted by eNotes Nepal.',
    'en',
    'past_paper',
    'pdf',
    v_stream_id,
    v_grade_id,
    v_subject_id,
    'https://drive.google.com/file/d/1e6xblDQvZhP2aLKJWJ8B4hzcXUU84iad/view?usp=sharing',
    2080,
    'Science Sanjal (third-party source)',
    'https://sciencesanjal.blogspot.com/2023/08/Physics-Exam-Question-Paper-Class12-2080-2023-New-Course-PDF-Download.html',
    'external_link',
    'published',
    now()
  )
  on conflict (slug) do nothing;
end
$$;
