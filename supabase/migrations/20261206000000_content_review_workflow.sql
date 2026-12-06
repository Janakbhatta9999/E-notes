-- Translation review status + content review workflow
create table if not exists public.content_reviews (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid references public.resources(id) on delete cascade,
  reviewer_id uuid,
  status text not null check (status in ('draft','pending_review','approved','rejected','published','unpublished')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.translation_reviews (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid references public.chapters(id) on delete cascade,
  locale text not null check (locale in ('en','ne')),
  status text not null default 'draft' check (status in ('draft','pending_review','approved','rejected')),
  reviewer_id uuid,
  notes text,
  created_at timestamptz not null default now()
);

alter table public.chapters add column if not exists translation_status text default 'draft';