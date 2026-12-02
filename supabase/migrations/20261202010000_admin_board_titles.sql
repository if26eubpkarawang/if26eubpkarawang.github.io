create table if not exists public.if26e_board_settings (
  board_key text primary key check (board_key in ('tasks', 'announcements')),
  title text not null check (char_length(btrim(title)) between 1 and 60)
);

insert into public.if26e_board_settings (board_key, title)
values
  ('tasks', 'TUGAS'),
  ('announcements', 'PENGUMUMAN')
on conflict (board_key) do nothing;

alter table public.if26e_board_settings enable row level security;

drop policy if exists if26e_board_settings_public_read on public.if26e_board_settings;
create policy if26e_board_settings_public_read
  on public.if26e_board_settings
  for select
  to anon, authenticated
  using (true);

drop policy if exists if26e_board_settings_admin_insert on public.if26e_board_settings;
create policy if26e_board_settings_admin_insert
  on public.if26e_board_settings
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.if26e_admins
      where user_id = auth.uid()
    )
  );

drop policy if exists if26e_board_settings_admin_update on public.if26e_board_settings;
create policy if26e_board_settings_admin_update
  on public.if26e_board_settings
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

revoke all on public.if26e_board_settings from public, anon, authenticated;
grant select on public.if26e_board_settings to anon, authenticated;
grant insert, update on public.if26e_board_settings to authenticated;
