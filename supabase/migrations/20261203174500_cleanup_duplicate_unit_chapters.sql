-- FINAL CURRICULUM CLEANUP — remove duplicate unit-as-chapter rows
-- For subjects where CDC defines units with topics (Chemistry, Biology, Math, Business Math),
-- the unit IS the chapter — no separate chapter rows should exist.
-- Only Physics has real chapters within units.
-- Delete all chapter rows where chapter title matches unit title (redundant duplicates).

do $$
declare
  v_deleted integer;
begin
  -- Delete chapters where title matches unit title (unit-as-chapter duplicates)
  delete from public.chapters c
  using public.units u
  where c.unit_id = u.id
    and lower(trim(c.title_en)) = lower(trim(u.title_en))
    and c.chapter_number = 1;

  get diagnostics v_deleted = row_count;

  raise notice 'Deleted % duplicate unit-as-chapter rows.', v_deleted;
end
$$;
