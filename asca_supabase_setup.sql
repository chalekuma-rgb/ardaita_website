-- ASCA Supabase document and gallery management setup
-- Target project: eukkhlbgmcnhstdfmeea
--
-- Review before running in Supabase SQL Editor.
-- Existing Documents and Gallery buckets are retained.
-- Private-Documents is created as a private bucket.
--
-- Roles:
--   Admin  : full document/gallery management and admin-account management.
--   Editor : upload, edit, replace, publish/unpublish, and reorder documents
--            and gallery images; cannot delete records/files or manage accounts.
--   Public : read published Documents-bucket documents and published gallery images.
--
-- IMPORTANT SECURITY NOTES:
-- 1. PostgreSQL permissive RLS policies are combined with OR. Review the final
--    Storage policy audit at the bottom. Any older broad policy may grant more
--    access than the policies created here.
-- 2. The Gallery bucket is public so published images can be displayed on the
--    public website. Anyone with a public object URL can access that object,
--    even if its gallery_images row is later unpublished.
-- 3. This script does not create Auth users. Create the first Auth user in
--    Supabase Authentication > Users, then grant that user the first Admin role.

begin;

-------------------------------------------------------------------------------
-- 1. ADMIN ROLES AND ROLE FUNCTIONS
-------------------------------------------------------------------------------

alter table public.admin_users
  add column if not exists role text not null default 'admin';

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'admin_users_role_check'
      and conrelid = 'public.admin_users'::regclass
  ) then
    alter table public.admin_users
      add constraint admin_users_role_check
      check (role in ('admin', 'editor'));
  end if;
end
$$;

create or replace function public.current_asca_role()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select au.role
  from public.admin_users as au
  where au.user_id = (select auth.uid())
  limit 1;
$$;

create or replace function public.asca_can_manage_documents()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    public.current_asca_role() in ('admin', 'editor'),
    false
  );
$$;

create or replace function public.asca_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(public.current_asca_role() = 'admin', false);
$$;

-------------------------------------------------------------------------------
-- 2. DOCUMENTS TABLE
-------------------------------------------------------------------------------

create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null default '',
  file_name text not null,
  storage_path text not null,
  bucket_name text not null default 'Documents'
    check (bucket_name in ('Documents', 'Private-Documents')),
  file_type text,
  is_published boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid references auth.users(id) on delete set null
);

create index if not exists documents_public_order_idx
  on public.documents (is_published, sort_order, created_at desc);

alter table public.documents enable row level security;

-------------------------------------------------------------------------------
-- 3. GALLERY TABLE AND LEGACY DATA MIGRATION
-------------------------------------------------------------------------------

create table if not exists public.gallery_images (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  file_name text not null,
  storage_path text not null unique,
  file_type text,
  is_published boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid references auth.users(id) on delete set null
);

create index if not exists gallery_images_public_order_idx
  on public.gallery_images (is_published, sort_order, created_at desc);

alter table public.gallery_images enable row level security;

-- Move legacy Gallery metadata from public.documents into public.gallery_images.
-- The insert is safe to rerun because storage_path is unique.
-- The DELETE is performed only after the corresponding gallery row exists.
insert into public.gallery_images
  (title, file_name, storage_path, file_type, is_published,
   sort_order, created_at, created_by)
select
  d.title,
  d.file_name,
  d.storage_path,
  d.file_type,
  d.is_published,
  d.sort_order,
  d.created_at,
  d.created_by
from public.documents as d
where d.bucket_name = 'Gallery'
on conflict (storage_path) do nothing;

-- Remove legacy document rows only when a matching gallery row exists.
delete from public.documents as d
where d.bucket_name = 'Gallery'
  and exists (
    select 1
    from public.gallery_images as g
    where g.storage_path = d.storage_path
  );

-------------------------------------------------------------------------------
-- 4. STORAGE BUCKETS
-------------------------------------------------------------------------------

-- Keep the existing Documents and Gallery buckets. Ensure Gallery is public.
insert into storage.buckets (id, name, public, file_size_limit)
values ('Gallery', 'Gallery', true, 52428800)
on conflict (id) do update
set public = true,
    file_size_limit = excluded.file_size_limit;

-- Create Private-Documents only if it does not already exist.
insert into storage.buckets (id, name, public, file_size_limit)
values ('Private-Documents', 'Private-Documents', false, 52428800)
on conflict (id) do nothing;

-------------------------------------------------------------------------------
-- 5. ADMIN_USERS RLS AND GRANTS
-------------------------------------------------------------------------------

