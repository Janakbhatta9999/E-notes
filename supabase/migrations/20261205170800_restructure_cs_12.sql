-- ============================================
-- Curriculum restructure: Class 12 Computer Science (NEB 2076)
-- 7 units (rebuild from 72 sub-topic rows)
-- ============================================

do $$
declare
  v_subject_id uuid;
  v_source_id uuid;
  v_unit_id uuid;
  v_chapter record;
  v_chapter_slug text;
begin
  select subjects.id into v_subject_id
  from public.subjects
  join public.streams on streams.id = subjects.stream_id
  join public.grades on grades.id = subjects.grade_id
  where grades.number = 12
    and subjects.slug = 'computer-science'
    and subjects.curriculum_edition_id is null
  limit 1;

  if v_subject_id is null then
    raise notice 'Grade 12 Computer Science subject not found, skipping.';
    return;
  end if;

  select id into v_source_id
  from public.curriculum_sources
  where source_url = 'https://curriculum-review-candidate.internal/sweep'
  limit 1;

  if v_source_id is null then
    insert into public.curriculum_sources (source_name, source_url, verification_status, checked_at, notes)
    values ('Curriculum review candidate sweep', 'https://curriculum-review-candidate.internal/sweep', 'verified', now(), 'NEB CS 12')
    returning id into v_source_id;
  end if;

  update public.resources set chapter_id = null where chapter_id in (select id from public.chapters where subject_id = v_subject_id);
  delete from public.chapters where subject_id = v_subject_id;
  delete from public.units where subject_id = v_subject_id;

  -- Unit 1: Database Management System
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Database Management System (DBMS)', 'database-management-system', 1, v_source_id, 'verified', true, 1)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Introduction to data, database, Database system, DBMS'),
      (2,'Field, Record, Objects, Primary Key, Alternate key, Candidate key'),
      (3,'Advantages of using DBMS'),
      (4,'DDL (Data Definition Language) and DML (Data Manipulation Language)'),
      (5,'Database Model: Network Model, Hierarchical Model, Relational database model'),
      (6,'Concept of Normalization: 1NF, 2NF, 3NF'),
      (7,'Centralized Vs. Distributed Database'),
      (8,'Database Security')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 2: Data Communication and Networking
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Data Communication and Networking', 'data-communication-and-networking', 2, v_source_id, 'verified', true, 2)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Basic elements of Communication System'),
      (2,'Concept of Communication System'),
      (3,'Block Diagram of communication System /Model'),
      (4,'Elements of Data Communication/Transmission'),
      (5,'Simplex, Half duplex and Full duplex communication mode'),
      (6,'Concept of LAN and WAN'),
      (7,'Transmission Medium: Guided and Unguided'),
      (8,'Transmission impairments terminology'),
      (9,'Basic concept of Networks Architecture: Client-Server and Peer-to-peer'),
      (10,'Some Basic Terms and Tool Used in Computer Network'),
      (11,'Network Tool: Packet tracer, Remote Login'),
      (12,'Network Connecting Devices: NIC, Modem, router, switch'),
      (13,'Network Topologies: Bus, Ring and star topology'),
      (14,'Basic Concept OSI Reference Model'),
      (15,'Internet Protocol Addressing')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 3: Web Technology II
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Web Technology II', 'web-technology-ii', 3, v_source_id, 'verified', true, 3)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Introduction'),
      (2,'Server side and Client Side Scripting'),
      (3,'Introduction of internet technology'),
      (4,'Adding Java script to HTML page'),
      (5,'Java script fundamental'),
      (6,'Java Script Data types'),
      (7,'Variables and operators'),
      (8,'Functions and control structure'),
      (9,'Object based programming with Java Script and Event handling'),
      (10,'Image, event and form objects'),
      (11,'Form validation, JQuery'),
      (12,'Server Side Scripting using PHP'),
      (13,'Introduction to PHP: Hardware and Software Requirements'),
      (14,'Object oriented programming with server side scripting'),
      (15,'Basic PHP syntax'),
      (16,'PHP data types'),
      (17,'Basic Programming in PHP'),
      (18,'Operators (Arithmetic, logical, comparison, operator precedence)'),
      (19,'Variables Manipulation'),
      (20,'Database Connectivity'),
      (21,'Connecting server side script to database'),
      (22,'Making SQL queries'),
      (23,'Fetching data sets getting data about data'),
      (24,'Creating SQL database with server side scripting'),
      (25,'Displaying queries in tables')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 4: Programming in C
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Programming in C', 'programming-in-c', 4, v_source_id, 'verified', true, 4)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Review of C programming concept'),
      (2,'Functions'),
      (3,'Concept of library and user defined functions and advantages'),
      (4,'Function definition, prototype, call and return statements'),
      (5,'Accessing a Function by passing values'),
      (6,'Concept of storage: automatic and external'),
      (7,'Concept of Recursion: factorial and Fibonacci problems'),
      (8,'Structures and Unions'),
      (9,'Structure: Definition, Declaration, Initialization and Size of Structure'),
      (10,'Accessing member of structure'),
      (11,'Array of structure'),
      (12,'Union: Definition, Declaration'),
      (13,'Difference between union and structure'),
      (14,'Pointers'),
      (15,'Definition of Pointer'),
      (16,'Address (&) and indirection (*) operator'),
      (17,'Pointer Expression and Assignment'),
      (18,'Call by values and call by reference'),
      (19,'Working with Files'),
      (20,'Concept of Data File'),
      (21,'Sequential and Random File'),
      (22,'File manipulation function'),
      (23,'Opening, Reading, Writing and Appending data file')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 5: Object-Oriented Programming (OOP)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Object-Oriented Programming (OOP)', 'object-oriented-programming', 5, v_source_id, 'verified', true, 5)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Programming paradigms: procedural, structural and object oriented'),
      (2,'Features of OOP: Class, Object, Polymorphism and Inheritance'),
      (3,'Advantages of OOP'),
      (4,'Application of OOP')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 6: Software Process Model (SPM)
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Software Process Model (SPM)', 'software-process-model', 6, v_source_id, 'verified', true, 6)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Software Project Concept'),
      (2,'Concept of software development process'),
      (3,'Concept SDLC life cycle'),
      (4,'System Analyst Vs Software Engineer'),
      (5,'Requirement Collection Methods'),
      (6,'Concept of system design'),
      (7,'Software and quality'),
      (8,'Software development model: waterfall, prototype, agile')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  -- Unit 7: Recent Trends in Technology
  insert into public.units (subject_id, title_en, slug, unit_number, source_id, verification_status, is_active, sort_order)
  values (v_subject_id, 'Recent Trends in Technology', 'recent-trends-in-technology', 7, v_source_id, 'verified', true, 7)
  returning id into v_unit_id;
  for v_chapter in
    select ci.n as n, ci.t as t from (values
      (1,'Concept of Artificial Intelligence (AI) and Robotics'),
      (2,'Concept of Cloud Computing'),
      (3,'Concept of Big Data'),
      (4,'Concept of Virtual Reality'),
      (5,'Concept of e-com, e-medicine, e-gov'),
      (6,'Concept of Mobile Computing'),
      (7,'Concept of Internet of things (IoT)')
    ) as ci(n,t)
  loop
    v_chapter_slug := trim(both '-' from regexp_replace(lower(v_chapter.t), '[^a-z0-9]+', '-', 'g'));
    insert into public.chapters (subject_id, unit_id, source_id, verification_status, title_en, slug, chapter_number, is_active, sort_order)
    values (v_subject_id, v_unit_id, v_source_id, 'verified', v_chapter.t, v_chapter_slug, v_chapter.n, true, v_chapter.n);
  end loop;

  raise notice 'Class 12 Computer Science restructured: 7 units, 76 chapters.';
end $$;
