-- Fix: Set Nepali chapter titles by grade and chapter_number (most reliable)

do $$
declare
  v_rec record;
  v_chapter record;
  v_names_11 text[] := array[
    'वीर पुर्खा','गाउँको माया','संस्कृतिको नयाँ यात्रा','योगमाया',
    'साथीलाई चिठी','त्यो फेरि फर्कला ?','पर्यापर्यटनका सम्भावना र आयाम','लौ आयो ताजा खबर',
    'सफलताको कथा','कृषिशालामा एक दिन','रारा भ्रमण','जलस्रोत र ऊर्जा',
    'व्याकरण','व्यावहारिक लेखन','सिर्जनात्मक लेखन र निबन्ध','सुनाइ र बोलाइ सिप'
  ];
  v_names_12 text[] := array[
    'आमाको सपना','विरहिणी दमयन्ती','घनघस्याको उकालो काट्दा','व्यावसायिक पत्र',
    'एक चिहान','स्टिफन विलियम हकिङ','हामीलाई बोलाउँछन् हिमचुली','मातृत्व',
    'गोर्खे','नेपाली पहिचान','सहकारी','जीवन मार्ग',
    'व्याकरण','व्यावहारिक लेखन','सिर्जनात्मक लेखन र निबन्ध','सुनाइ र बोलाइ सिप'
  ];
  v_names text[];
  v_name text;
begin
  for v_rec in
    select s.id as sid, g.number as gnum
    from public.subjects s
    join public.grades g on g.id = s.grade_id
    where s.slug = 'nepali'
  loop
    if v_rec.gnum = 11 then v_names := v_names_11; else v_names := v_names_12; end if;

    for v_chapter in
      select id, chapter_number from public.chapters where subject_id = v_rec.sid order by chapter_number
    loop
      if v_chapter.chapter_number >= 1 and v_chapter.chapter_number <= 16 then
        v_name := v_names[v_chapter.chapter_number];
        update public.chapters set title_en = v_name, title_ne = v_name where id = v_chapter.id;
      end if;
    end loop;

    raise notice 'Grade % Nepali chapters updated.', v_rec.gnum;
  end loop;
end $$;
