do $$
declare
  v_stream_id uuid;
  v_grade_id uuid;
  v_subject_id uuid;
  v_chapter_id uuid;
begin
  select streams.id, grades.id, subjects.id, chapters.id
  into v_stream_id, v_grade_id, v_subject_id, v_chapter_id
  from public.streams
  join public.subjects on subjects.stream_id = streams.id
  join public.grades on grades.id = subjects.grade_id
  join public.chapters on chapters.subject_id = subjects.id
  where streams.slug = 'science'
    and grades.number = 11
    and subjects.slug = 'physics'
    and subjects.is_active
    and chapters.slug = 'physical-quantities'
    and chapters.is_active
    and chapters.verification_status = 'verified';

  if v_chapter_id is null then
    raise exception 'Verified Grade 11 Physics chapter "Physical Quantities" was not found.';
  end if;

  insert into public.resources (
    title,
    slug,
    description,
    language,
    resource_type,
    format,
    stream_id,
    grade_id,
    subject_id,
    chapter_id,
    content,
    source_name,
    source_url,
    rights_status,
    status,
    published_at
  )
  values (
    'Physical Quantities and Units - Grade 11 Physics',
    'grade-11-physics-physical-quantities',
    'Original English notes on SI units, conversions, dimensions, and dimensional checks.',
    'en',
    'notes',
    'web',
    v_stream_id,
    v_grade_id,
    v_subject_id,
    v_chapter_id,
    $note$
PHYSICAL QUANTITIES AND UNITS
Grade 11 Physics | English | Original study note

These notes are an original learning aid, not an official CDC publication. They follow the verified Grade 11 Physics chapter "Physical Quantities."

1. A physical quantity is written as a numerical value together with a unit. For example, 2.5 m describes a length. The number alone is incomplete because the unit tells us the measurement scale.

2. SI base quantities and units
Length - metre (m)
Mass - kilogram (kg)
Time - second (s)
Electric current - ampere (A)
Thermodynamic temperature - kelvin (K)
Amount of substance - mole (mol)
Luminous intensity - candela (cd)

Other units can be formed from these. Speed is measured in m/s, acceleration in m/s^2, and force in newtons:
1 N = 1 kg m/s^2

3. Prefixes and conversion
Prefixes represent powers of ten. Common examples are kilo (k) = 10^3, centi (c) = 10^-2, milli (m) = 10^-3, and micro = 10^-6.

To convert, multiply by a factor equal to one so the old unit cancels.
Example: 72 km/h = 72 x (1000 m / 1 km) x (1 h / 3600 s) = 20 m/s.

4. Dimensions
Dimensions describe the kind of physical quantity, independently of its chosen unit. Use [L] for length, [M] for mass, and [T] for time.
Speed: [L][T]^-1
Acceleration: [L][T]^-2
Force = mass x acceleration: [M][L][T]^-2

5. Dimensional checks
Every term added or equated in a physical equation must have the same dimensions. For s = ut + (1/2)at^2, displacement s, ut, and at^2 all have dimension [L], so the equation is dimensionally consistent. This check can reveal some errors, but it cannot prove an equation is correct or determine dimensionless numerical constants.

Quick practice
1. Convert 250 cm to metres. Answer: 2.50 m.
2. What is the dimension of momentum (mass x velocity)? Answer: [M][L][T]^-1.
3. Is v = u + at dimensionally consistent? Yes: v, u, and at each have dimension [L][T]^-1.

References
CDC, Secondary Education Curriculum 2076 Grade 11-12 Part 2 (Optional Subject), Physics, section 4 (curriculum alignment): https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%202%20(Optional%20Subject)_25lxbj8.pdf
BIPM, The International System of Units (SI): https://www.bipm.org/en/measurement-units
OpenStax, College Physics 2e, section 1.2 (units and conversions): https://openstax.org/books/college-physics-2e/pages/1-2-physical-quantities-and-units
$note$,
    'Original eNotes Nepal note; SI conventions referenced to BIPM',
    'https://www.bipm.org/en/measurement-units',
    'original',
    'published',
    now()
  )
  on conflict (slug) do nothing;
end
$$;