alter table public.admin_users enable row level security;

drop policy if exists "ASCA users read own role"
  on public.admin_users;
create policy "ASCA users read own role"
on public.admin_users
for select
to authenticated
using (
  user_id = (select auth.uid())
  or public.asca_is_admin()
);

drop policy if exists "ASCA admins manage roles"
  on public.admin_users;
create policy "ASCA admins manage roles"
on public.admin_users
for all
to authenticated
using (public.asca_is_admin())
with check (public.asca_is_admin());

grant select, insert, update, delete
on public.admin_users
to authenticated;

-------------------------------------------------------------------------------
-- 6. DOCUMENTS RLS AND GRANTS
-------------------------------------------------------------------------------

drop policy if exists "Public read published ASCA documents"
  on public.documents;
create policy "Public read published ASCA documents"
on public.documents
for select
to anon, authenticated
using (
  is_published = true
  and bucket_name = 'Documents'
);

drop policy if exists "ASCA staff read all documents"
  on public.documents;
create policy "ASCA staff read all documents"
on public.documents
for select
to authenticated
using (public.asca_can_manage_documents());

drop policy if exists "ASCA staff insert documents"
  on public.documents;
create policy "ASCA staff insert documents"
on public.documents
for insert
to authenticated
with check (
  public.asca_can_manage_documents()
  and created_by = (select auth.uid())
);

drop policy if exists "ASCA staff update documents"
  on public.documents;
create policy "ASCA staff update documents"
on public.documents
for update
to authenticated
using (public.asca_can_manage_documents())
with check (public.asca_can_manage_documents());

drop policy if exists "ASCA admins delete documents"
  on public.documents;
create policy "ASCA admins delete documents"
on public.documents
for delete
to authenticated
using (public.asca_is_admin());

grant select on public.documents to anon, authenticated;
grant insert, update, delete on public.documents to authenticated;

-------------------------------------------------------------------------------
-- 7. GALLERY_IMAGES RLS AND GRANTS
-------------------------------------------------------------------------------

drop policy if exists "ASCA public read published gallery images"
  on public.gallery_images;
create policy "ASCA public read published gallery images"
on public.gallery_images
for select
to anon, authenticated
using (is_published = true);

drop policy if exists "ASCA staff read all gallery images"
  on public.gallery_images;
create policy "ASCA staff read all gallery images"
on public.gallery_images
for select
to authenticated
using (public.asca_can_manage_documents());

drop policy if exists "ASCA staff insert gallery images"
  on public.gallery_images;
create policy "ASCA staff insert gallery images"
on public.gallery_images
for insert
to authenticated
with check (
  public.asca_can_manage_documents()
  and created_by = (select auth.uid())
);

drop policy if exists "ASCA staff update gallery images"
  on public.gallery_images;
create policy "ASCA staff update gallery images"
on public.gallery_images
for update
to authenticated
using (public.asca_can_manage_documents())
with check (public.asca_can_manage_documents());

drop policy if exists "ASCA admins delete gallery images"
  on public.gallery_images;
create policy "ASCA admins delete gallery images"
on public.gallery_images
for delete
to authenticated
using (public.asca_is_admin());

grant select on public.gallery_images to anon, authenticated;
grant insert, update, delete on public.gallery_images to authenticated;

-------------------------------------------------------------------------------
-- 8. DOCUMENT STORAGE POLICIES
-------------------------------------------------------------------------------

drop policy if exists "ASCA staff upload documents"
  on storage.objects;
create policy "ASCA staff upload documents"
on storage.objects
for insert
to authenticated
with check (
  bucket_id in ('Documents', 'Private-Documents')
  and public.asca_can_manage_documents()
);

drop policy if exists "ASCA staff update documents"
  on storage.objects;
create policy "ASCA staff update documents"
on storage.objects
for update
to authenticated
using (
  bucket_id in ('Documents', 'Private-Documents')
  and public.asca_can_manage_documents()
)
with check (
  bucket_id in ('Documents', 'Private-Documents')
  and public.asca_can_manage_documents()
);

drop policy if exists "ASCA admins delete document files"
  on storage.objects;
create policy "ASCA admins delete document files"
on storage.objects
for delete
to authenticated
using (
  bucket_id in ('Documents', 'Private-Documents')
  and public.asca_is_admin()
);

-- Private-Documents objects are readable only by authenticated ASCA staff.
drop policy if exists "ASCA staff read private documents"
  on storage.objects;
