do $$
declare
  v_part1_url constant text := 'http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9694&ext=pdf';
  v_part3_url constant text := 'http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9721&ext=pdf';
  v_business_math_url constant text := 'http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9740&ext=pdf';
  v_seed constant jsonb := $management_curriculum_seed$
[
  {
    "grade": 11,
    "subject_slug": "accountancy",
    "source_url": "http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9694&ext=pdf",
    "units": [
      {"number": 1, "title": "Accounting Records and Accounting Concepts", "chapters": [
        {"title": "1.1 Accounting Records and Theoretical Concepts of Accounting"},
        {"title": "1.2 Recording Transactions"}
      ]},
      {"number": 2, "title": "Various Accounting Concepts", "chapters": [
        {"title": "2.1 Modern Banking System and Bank Reconciliation Statement"},
        {"title": "2.2 Journal Vouchers and Adjusted Trial Balance"},
        {"title": "2.3 Accounting for Fixed Assets"},
        {"title": "2.4 Accounting for Reserves and Provisions"}
      ]},
      {"number": 3, "title": "Financial Statements", "chapters": [
        {"title": "3.1 Financial Statements of Sole Traders and Partnership Firms"},
        {"title": "3.2 Accounting for Not-for-Profit Organizations"},
        {"title": "3.3 Single-Entry and Double-Entry Accounting Systems"}
      ]},
      {"number": 4, "title": "Government Accounting", "chapters": [
        {"title": "4.1 Government Accounting in Nepal"}
      ]}
    ]
  },
  {
    "grade": 12,
    "subject_slug": "accountancy",
    "source_url": "http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9694&ext=pdf",
    "units": [
      {"number": 1, "title": "Company Accounting", "chapters": [
        {"title": "1.1 Corporate Concept"},
        {"title": "1.2 Share Accounting"},
        {"title": "1.3 Debenture Accounting"}
      ]},
      {"number": 2, "title": "Company Financial Statements", "chapters": [
        {"title": "2.1 Corporate Financial Statements"},
        {"title": "2.2 Worksheet"},
        {"title": "2.3 Cash Flow Statement"}
      ]},
      {"number": 3, "title": "Cost Accounting", "chapters": [
        {"title": "3.1 Concept of Cost Accounting"},
        {"title": "3.2 Materials and Materials Control Accounting"},
        {"title": "3.3 Labour Accounting"},
        {"title": "3.4 Overhead and Indirect Expense Accounting"},
        {"title": "3.5 Unit or Production Cost Determination"},
        {"title": "3.7 Cost Reconciliation Statement"}
      ]},
      {"number": 4, "title": "Use of Computers in Accounting", "chapters": [
        {"title": "4.1 Use of Computers in Accounting"}
      ]}
    ]
  },
  {
    "grade": 11,
    "subject_slug": "economics",
    "source_url": "http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9721&ext=pdf",
    "units": [
      {"number": 1, "title": "Basic Concepts of Economics and Allocation of Resources", "chapters": [
        {"title": "Definition of Economics"},
        {"title": "Positive and Normative Economics"},
        {"title": "Microeconomics and Macroeconomics"},
        {"title": "Types of Goods"},
        {"title": "Factors of Production"}
      ]},
      {"number": 2, "title": "Microeconomics", "chapters": [
        {"title": "Demand, Supply and Market Equilibrium"},
        {"title": "Elasticity of Demand and Supply"},
        {"title": "Consumer Behaviour"},
        {"title": "Theory of Production"}
      ]},
      {"number": 3, "title": "Macroeconomics", "chapters": [
        {"title": "Introduction to Macroeconomics"},
        {"title": "National Income Accounting"},
        {"title": "Money and Inflation"}
      ]},
      {"number": 4, "title": "Development Economics", "chapters": [
        {"title": "Economic Development, Growth and Capital Formation"}
      ]},
      {"number": 5, "title": "Nepalese Economy", "chapters": [
        {"title": "Review of Nepal's Economy"},
        {"title": "Natural Resources of Nepal"},
        {"title": "Agriculture"},
        {"title": "Manufacturing and Tourism Industries"},
        {"title": "Transport and Communications"}
      ]},
      {"number": 6, "title": "Quantitative Methods for Economics", "chapters": [
        {"title": "Mathematics in Economics: Importance and Applications"},
        {"title": "Straight-Line Equations"},
        {"title": "Differential Calculus"}
      ]}
    ]
  },
  {
    "grade": 12,
    "subject_slug": "economics",
    "source_url": "http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9721&ext=pdf",
    "units": [
      {"number": 1, "title": "Basic Concepts of Economics and Allocation of Resources", "chapters": [
        {"title": "Scarcity and Choice"},
        {"title": "Opportunity Cost"},
        {"title": "Production Possibility Curve"},
        {"title": "Allocation of Resources"},
        {"title": "Division of Labour and Specialisation"},
        {"title": "Economic Systems"}
      ]},
      {"number": 2, "title": "Microeconomics", "chapters": [
        {"title": "Markets and Revenue Curves"},
        {"title": "Cost Curves"},
        {"title": "Price and Output Determination"},
        {"title": "Factor Pricing"}
      ]},
      {"number": 3, "title": "Macroeconomics", "chapters": [
        {"title": "Banking System and Monetary Policy"},
        {"title": "Government Finance"},
        {"title": "International Trade"}
      ]},
      {"number": 4, "title": "Development Economics", "chapters": [
        {"title": "Poverty, Inequality and Unemployment: Concepts"},
        {"title": "Causes of Poverty and Inequality and Measures to Reduce Them"},
        {"title": "Types of Unemployment and Job Creation Measures"},
        {"title": "Human Resources: Concept and Role"},
        {"title": "Human Development Indicators and the Human Development Index"},
        {"title": "Nepal's Population: Current State, Structure, Distribution and Growth"}
      ]},
      {"number": 5, "title": "Nepalese Economy", "chapters": [
        {"title": "Foreign Trade and Foreign Employment in Nepal"},
        {"title": "Development Planning in Nepal"},
        {"title": "Sustainable Development Goals and Nepal"}
      ]},
      {"number": 6, "title": "Basic Statistics", "chapters": [
        {"title": "Review of Basic Statistical Concepts"},
        {"title": "Data Collection"},
        {"title": "Dispersion, Coefficient of Variation and Variance"},
        {"title": "Price Index Numbers"}
      ]}
    ]
  },
  {
    "grade": 11,
    "subject_slug": "business-mathematics",
    "source_url": "http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9740&ext=pdf",
    "units": [
      {"number": 1, "title": "Algebra", "chapters": [
        {"title": "1.1 Linear Functions, Equations and Inequalities"},
        {"title": "1.2 Applications"},
        {"title": "1.3 Systems of Linear Equations"},
        {"title": "1.4 Applications"},
        {"title": "1.5 Quadratic Functions and Equations"},
        {"title": "1.6 Applications"},
        {"title": "1.7 Exponential and Logarithmic Functions"},
        {"title": "1.8 Computer Work: Excel for Linear and Quadratic Functions and Equations"}
      ]},
      {"number": 2, "title": "Calculus", "chapters": [
        {"title": "2.1 Limits and Continuity"},
        {"title": "2.2 Differentiation"},
        {"title": "2.3 Applications"},
        {"title": "2.4 Indefinite Integration"}
      ]},
      {"number": 3, "title": "Financial Mathematics", "chapters": [
        {"title": "3.1 Financial Mathematics"},
        {"title": "3.2 Computer Work: Excel for Financial Mathematics"}
      ]},
      {"number": 4, "title": "Linear Programming Problem", "chapters": [
        {"title": "4.1 Linear Programming Problem"},
        {"title": "4.2 Computer Work: Excel for the Graphical Method of Solving LPP"}
      ]},
      {"number": 5, "title": "Statistics", "chapters": [
        {"title": "5.1 Measures of Central Tendency"},
        {"title": "5.2 Measures of Dispersion"},
        {"title": "5.3 Computer Work: Excel for Central Tendency and Dispersion"}
      ]},
      {"number": 6, "title": "Probability", "chapters": [
        {"title": "6.1 Permutation and Combination"},
        {"title": "6.2 Probability"},
        {"title": "6.3 Computer Work: Excel for Permutation, Combination, Probability and Basic Laws"}
      ]}
    ]
  },
  {
    "grade": 12,
    "subject_slug": "business-mathematics",
    "source_url": "http://lib.moecdc.gov.np/elibrary/pages/download.php?direct=1&noattach=true&ref=9740&ext=pdf",
    "units": [
      {"number": 1, "title": "Algebra", "chapters": [
        {"title": "1.1 Matrices and Determinants"},
        {"title": "1.2 Computer Work: Excel for Matrix Algebra"}
      ]},
      {"number": 2, "title": "Calculus", "chapters": [
        {"title": "2.1 Applications of Derivatives"},
        {"title": "2.2 Definite Integral and its Applications"},
        {"title": "2.3 Differential Equations and Applications"}
      ]},
      {"number": 3, "title": "Financial Mathematics", "chapters": [
        {"title": "3.1 Financial Mathematics"},
        {"title": "3.2 Computer Work: Excel for Financial Mathematics"}
      ]},
      {"number": 4, "title": "Linear Programming Problem", "chapters": [
        {"title": "4.1 Linear Programming"},
        {"title": "4.2 Computer Work: Online Simplex Method"}
      ]},
      {"number": 5, "title": "Statistics", "chapters": [
        {"title": "5.1 Skewness"},
        {"title": "5.2 Correlation"},
        {"title": "5.3 Regression"},
        {"title": "5.4 Computer Work: Excel for Skewness, Five-Number Summary, Correlation and Regression"}
      ]},
      {"number": 6, "title": "Probability", "chapters": [
        {"title": "6.1 Probability"},
        {"title": "6.2 Random Variables"},
        {"title": "6.3 Binomial Distribution"},
        {"title": "6.4 Computer Work: Excel for Conditional Probability, Bayes' Theorem, Expected Value and Binomial Probability"}
      ]}
    ]
  }
]
$management_curriculum_seed$::jsonb;
  v_entry jsonb;
  v_unit jsonb;
  v_chapter jsonb;
  v_grade integer;
  v_unit_number integer;
  v_chapter_order integer;
  v_source_id uuid;
  v_subject_id uuid;
  v_unit_id uuid;
  v_chapter_id uuid;
  v_subject_slug text;
  v_unit_title text;
  v_unit_slug text;
  v_chapter_title text;
  v_chapter_slug text;
  v_count integer;
