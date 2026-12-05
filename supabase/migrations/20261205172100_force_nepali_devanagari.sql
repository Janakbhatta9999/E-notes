-- Fix: Force ALL Nepali chapters to show Devanagari (set title_en = title_ne)

do $$
declare
  v_updated integer;
begin
  -- First set title_ne where it's null but title_en has Devanagari already (no-op safety)
  -- Then copy title_ne to title_en for all nepali chapters
  update public.chapters
  set title_en = coalesce(title_ne, title_en),
      title_ne = coalesce(title_ne, title_en)
  where subject_id in (select id from public.subjects where slug = 'nepali');

  get diagnostics v_updated = row_count;
  raise notice 'Updated % Nepali chapters.', v_updated;
end $$;