create policy "ASCA staff read private documents"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'Private-Documents'
  and public.asca_can_manage_documents()
);

-------------------------------------------------------------------------------
-- 9. GALLERY STORAGE POLICIES
-------------------------------------------------------------------------------

-- Admins and Editors can upload and replace Gallery objects.
drop policy if exists "ASCA admins upload gallery files"
  on storage.objects;
drop policy if exists "ASCA staff upload gallery files"
  on storage.objects;
create policy "ASCA staff upload gallery files"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'Gallery'
  and public.asca_can_manage_documents()
);

drop policy if exists "ASCA admins update gallery files"
  on storage.objects;
drop policy if exists "ASCA staff update gallery files"
  on storage.objects;
create policy "ASCA staff update gallery files"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'Gallery'
  and public.asca_can_manage_documents()
)
with check (
  bucket_id = 'Gallery'
  and public.asca_can_manage_documents()
);

-- Only Admins can delete Gallery objects.
drop policy if exists "ASCA admins delete gallery files"
  on storage.objects;
drop policy if exists "ASCA staff delete gallery files"
  on storage.objects;
create policy "ASCA admins delete gallery files"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'Gallery'
  and public.asca_is_admin()
);

-------------------------------------------------------------------------------
-- 10. ADMIN-ONLY DASHBOARD ACCESS REMOVAL
-------------------------------------------------------------------------------

create or replace function public.remove_asca_dashboard_access(
  target_user_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  target_role text;
begin
  if not public.asca_is_admin() then
    raise exception 'Only ASCA Admins can remove dashboard access.';
  end if;

  if target_user_id is null then
    raise exception 'A target user ID is required.';
  end if;

  if target_user_id = (select auth.uid()) then
    raise exception 'You cannot remove your own dashboard access.';
  end if;

  lock table public.admin_users in share row exclusive mode;

  -- Recheck after acquiring the lock.
  if not public.asca_is_admin() then
    raise exception 'Only ASCA Admins can remove dashboard access.';
  end if;

  select au.role
  into target_role
  from public.admin_users as au
  where au.user_id = target_user_id;

  if target_role is null then
    raise exception 'The selected dashboard account does not exist.';
  end if;

  if target_role = 'admin'
     and (
       select count(*)
       from public.admin_users as au
       where au.role = 'admin'
     ) <= 1 then
    raise exception 'The last ASCA Admin cannot be removed.';
  end if;

  delete from public.admin_users
  where user_id = target_user_id;
end;
$$;

revoke all
on function public.remove_asca_dashboard_access(uuid)
from public;

grant execute
on function public.remove_asca_dashboard_access(uuid)
to authenticated;

-------------------------------------------------------------------------------
-- 11. FUNCTION EXECUTION PRIVILEGES
-------------------------------------------------------------------------------

-- These functions are used by RLS policies and by the authenticated dashboard.
revoke all on function public.current_asca_role() from public;
revoke all on function public.asca_can_manage_documents() from public;
revoke all on function public.asca_is_admin() from public;

grant execute on function public.current_asca_role() to authenticated;
grant execute on function public.asca_can_manage_documents() to authenticated;
grant execute on function public.asca_is_admin() to authenticated;

commit;

-------------------------------------------------------------------------------
-- 12. FIRST ADMIN SETUP (MANUAL)
-------------------------------------------------------------------------------

-- Create the user first in Supabase Authentication > Users.
-- Then replace the UUID below and run this separately:
--
-- insert into public.admin_users (user_id, role)
-- values ('PASTE_AUTH_USER_UUID_HERE', 'admin')
-- on conflict (user_id) do update
-- set role = excluded.role;

-------------------------------------------------------------------------------
-- 13. VERIFICATION QUERIES
-------------------------------------------------------------------------------

-- Verify buckets:
select id, name, public, file_size_limit
from storage.buckets
where id in ('Documents', 'Private-Documents', 'Gallery')
order by id;

-- Verify ASCA table policies:
select schemaname, tablename, policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public'
  and tablename in ('admin_users', 'documents', 'gallery_images')
order by tablename, policyname;

-- Review ALL Storage policies. Do not skip this review.
-- PostgreSQL permissive policies are combined with OR. Older broad policies
-- may override the restrictions defined above.
select policyname, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
order by policyname;

-- Focused view of Gallery Storage policies:
select schemaname, tablename, policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
  and policyname ilike '%gallery%'
order by policyname;
