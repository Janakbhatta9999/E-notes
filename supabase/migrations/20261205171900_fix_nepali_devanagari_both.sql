-- Fix: Set BOTH title_en and title_ne to Devanagari for Nepali chapters

do $$
declare
  v_subject_id uuid;
  v_rec record;
begin
  for v_rec in
    select subjects.id as sid
    from public.subjects
    where subjects.slug = 'nepali'
  loop
    v_subject_id := v_rec.sid;

    update public.chapters set 
      title_en = case slug
        when 'bir-purkha' then 'वीर पुर्खा'
        when 'gauko-maya' then 'गाउँको माया'
        when 'sanskritiko-naya-yatra' then 'संस्कृतिको नयाँ यात्रा'
        when 'yogmaya' then 'योगमाया'
        when 'sathi-lai-chithi' then 'साथीलाई चिठी'
        when 'tyo-feri-farkala' then 'त्यो फेरि फर्कला ?'
        when 'paryaparyatan-ka-sambhavana-ra-aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
        when 'lau-aayo-taja-khabar' then 'लौ आयो ताजा खबर'
        when 'safalta-ko-katha' then 'सफलताको कथा'
        when 'krishishala-ma-ek-din' then 'कृषिशालामा एक दिन'
        when 'rara-bhraman' then 'रारा भ्रमण'
        when 'jalsrot-ra-urja' then 'जलस्रोत र ऊर्जा'
        when 'vyakaran' then 'व्याकरण'
        when 'byabaharik-lekhan' then 'व्यावहारिक लेखन'
        when 'sirjanatmak-lekhan-ra-nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
        when 'sunai-ra-bolai-sip' then 'सुनाइ र बोलाइ सिप'
        when 'aamako-sapana' then 'आमाको सपना'
        when 'birahini-damayanti' then 'विरहिणी दमयन्ती'
        when 'ghanaghasyako-ukalo-katda' then 'घनघस्याको उकालो काट्दा'
        when 'byabasayik-patra' then 'व्यावसायिक पत्र'
        when 'ek-chihan' then 'एक चिहान'
        when 'stephen-william-hawking' then 'स्टिफन विलियम हकिङ'
        when 'hamilai-bolaunchan-himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
        when 'matritwa' then 'मातृत्व'
        when 'gorkhe' then 'गोर्खे'
        when 'nepali-pahichan' then 'नेपाली पहिचान'
        when 'sahakari' then 'सहकारी'
        when 'jeevan-marga' then 'जीवन मार्ग'
        else title_en
      end,
      title_ne = case slug
        when 'bir-purkha' then 'वीर पुर्खा'
        when 'gauko-maya' then 'गाउँको माया'
        when 'sanskritiko-naya-yatra' then 'संस्कृतिको नयाँ यात्रा'
        when 'yogmaya' then 'योगमाया'
        when 'sathi-lai-chithi' then 'साथीलाई चिठी'
        when 'tyo-feri-farkala' then 'त्यो फेरि फर्कला ?'
        when 'paryaparyatan-ka-sambhavana-ra-aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
        when 'lau-aayo-taja-khabar' then 'लौ आयो ताजा खबर'
        when 'safalta-ko-katha' then 'सफलताको कथा'
        when 'krishishala-ma-ek-din' then 'कृषिशालामा एक दिन'
        when 'rara-bhraman' then 'रारा भ्रमण'
        when 'jalsrot-ra-urja' then 'जलस्रोत र ऊर्जा'
        when 'vyakaran' then 'व्याकरण'
        when 'byabaharik-lekhan' then 'व्यावहारिक लेखन'
        when 'sirjanatmak-lekhan-ra-nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
        when 'sunai-ra-bolai-sip' then 'सुनाइ र बोलाइ सिप'
        when 'aamako-sapana' then 'आमाको सपना'
        when 'birahini-damayanti' then 'विरहिणी दमयन्ती'
        when 'ghanaghasyako-ukalo-katda' then 'घनघस्याको उकालो काट्दा'
        when 'byabasayik-patra' then 'व्यावसायिक पत्र'
        when 'ek-chihan' then 'एक चिहान'
        when 'stephen-william-hawking' then 'स्टिफन विलियम हकिङ'
        when 'hamilai-bolaunchan-himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
        when 'matritwa' then 'मातृत्व'
        when 'gorkhe' then 'गोर्खे'
        when 'nepali-pahichan' then 'नेपाली पहिचान'
        when 'sahakari' then 'सहकारी'
        when 'jeevan-marga' then 'जीवन मार्ग'
        else title_ne
      end
    where subject_id = v_subject_id;

    -- Update unit title too
    update public.units set title_en = 'नेपाली', title_ne = 'नेपाली' where subject_id = v_subject_id;
  end loop;

  raise notice 'Nepali chapters updated to Devanagari (both title_en and title_ne).';
end $$;
