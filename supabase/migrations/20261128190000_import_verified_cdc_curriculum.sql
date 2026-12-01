do $$
declare
  v_seed constant jsonb := $curriculum_seed$
[
  {
    "grade": 11,
    "subject_slug": "chemistry",
    "source_name": "CDC Secondary Education Curriculum 2076 Grade 11-12 Part 4 (Optional Subject), Chemistry",
    "source_url": "https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%204%20(Optional%20Subject)_Eng._8zwvgdp.pdf",
    "source_notes": "Official CDC Chemistry curriculum for Grades 11 and 12, subject codes Che.301 and Che.302. Verified against section 4, Scope and Sequence of Contents (Theory).",
    "units": [
      {
        "number": 1,
        "title": "General and Physical Chemistry",
        "chapters": [
          {"number": 1, "title": "Foundation and Fundamentals"},
          {"number": 2, "title": "Stoichiometry"},
          {"number": 3, "title": "Atomic Structure"},
          {"number": 4, "title": "Classification of Elements and Periodic Table"},
          {"number": 5, "title": "Chemical Bonding and Shapes of Molecules"},
          {"number": 6, "title": "Oxidation and Reduction"},
          {"number": 7, "title": "States of Matter"},
          {"number": 8, "title": "Chemical Equilibrium"}
        ]
      },
      {
        "number": 2,
        "title": "Inorganic Chemistry",
        "chapters": [
          {"number": 9, "title": "Chemistry of Non-metals"},
          {"number": 10, "title": "Chemistry of Metals"},
          {"number": 11, "title": "Bio-inorganic Chemistry"}
        ]
      },
      {
        "number": 3,
        "title": "Organic Chemistry",
        "chapters": [
          {"number": 12, "title": "Basic Concept of Organic Chemistry"},
          {"number": 13, "title": "Fundamental Principles of Organic Chemistry"},
          {"number": 14, "title": "Hydrocarbons"},
          {"number": 15, "title": "Aromatic Hydrocarbons"}
        ]
      },
      {
        "number": 4,
        "title": "Applied Chemistry",
        "chapters": [
          {"number": 16, "title": "Fundamentals of Applied Chemistry"},
          {"number": 17, "title": "Modern Chemical Manufactures"}
        ]
      }
    ]
  },
  {
    "grade": 12,
    "subject_slug": "chemistry",
    "source_name": "CDC Secondary Education Curriculum 2076 Grade 11-12 Part 4 (Optional Subject), Chemistry",
    "source_url": "https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C2076%20Grade%2011-12%20Part%204%20(Optional%20Subject)_Eng._8zwvgdp.pdf",
    "source_notes": "Official CDC Chemistry curriculum for Grades 11 and 12, subject codes Che.301 and Che.302. Verified against section 4, Scope and Sequence of Contents (Theory).",
    "units": [
      {
        "number": 1,
        "title": "General and Physical Chemistry",
        "chapters": [
          {"number": 1, "title": "Volumetric Analysis"},
          {"number": 2, "title": "Ionic Equilibrium"},
          {"number": 3, "title": "Chemical Kinetics"},
          {"number": 4, "title": "Thermodynamics"},
          {"number": 5, "title": "Electrochemistry"}
        ]
      },
      {
        "number": 2,
        "title": "Inorganic Chemistry",
        "chapters": [
          {"number": 6, "title": "Transition Metals"},
          {"number": 7, "title": "Studies of Heavy Metals"}
        ]
      },
      {
        "number": 3,
        "title": "Organic Chemistry",
        "chapters": [
          {"number": 8, "title": "Haloalkanes"},
          {"number": 9, "title": "Haloarenes"},
          {"number": 10, "title": "Alcohols"},
          {"number": 11, "title": "Phenols"},
          {"number": 12, "title": "Ethers"},
          {"number": 13, "title": "Aldehydes and Ketones"},
          {"number": 14, "title": "Carboxylic Acid and its Derivatives"},
          {"number": 15, "title": "Nitro Compounds"},
          {"number": 16, "title": "Amines"},
          {"number": 17, "title": "Organometallic Compounds"}
        ]
      },
      {
        "number": 4,
        "title": "Applied Chemistry",
        "chapters": [
          {"number": 18, "title": "Chemistry in the Service of Mankind"},
          {"number": 19, "title": "Cement"},
          {"number": 20, "title": "Paper and Pulp"},
          {"number": 21, "title": "Nuclear Chemistry and Applications of Radioactivity"}
        ]
      }
    ]
  },
  {
    "grade": 11,
    "subject_slug": "mathematics",
    "source_name": "CDC Secondary Education Curriculum Grade 11-12 Part 5 (Optional Subject), Mathematics",
    "source_url": "https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C%202076%20Grade%2011-12%20Part%205%20(Optional%20Subject)_txyddsj.pdf",
    "source_notes": "Official CDC Part 5 PDF. The Mathematics curriculum within the volume is labeled 2078, grades 11 and 12, subject codes MTH.401 and MTH.402. Verified against section 4, Scope and Sequence of Contents. Decimal section numbers are retained in chapter titles.",
    "units": [
      {
        "number": 1,
        "title": "Algebra",
        "chapters": [
          {"title": "1.1 Logic and Set"},
          {"title": "1.2 Real Numbers"},
          {"title": "1.3 Function"},
          {"title": "1.4 Curve Sketching"},
          {"title": "1.5 Sequence and Series"},
          {"title": "1.6 Matrices and Determinants"},
          {"title": "1.7 Quadratic Equation"},
          {"title": "1.8 Complex Number"}
        ]
      },
      {
        "number": 2,
        "title": "Trigonometry",
        "chapters": [
          {"title": "2.1 Inverse Circular Functions"},
          {"title": "2.2 Trigonometric Equations and General Values"}
        ]
      },
      {
        "number": 3,
        "title": "Analytic Geometry",
        "chapters": [
          {"title": "3.1 Straight Line"},
          {"title": "3.2 Pair of Straight Lines"},
          {"title": "3.3 Coordinates in Space"}
        ]
      },
      {
        "number": 4,
        "title": "Vectors",
        "chapters": [
          {"title": "4.1 Vectors"}
        ]
      },
      {
        "number": 5,
        "title": "Statistics and Probability",
        "chapters": [
          {"title": "5.1 Measure of Dispersion"},
          {"title": "5.2 Probability"}
        ]
      },
      {
        "number": 6,
        "title": "Calculus",
        "chapters": [
          {"title": "6.1 Limits and Continuity"},
          {"title": "6.2 Derivatives"},
          {"title": "6.3 Anti-derivatives"}
        ]
      },
      {
        "number": 7,
        "title": "Computational Methods or Mechanics",
        "chapters": [
          {"title": "7.1 Numerical Computation", "description": "Computational Methods option; the curriculum lists Mechanics as the alternative."},
          {"title": "7.2 Numerical Integration", "description": "Computational Methods option; the curriculum lists Mechanics as the alternative."},
          {"title": "7.1 Statics", "description": "Mechanics option; the curriculum lists Computational Methods as the alternative."},
          {"title": "7.2 Dynamics", "description": "Mechanics option; the curriculum lists Computational Methods as the alternative."}
        ]
      }
    ]
  },
  {
    "grade": 12,
    "subject_slug": "mathematics",
    "source_name": "CDC Secondary Education Curriculum Grade 11-12 Part 5 (Optional Subject), Mathematics",
    "source_url": "https://giwmscdnone.gov.np/media/pdf_upload/Secondary%20Education%20Curriculum%2C%202076%20Grade%2011-12%20Part%205%20(Optional%20Subject)_txyddsj.pdf",
    "source_notes": "Official CDC Part 5 PDF. The Mathematics curriculum within the volume is labeled 2078, grades 11 and 12, subject codes MTH.401 and MTH.402. Verified against section 4, Scope and Sequence of Contents. Decimal section numbers are retained in chapter titles.",
    "units": [
      {
        "number": 1,
        "title": "Algebra",
        "chapters": [
          {"title": "1.1 Permutation and Combination"},
          {"title": "1.2 Binomial Theorem"},
          {"title": "1.3 Complex Numbers"},
          {"title": "1.4 Sequence and Series"},
          {"title": "1.5 Matrix Based System of Linear Equation"}
        ]
      },
      {
        "number": 2,
        "title": "Trigonometry",
        "chapters": [
          {"title": "2.1 Properties of a Triangle"},
          {"title": "2.2 Solution of Triangle"}
        ]
      },
      {
        "number": 3,
        "title": "Analytic Geometry",
        "chapters": [
          {"title": "3.1 Conic Section"}
        ]
      },
      {
        "number": 4,
        "title": "Vectors",
        "chapters": [
          {"title": "4.1 Product of Vectors"}
        ]
      },
      {
        "number": 5,
        "title": "Statistics and Probability",
        "chapters": [
          {"title": "5.1 Correlation and Regression"},
          {"title": "5.2 Probability"}
        ]
      },
      {
        "number": 6,
        "title": "Calculus",
        "chapters": [
          {"title": "6.1 Derivatives"},
          {"title": "6.2 Anti-derivatives"},
          {"title": "6.3 Differential Equations"}
        ]
      },
      {
        "number": 7,
        "title": "Computational Methods or Mechanics",
        "chapters": [
          {"title": "7.1 System of Linear Equations", "description": "Computational Methods option; the curriculum lists Mechanics as the alternative."},
          {"title": "7.2 Linear Programming Problems", "description": "Computational Methods option; the curriculum lists Mechanics as the alternative."},
          {"title": "7.1 Statics", "description": "Mechanics option; the curriculum lists Computational Methods as the alternative."},
          {"title": "7.2 Dynamics", "description": "Mechanics option; the curriculum lists Computational Methods as the alternative."}
        ]
      }
    ]
  }
]
$curriculum_seed$::jsonb;
  v_entry jsonb;
  v_unit jsonb;
  v_chapter jsonb;
  v_grade integer;
  v_unit_number integer;
  v_chapter_number integer;
  v_chapter_order integer;
  v_source_id uuid;
  v_subject_id uuid;
  v_unit_id uuid;
  v_chapter_id uuid;
  v_source_name text;
  v_source_url text;
  v_source_notes text;
  v_subject_slug text;
  v_unit_title text;
  v_unit_slug text;
  v_chapter_title text;
  v_chapter_slug text;
