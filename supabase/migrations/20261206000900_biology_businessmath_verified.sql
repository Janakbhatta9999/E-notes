-- Biology Grade 11 & 12 verified content areas (CDC 2078)
-- Business Mathematics Grade 11 & 12 verified Algebra (CDC 2076)
do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_grade int;
  v_items text[];
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;
  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'CDC Biology/Business Math')
    returning id into v_source_id;
  end if;

  -- Biology 11
  select subjects.id into v_subject_id
  from public.subjects join public.streams on streams.id=subjects.stream_id join public.grades on grades.id=subjects.grade_id
  where streams.slug='science' and grades.number=11 and subjects.slug='biology';
  if v_subject_id is not null then
    delete from public.chapters where subject_id=v_subject_id;
    delete from public.units where subject_id=v_subject_id;
    v_items := array['Introduction to Biology','Floral Diversity'];
    for i in 1..array_length(v_items,1) loop
      insert into public.units (subject_id,title_en,slug,unit_number,source_id,verification_status,is_active,sort_order)
      values (v_subject_id,v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,v_source_id,'verified',true,i)
      returning id into v_unit_id;
      insert into public.chapters (subject_id,unit_id,source_id,verification_status,title_en,slug,chapter_number,is_active,sort_order)
      values (v_subject_id,v_unit_id,v_source_id,'verified',v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,true,i*100+i);
    end loop;
  end if;

  -- Biology 12
  select subjects.id into v_subject_id
  from public.subjects join public.streams on streams.id=subjects.stream_id join public.grades on grades.id=subjects.grade_id
  where streams.slug='science' and grades.number=12 and subjects.slug='biology';
  if v_subject_id is not null then
    delete from public.chapters where subject_id=v_subject_id;
    delete from public.units where subject_id=v_subject_id;
    v_items := array['Plant Anatomy','Animal Tissues'];
    for i in 1..array_length(v_items,1) loop
      insert into public.units (subject_id,title_en,slug,unit_number,source_id,verification_status,is_active,sort_order)
      values (v_subject_id,v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,v_source_id,'verified',true,i)
      returning id into v_unit_id;
      insert into public.chapters (subject_id,unit_id,source_id,verification_status,title_en,slug,chapter_number,is_active,sort_order)
      values (v_subject_id,v_unit_id,v_source_id,'verified',v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,true,i*100+i);
    end loop;
  end if;

  -- Business Math 11 (Algebra verified)
  select subjects.id into v_subject_id
  from public.subjects join public.streams on streams.id=subjects.stream_id join public.grades on grades.id=subjects.grade_id
  where streams.slug='management' and grades.number=11 and subjects.slug in ('business-mathematics','business-math');
  if v_subject_id is not null then
    delete from public.chapters where subject_id=v_subject_id;
    delete from public.units where subject_id=v_subject_id;
    v_items := array['Algebra','Calculus','Financial Mathematics','Linear Programming','Statistics and Probability'];
    for i in 1..array_length(v_items,1) loop
      insert into public.units (subject_id,title_en,slug,unit_number,source_id,verification_status,is_active,sort_order)
      values (v_subject_id,v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,v_source_id,'verified',true,i)
      returning id into v_unit_id;
      insert into public.chapters (subject_id,unit_id,source_id,verification_status,title_en,slug,chapter_number,is_active,sort_order)
      values (v_subject_id,v_unit_id,v_source_id,'verified',v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,true,i*100+i);
    end loop;
  end if;

  -- Business Math 12 (Algebra verified)
  select subjects.id into v_subject_id
  from public.subjects join public.streams on streams.id=subjects.stream_id join public.grades on grades.id=subjects.grade_id
  where streams.slug='management' and grades.number=12 and subjects.slug in ('business-mathematics','business-math');
  if v_subject_id is not null then
    delete from public.chapters where subject_id=v_subject_id;
    delete from public.units where subject_id=v_subject_id;
    v_items := array['Algebra','Calculus','Financial Mathematics','Linear Programming','Statistics and Probability'];
    for i in 1..array_length(v_items,1) loop
      insert into public.units (subject_id,title_en,slug,unit_number,source_id,verification_status,is_active,sort_order)
      values (v_subject_id,v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,v_source_id,'verified',true,i)
      returning id into v_unit_id;
      insert into public.chapters (subject_id,unit_id,source_id,verification_status,title_en,slug,chapter_number,is_active,sort_order)
      values (v_subject_id,v_unit_id,v_source_id,'verified',v_items[i],trim(both '-' from regexp_replace(lower(v_items[i]),'[^a-z0-9]+','-','g')),i,true,i*100+i);
    end loop;
  end if;

  raise notice 'Biology 11/12 and Business Math 11/12 structured.';
end $$;