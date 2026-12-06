-- Business Studies Grade 11 & 12 verified content areas (CDC 2076)
do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_grade int;
  v_items text[];
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;
  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'CDC Business Studies')
    returning id into v_source_id;
  end if;

  for v_grade in 11, 12 loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'management'
      and grades.number = v_grade
      and subjects.slug = 'business-studies';

    if v_subject_id is null then continue; end if;

    delete from public.chapters where subject_id = v_subject_id;
    delete from public.units where subject_id = v_subject_id;

    if v_grade = 11 then
      v_items := array['Introduction to Business','Business Idea Generation','Resource Mobilization','Forms of Business Ownership','Business Ethics and Social Responsibility','Risk and Insurance','Taxation','Office Management'];
    else
      v_items := array['Nature of Management','Classical Management Perspective','Planning and Decision Making','Organizing','Leading','Controlling','Human Resource Management','Contemporary Issues on Management','Business Letter Writing','Business Plan'];
    end if;

    for i in 1..array_length(v_items,1) loop
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, v_items[i], trim(both '-' from regexp_replace(lower(v_items[i]), '[^a-z0-9]+', '-', 'g')), i, v_source_id, 'verified', true, i)
      returning id into v_unit_id;
      insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
      values (v_subject_id, v_unit_id, v_source_id, 'verified', v_items[i], trim(both '-' from regexp_replace(lower(v_items[i]), '[^a-z0-9]+', '-', 'g')), i, true, i * 100 + i);
    end loop;
  end loop;
  raise notice 'Business Studies 11 & 12 structured.';
end $$;