begin
  insert into public.curriculum_sources (
    source_name,
    source_url,
    verification_status,
    checked_at,
    notes
  )
  values
    (
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 1 (Accountancy; library ref. 9694)',
      v_part1_url,
      'verified',
      now(),
      'Official CDC Digital Library record 9694. Accountancy Scope and Sequence of Contents, pages 56-74. English headings are translations of the listed Nepali headings; lower-level learning outcomes were not promoted as chapters.'
    ),
    (
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 3 (Optional Subject)',
      v_part3_url,
      'verified',
      now(),
      'Official CDC Part 3 PDF. Biology, Business Studies, and Computer Science headings remain covered by this source; Economics Scope and Sequence of Contents, pages 66-81 (CDC Digital Library record 9721), is now also verified. Economics titles are English translations of the listed Nepali headings.'
    ),
    (
      'CDC Secondary Education Curriculum 2076 Grade 11-12 Part 4 (Business Mathematics; library ref. 9740)',
      v_business_math_url,
      'verified',
      now(),
      'Official CDC Digital Library record 9740. Business Mathematics Scope and Sequence of Contents, pages 55-61. Numbered content headings, including the listed computer-work sections, are retained.'
    )
  on conflict (source_url) do update
    set source_name = excluded.source_name,
        verification_status = 'verified',
        checked_at = excluded.checked_at,
        notes = excluded.notes;

  for v_entry in
    select entry.value
    from jsonb_array_elements(v_seed) as entry(value)
  loop
    v_grade := (v_entry ->> 'grade')::integer;
    v_subject_slug := v_entry ->> 'subject_slug';

    select id
    into v_source_id
    from public.curriculum_sources
    where source_url = v_entry ->> 'source_url'
      and verification_status = 'verified';

    select subjects.id
    into v_subject_id
    from public.subjects
    join public.streams on streams.id = subjects.stream_id
    join public.grades on grades.id = subjects.grade_id
    where streams.slug = 'management'
      and grades.number = v_grade
      and subjects.slug = v_subject_slug
      and subjects.curriculum_edition_id is null;

    if v_source_id is null or v_subject_id is null then
      raise exception 'Could not find verified CDC source or unversioned Management Grade % subject %.',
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
        raise exception 'Conflicting Management unit for Grade % %: %.',
          v_grade, v_subject_slug, v_unit_title;
      end if;

      for v_chapter, v_chapter_order in
        select item.value, item.ordinality::integer
        from jsonb_array_elements(v_unit -> 'chapters') with ordinality as item(value, ordinality)
        order by item.ordinality
      loop
        v_chapter_title := v_chapter ->> 'title';
        v_chapter_slug := concat(
          'unit-', v_unit_number,
          '-chapter-', v_chapter_order,
          '-',
          trim(both '-' from regexp_replace(lower(v_chapter_title), '[^a-z0-9]+', '-', 'g'))
        );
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
          null,
          null,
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
          raise exception 'Conflicting Management chapter for Grade % %: %.',
            v_grade, v_subject_slug, v_chapter_title;
        end if;
      end loop;
    end loop;
  end loop;

  select count(*)
  into v_count
  from public.units
  join public.subjects on subjects.id = units.subject_id
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug = 'management'
    and grades.number in (11, 12)
    and subjects.slug in ('accountancy', 'economics', 'business-mathematics')
    and units.source_id in (
      select id
      from public.curriculum_sources
      where source_url in (v_part1_url, v_part3_url, v_business_math_url)
    )
    and units.verification_status = 'verified'
    and units.is_active;

  if v_count <> 32 then
    raise exception 'Expected 32 verified Management units from CDC scope-and-sequence sources; found %.', v_count;
  end if;

  select count(*)
  into v_count
  from public.chapters
  join public.subjects on subjects.id = chapters.subject_id
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where streams.slug = 'management'
    and grades.number in (11, 12)
    and subjects.slug in ('accountancy', 'economics', 'business-mathematics')
    and chapters.source_id in (
      select id
      from public.curriculum_sources
      where source_url in (v_part1_url, v_part3_url, v_business_math_url)
    )
    and chapters.verification_status = 'verified'
    and chapters.is_active;

  if v_count <> 109 then
    raise exception 'Expected 109 verified Management chapters from CDC scope-and-sequence sources; found %.', v_count;
  end if;
end
$$;
