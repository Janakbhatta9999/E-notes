-- Fix: English literature chapters should use actual titles, not generic unit names

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
  v_grade integer;
begin
  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB English fix 2')
    returning id into v_source_id;
  end if;

  for v_grade in
    select g.grade_number from (values (11), (12)) as g(grade_number)
  loop
    select subjects.id into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where grades.number = v_grade
      and subjects.slug = 'english'
    limit 1;

    if v_subject_id is null then
      raise notice 'Grade % English subject not found, skipping.', v_grade;
      continue;
    end if;

    update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
    delete from public.chapters where subject_id = v_subject_id;
    delete from public.units where subject_id = v_subject_id;

    if v_grade = 11 then
      -- 20 Language Development units
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Education and Humanity'),(2,'Communication'),(3,'Media and Society'),
          (4,'History and Culture'),(5,'Life and Love'),(6,'Health and Exercise'),
          (7,'Ecology and Development'),(8,'Humour and Satire'),(9,'Democracy and Human Rights'),
          (10,'Home Life and Family Relationship'),(11,'Arts and Creations'),(12,'Fantasy'),
          (13,'Career and Entrepreneurship'),(14,'Power and Politics'),(15,'War and Peace'),
          (16,'Critical Thinking'),(17,'Globalisation and Diaspora'),(18,'Immigration and Identity'),
          (19,'Travel and Tourism'),(20,'Science and Technology')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
      end loop;

      -- Short Stories unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Short Stories', 'short-stories', 21, v_source_id, 'verified', true, 21)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'The Selfish Giant'),(2,'The Oval Portrait'),(3,'God Sees the Truth but Waits'),
          (4,'The Wish'),(5,'Civil Peace'),(6,'Two Little Soldiers'),(7,'An Astrologer''s Day')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Poems unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Poems', 'poems', 22, v_source_id, 'verified', true, 22)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Corona Says'),(2,'A Red, Red Rose'),(3,'All the World''s a Stage'),
          (4,'Who are you, little i?'),(5,'The Gift in Wartime')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Essays unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Essays', 'essays', 23, v_source_id, 'verified', true, 23)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Sharing Tradition'),(2,'How to Live Before You Die'),(3,'What I Require from Life'),
          (4,'What is Poverty?'),(5,'Scientific Research is a Token of Humankind''s Survival')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- One Act Plays unit
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'One Act Plays', 'one-act-plays', 24, v_source_id, 'verified', true, 24)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Trifles'),(2,'A Sunny Morning'),(3,'Refund')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

    else
      -- Class 12: 20 Language Development units
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Critical Thinking'),(2,'Family'),(3,'Sports'),(4,'Technology'),
          (5,'Education'),(6,'Money and Economy'),(7,'Humour'),(8,'Human Culture'),
          (9,'Ecology and Environment'),(10,'Career Opportunities'),(11,'Hobbies'),
          (12,'Animal World'),(13,'History'),(14,'Human Rights'),(15,'Leisure and Entertainment'),
          (16,'Fantasy'),(17,'War and Peace'),(18,'Music and Creation'),
          (19,'Migration and Diaspora'),(20,'Power and Politics')
        ) as ci(n,t)
      loop
        insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
        values (v_subject_id, v_chapter.t, trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g')), v_chapter.n, v_source_id, 'verified', true, v_chapter.n)
        returning id into v_unit_id;
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, 1, true, 1);
      end loop;

      -- Short Stories
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Short Stories', 'short-stories', 21, v_source_id, 'verified', true, 21)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'Neighbours'),(2,'A Respectable Woman'),(3,'A Devoted Son'),
          (4,'The Treasure in the Forest'),(5,'My Old Home'),
          (6,'The Half-closed Eyes of the Buddha and the Slowly Sinking Sun'),
          (7,'A Very Old Man with Enormous Wings')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Poems
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Poems', 'poems', 22, v_source_id, 'verified', true, 22)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'A Day'),(2,'Every Morning I Wake'),(3,'I Was My Own Route'),
          (4,'The Awakening Age'),(5,'Soft Storm')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- Essays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'Essays', 'essays', 23, v_source_id, 'verified', true, 23)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'On Libraries'),(2,'Marriage as a Social Institution'),(3,'Knowledge and Wisdom'),
          (4,'Humility'),(5,'Human Rights and the Age of Inequality')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;

      -- One Act Plays
      insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
      values (v_subject_id, 'One Act Plays', 'one-act-plays', 24, v_source_id, 'verified', true, 24)
      returning id into v_unit_id;
      for v_chapter in
        select ci.n as n, ci.t as t from (values
          (1,'A Matter of Husbands'),(2,'Facing Death'),(3,'The Bull')
        ) as ci(n,t)
      loop
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
        insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
        values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
      end loop;
    end if;

    raise notice 'Grade % English restructured with actual chapter titles.', v_grade;
  end loop;
end $$;