begin
  for v_entry in
    select entry.value
    from jsonb_array_elements(v_seed) as entry(value)
  loop
    v_grade := (v_entry ->> 'grade')::integer;
    v_subject_slug := v_entry ->> 'subject_slug';
    v_source_name := v_entry ->> 'source_name';
    v_source_url := v_entry ->> 'source_url';
    v_source_notes := v_entry ->> 'source_notes';

    insert into public.curriculum_sources (
      subject_id,
      source_name,
      source_url,
      verification_status,
      checked_at,
      notes
    )
    values (
      null,
      v_source_name,
      v_source_url,
      'verified',
      now(),
      v_source_notes
    )
    on conflict (source_url) do update
      set source_name = excluded.source_name,
          verification_status = 'verified',
          checked_at = excluded.checked_at,
          notes = excluded.notes
    returning id into v_source_id;

    select subjects.id
    into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'science'
      and grades.number = v_grade
      and subjects.slug = v_subject_slug
      and subjects.curriculum_edition_id is null;

    if v_subject_id is null then
      raise exception 'Could not find unversioned Science Grade % subject %; no curriculum rows were imported.',
        v_grade, v_subject_slug;
    end if;

    for v_unit in
      select item.value
      from jsonb_array_elements(v_entry -> 'units') as item(value)
      order by (item.value ->> 'number')::integer
    loop
      v_unit_number := (v_unit ->> 'number')::integer;
      v_unit_title := v_unit ->> 'title';
      v_unit_slug := trim(both '-' from regexp_replace(lower(v_unit_title), '[^a-z0-9]+', '-', 'g'));
      v_unit_id := null;

      insert into public.units as existing_units (
        subject_id,
        title_en,
        slug,
        unit_number,
        source_id,
        verification_status,
        is_active,
        sort_order
      )
      values (
        v_subject_id,
        v_unit_title,
        v_unit_slug,
        v_unit_number,
        v_source_id,
        'verified',
        true,
        v_unit_number
      )
      on conflict (subject_id, slug) do update
        set unit_number = excluded.unit_number,
            source_id = excluded.source_id,
            verification_status = 'verified',
            is_active = true,
            sort_order = excluded.sort_order
        where existing_units.title_en = excluded.title_en
      returning id into v_unit_id;

      if v_unit_id is null then
        raise exception 'Conflicting unit for Science Grade % %: %.',
          v_grade, v_subject_slug, v_unit_title;
      end if;

      for v_chapter, v_chapter_order in
        select item.value, item.ordinality::integer
        from jsonb_array_elements(v_unit -> 'chapters') with ordinality as item(value, ordinality)
        order by item.ordinality
      loop
        v_chapter_title := v_chapter ->> 'title';
        v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter_title), '[^a-z0-9]+', '-', 'g'));
        v_chapter_number := null;
        if v_chapter ? 'number' then
          v_chapter_number := (v_chapter ->> 'number')::integer;
        end if;
        v_chapter_id := null;

        insert into public.chapters as existing_chapters (
          subject_id,
          unit_id,
          source_id,
          verification_status,
          title_en,
          slug,
          chapter_number,
          description_en,
          is_active,
          sort_order
        )
        values (
          v_subject_id,
          v_unit_id,
          v_source_id,
          'verified',
          v_chapter_title,
          v_chapter_slug,
          v_chapter_number,
          v_chapter ->> 'description',
          true,
          v_unit_number * 1000 + v_chapter_order
        )
        on conflict (subject_id, slug) do update
          set unit_id = excluded.unit_id,
              source_id = excluded.source_id,
              verification_status = 'verified',
              chapter_number = excluded.chapter_number,
              description_en = excluded.description_en,
              is_active = true,
              sort_order = excluded.sort_order
          where existing_chapters.title_en = excluded.title_en
            and (
              existing_chapters.unit_id is null
              or existing_chapters.unit_id = excluded.unit_id
            )
        returning id into v_chapter_id;

        if v_chapter_id is null then
          raise exception 'Conflicting chapter for Science Grade % %: %.',
            v_grade, v_subject_slug, v_chapter_title;
        end if;
      end loop;
    end loop;
  end loop;
end
$$;
