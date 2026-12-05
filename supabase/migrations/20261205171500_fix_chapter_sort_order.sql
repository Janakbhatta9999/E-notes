-- Fix: Global sort_order for chapters so units display in correct order
-- Sets sort_order = unit_sort_order * 100 + chapter_number

do $$
declare
  v_updated integer;
begin
  update public.chapters c
  set sort_order = u.sort_order * 100 + c.chapter_number
  from public.units u
  where c.unit_id = u.id;

  get diagnostics v_updated = row_count;
  raise notice 'Updated sort_order for % chapters.', v_updated;
end $$;
