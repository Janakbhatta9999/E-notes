create table if not exists public.admin_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'admin' check (role in ('admin')),
  created_at timestamptz not null default now()
);

alter table public.admin_profiles enable row level security;

revoke all on public.admin_profiles from anon, authenticated;
grant select on public.admin_profiles to authenticated;

drop policy if exists "Users can read their own admin profile" on public.admin_profiles;
create policy "Users can read their own admin profile"
  on public.admin_profiles for select to authenticated
  using (user_id = auth.uid());

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.admin_profiles
    where user_id = auth.uid()
      and role = 'admin'
  );
$$;

grant execute on function public.is_admin() to authenticated;

-- Admin table grants (enforced by RLS below so non-admin student accounts have no access)
grant select, insert, update, delete on public.subjects to authenticated;
grant select, insert, update, delete on public.units to authenticated;
grant select, insert, update, delete on public.chapters to authenticated;
grant select, insert, update, delete on public.resources to authenticated;
grant select, update on public.issue_reports to authenticated;

-- Subjects admin policies
drop policy if exists "Admins can manage subjects" on public.subjects;
create policy "Admins can manage subjects"
  on public.subjects for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Units admin policies
drop policy if exists "Admins can manage units" on public.units;
create policy "Admins can manage units"
  on public.units for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Chapters admin policies
drop policy if exists "Admins can manage chapters" on public.chapters;
create policy "Admins can manage chapters"
  on public.chapters for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Resources admin policies (allows reading drafts and archived items only for admins)
drop policy if exists "Admins can manage resources" on public.resources;
create policy "Admins can manage resources"
  on public.resources for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Issue reports admin policies
drop policy if exists "Admins can view and update issue reports" on public.issue_reports;
create policy "Admins can view and update issue reports"
  on public.issue_reports for select to authenticated
  using (public.is_admin());

drop policy if exists "Admins can update issue reports" on public.issue_reports;
create policy "Admins can update issue reports"
  on public.issue_reports for update to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Storage buckets: private resource-drafts + admin management of published-resources
insert into storage.buckets (id, name, public)
values ('resource-drafts', 'resource-drafts', false)
on conflict (id) do update set public = excluded.public;

drop policy if exists "Admins can manage draft resource files" on storage.objects;
create policy "Admins can manage draft resource files"
  on storage.objects for all to authenticated
  using (bucket_id = 'resource-drafts' and public.is_admin())
  with check (bucket_id = 'resource-drafts' and public.is_admin());

drop policy if exists "Admins can manage published resource files" on storage.objects;
create policy "Admins can manage published resource files"
  on storage.objects for all to authenticated
  using (bucket_id = 'published-resources' and public.is_admin())
  with check (bucket_id = 'published-resources' and public.is_admin());
