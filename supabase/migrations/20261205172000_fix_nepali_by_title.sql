-- Fix: Update ALL Nepali chapters to Devanagari (match on title_en, not slug)

do $$
declare
  v_updated integer;
begin
  update public.chapters set title_en = case title_en
    when 'Bir Purkha' then 'वीर पुर्खा'
    when 'Gauko Maya' then 'गाउँको माया'
    when 'Sanskritiko Naya Yatra' then 'संस्कृतिको नयाँ यात्रा'
    when 'Yogmaya' then 'योगमाया'
    when 'Sathi Lai Chithi' then 'साथीलाई चिठी'
    when 'Tyo Feri Farkala?' then 'त्यो फेरि फर्कला ?'
    when 'Paryaparyatan ka Sambhavana ra Aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
    when 'Lau Aayo Taja Khabar' then 'लौ आयो ताजा खबर'
    when 'Safalta Ko Katha' then 'सफलताको कथा'
    when 'Krishishala Ma Ek Din' then 'कृषिशालामा एक दिन'
    when 'Rara Bhraman' then 'रारा भ्रमण'
    when 'Jalsrot Ra Urja' then 'जलस्रोत र ऊर्जा'
    when 'Vyakaran' then 'व्याकरण'
    when 'Byabaharik Lekhan' then 'व्यावहारिक लेखन'
    when 'Sirjanatmak Lekhan Ra Nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
    when 'Sunai Ra Bolai Sip' then 'सुनाइ र बोलाइ सिप'
    when 'Aamako Sapana' then 'आमाको सपना'
    when 'Birahini Damayanti' then 'विरहिणी दमयन्ती'
    when 'Ghanaghasyako Ukalo Katda' then 'घनघस्याको उकालो काट्दा'
    when 'Byabasayik Patra' then 'व्यावसायिक पत्र'
    when 'Ek Chihan' then 'एक चिहान'
    when 'Stephen William Hawking' then 'स्टिफन विलियम हकिङ'
    when 'Hamilai Bolaunchan Himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
    when 'Matritwa' then 'मातृत्व'
    when 'Gorkhe' then 'गोर्खे'
    when 'Nepali Pahichan' then 'नेपाली पहिचान'
    when 'Sahakari' then 'सहकारी'
    when 'Jeevan Marga' then 'जीवन मार्ग'
    else title_en
  end,
  title_ne = case title_en
    when 'Bir Purkha' then 'वीर पुर्खा'
    when 'Gauko Maya' then 'गाउँको माया'
    when 'Sanskritiko Naya Yatra' then 'संस्कृतिको नयाँ यात्रा'
    when 'Yogmaya' then 'योगमाया'
    when 'Sathi Lai Chithi' then 'साथीलाई चिठी'
    when 'Tyo Feri Farkala?' then 'त्यो फेरि फर्कला ?'
    when 'Paryaparyatan ka Sambhavana ra Aayam' then 'पर्यापर्यटनका सम्भावना र आयाम'
    when 'Lau Aayo Taja Khabar' then 'लौ आयो ताजा खबर'
    when 'Safalta Ko Katha' then 'सफलताको कथा'
    when 'Krishishala Ma Ek Din' then 'कृषिशालामा एक दिन'
    when 'Rara Bhraman' then 'रारा भ्रमण'
    when 'Jalsrot Ra Urja' then 'जलस्रोत र ऊर्जा'
    when 'Vyakaran' then 'व्याकरण'
    when 'Byabaharik Lekhan' then 'व्यावहारिक लेखन'
    when 'Sirjanatmak Lekhan Ra Nibandha' then 'सिर्जनात्मक लेखन र निबन्ध'
    when 'Sunai Ra Bolai Sip' then 'सुनाइ र बोलाइ सिप'
    when 'Aamako Sapana' then 'आमाको सपना'
    when 'Birahini Damayanti' then 'विरहिणी दमयन्ती'
    when 'Ghanaghasyako Ukalo Katda' then 'घनघस्याको उकालो काट्दा'
    when 'Byabasayik Patra' then 'व्यावसायिक पत्र'
    when 'Ek Chihan' then 'एक चिहान'
    when 'Stephen William Hawking' then 'स्टिफन विलियम हकिङ'
    when 'Hamilai Bolaunchan Himchuli' then 'हामीलाई बोलाउँछन् हिमचुली'
    when 'Matritwa' then 'मातृत्व'
    when 'Gorkhe' then 'गोर्खे'
    when 'Nepali Pahichan' then 'नेपाली पहिचान'
    when 'Sahakari' then 'सहकारी'
    when 'Jeevan Marga' then 'जीवन मार्ग'
    else title_ne
  end
  where subject_id in (select id from public.subjects where slug = 'nepali');

  get diagnostics v_updated = row_count;
  raise notice 'Updated % Nepali chapters to Devanagari.', v_updated;
end $$;
