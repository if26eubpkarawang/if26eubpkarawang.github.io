create table if not exists public.if26e_class_members (
  id uuid primary key default gen_random_uuid(),
  member_name text not null check (char_length(btrim(member_name)) between 1 and 120),
  created_at timestamptz not null default now()
);

alter table public.if26e_class_members enable row level security;

drop policy if exists if26e_class_members_admin_manage on public.if26e_class_members;
create policy if26e_class_members_admin_manage
  on public.if26e_class_members
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.if26e_admins
      where user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1
      from public.if26e_admins
      where user_id = auth.uid()
    )
  );

revoke all on public.if26e_class_members from public, anon, authenticated;
grant select, insert, delete on public.if26e_class_members to authenticated;
