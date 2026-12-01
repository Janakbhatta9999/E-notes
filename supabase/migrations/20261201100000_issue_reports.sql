create table if not exists public.issue_reports (
  id uuid primary key default gen_random_uuid(),
  resource_id uuid references public.resources(id) on delete set null,
  resource_url text check (resource_url is null or char_length(resource_url) <= 500),
  issue_type text not null check (
    issue_type in ('broken_file', 'incorrect_label', 'unreadable_file', 'content_concern', 'other')
  ),
  details text check (details is null or char_length(details) <= 1000),
  status text not null default 'new' check (
    status in ('new', 'reviewing', 'resolved', 'dismissed')
  ),
  created_at timestamptz not null default now()
);

create index if not exists issue_reports_status_created_idx
  on public.issue_reports (status, created_at desc);

alter table public.issue_reports enable row level security;

revoke all on public.issue_reports from anon, authenticated;
grant insert (resource_id, resource_url, issue_type, details)
  on public.issue_reports
  to anon, authenticated;

drop policy if exists "Public can submit new issue reports" on public.issue_reports;
create policy "Public can submit new issue reports"
  on public.issue_reports for insert to anon, authenticated
  with check (status = 'new');
