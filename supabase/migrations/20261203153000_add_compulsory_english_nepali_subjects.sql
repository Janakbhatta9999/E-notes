-- Add compulsory English and Nepali subjects to both streams and both grades
-- Per CDC Secondary Education Curriculum 2076, English and Nepali are compulsory
-- subjects for all Grade 11 and Grade 12 students regardless of stream.

with requested_subjects (stream_slug, grade_number, name_en, name_ne, slug, sort_order) as (
  values
    -- Science Grade 11
    ('science', 11, 'English', 'अंग्रेजी', 'english', 6),
    ('science', 11, 'Nepali', 'नेपाली', 'nepali', 7),
    -- Science Grade 12
    ('science', 12, 'English', 'अंग्रेजी', 'english', 6),
    ('science', 12, 'Nepali', 'नेपाली', 'nepali', 7),
    -- Management Grade 11
    ('management', 11, 'English', 'अंग्रेजी', 'english', 5),
    ('management', 11, 'Nepali', 'नेपाली', 'nepali', 6),
    -- Management Grade 12
    ('management', 12, 'English', 'अंग्रेजी', 'english', 5),
    ('management', 12, 'Nepali', 'नेपाली', 'nepali', 6)
)
insert into public.subjects (stream_id, grade_id, name_en, name_ne, slug, is_active, sort_order)
select streams.id, grades.id, requested.name_en, requested.name_ne, requested.slug, true, requested.sort_order
from requested_subjects requested
join public.streams streams on streams.slug = requested.stream_slug
join public.grades grades on grades.number = requested.grade_number
where not exists (
  select 1
  from public.subjects existing
  where existing.stream_id = streams.id
    and existing.grade_id = grades.id
    and existing.slug = requested.slug
);
