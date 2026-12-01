grant update on table public.if26e_admin_profiles to authenticated;

insert into public.if26e_admin_profiles (user_id, display_name, bio)
select
  a.user_id,
  coalesce(
    nullif(btrim(u.raw_user_meta_data ->> 'full_name'), ''),
    nullif(btrim(u.raw_user_meta_data ->> 'name'), ''),
    nullif(split_part(u.email, '@', 1), ''),
    'Pengurus IF26E'
  ),
  coalesce(u.raw_user_meta_data ->> 'bio', '')
from public.if26e_admins as a
join auth.users as u on u.id = a.user_id
on conflict (user_id) do nothing;
