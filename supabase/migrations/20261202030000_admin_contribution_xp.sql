create table if not exists public.if26e_admin_contributions (
  user_id uuid primary key references auth.users (id) on delete cascade,
  task_uploads integer not null default 0 check (task_uploads >= 0),
  announcement_uploads integer not null default 0 check (announcement_uploads >= 0),
  updated_at timestamptz not null default now()
);

alter table public.if26e_admin_contributions enable row level security;

drop policy if exists if26e_admin_contributions_select_own on public.if26e_admin_contributions;
create policy if26e_admin_contributions_select_own
  on public.if26e_admin_contributions
  for select
  to authenticated
  using (
    user_id = (select auth.uid())
    and exists (
      select 1
      from public.if26e_admins
      where user_id = (select auth.uid())
    )
  );

revoke all on public.if26e_admin_contributions from public, anon, authenticated;
grant select on public.if26e_admin_contributions to authenticated;

create or replace function public.record_if26e_admin_contribution()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.uploaded_by is null or not exists (
    select 1
    from public.if26e_admins
    where user_id = new.uploaded_by
  ) then
    return new;
  end if;

  insert into public.if26e_admin_contributions as contribution
    (user_id, task_uploads, announcement_uploads)
  values (
    new.uploaded_by,
    case when tg_table_name = 'if26e_assignments' then 1 else 0 end,
    case when tg_table_name = 'if26e_announcements' then 1 else 0 end
  )
  on conflict (user_id) do update
  set task_uploads = contribution.task_uploads + excluded.task_uploads,
      announcement_uploads = contribution.announcement_uploads + excluded.announcement_uploads,
      updated_at = pg_catalog.now();

  return new;
end;
$$;

revoke all on function public.record_if26e_admin_contribution() from public, anon, authenticated;

drop trigger if exists if26e_assignments_record_contribution on public.if26e_assignments;
create trigger if26e_assignments_record_contribution
  after insert on public.if26e_assignments
  for each row
  execute function public.record_if26e_admin_contribution();

drop trigger if exists if26e_announcements_record_contribution on public.if26e_announcements;
create trigger if26e_announcements_record_contribution
  after insert on public.if26e_announcements
  for each row
  execute function public.record_if26e_admin_contribution();

insert into public.if26e_admin_contributions as contribution
  (user_id, task_uploads, announcement_uploads)
select admins.user_id,
       coalesce(assignments.task_uploads, 0),
       coalesce(announcements.announcement_uploads, 0)
from public.if26e_admins as admins
left join (
  select uploaded_by, count(*)::integer as task_uploads
  from public.if26e_assignments
  where uploaded_by is not null
  group by uploaded_by
) as assignments on assignments.uploaded_by = admins.user_id
left join (
  select uploaded_by, count(*)::integer as announcement_uploads
  from public.if26e_announcements
  where uploaded_by is not null
  group by uploaded_by
) as announcements on announcements.uploaded_by = admins.user_id
on conflict (user_id) do update
set task_uploads = greatest(contribution.task_uploads, excluded.task_uploads),
    announcement_uploads = greatest(contribution.announcement_uploads, excluded.announcement_uploads),
    updated_at = now();
