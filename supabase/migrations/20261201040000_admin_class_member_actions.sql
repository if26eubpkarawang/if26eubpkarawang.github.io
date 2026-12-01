alter table public.if26e_class_members
  add column is_active boolean not null default true;

drop policy if exists if26e_class_members_admin_manage on public.if26e_class_members;
drop policy if exists if26e_class_members_admin_read on public.if26e_class_members;
drop policy if exists if26e_class_members_admin_insert on public.if26e_class_members;
drop policy if exists if26e_class_members_admin_update_status on public.if26e_class_members;
drop policy if exists if26e_class_members_admin_delete_cross_enrolled on public.if26e_class_members;

create policy if26e_class_members_admin_read
  on public.if26e_class_members
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.if26e_admins
      where user_id = auth.uid()
    )
  );

create policy if26e_class_members_admin_insert
  on public.if26e_class_members
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.if26e_admins
      where user_id = auth.uid()
    )
  );

create policy if26e_class_members_admin_update_status
  on public.if26e_class_members
  for update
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

create policy if26e_class_members_admin_delete_cross_enrolled
  on public.if26e_class_members
  for delete
  to authenticated
  using (
    is_cross_enrolled
    and exists (
      select 1
      from public.if26e_admins
      where user_id = auth.uid()
    )
  );

grant update (is_active) on public.if26e_class_members to authenticated;
