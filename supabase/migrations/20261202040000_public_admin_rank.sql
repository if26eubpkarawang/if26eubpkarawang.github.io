create or replace function public.get_if26e_public_admin_rank(p_user_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when (coalesce(contributions.task_uploads, 0) + coalesce(contributions.announcement_uploads, 0)) * 10 >= 750 then 'Terpercaya'
    when (coalesce(contributions.task_uploads, 0) + coalesce(contributions.announcement_uploads, 0)) * 10 >= 500 then 'Andalan'
    when (coalesce(contributions.task_uploads, 0) + coalesce(contributions.announcement_uploads, 0)) * 10 >= 300 then 'Penggerak'
    when (coalesce(contributions.task_uploads, 0) + coalesce(contributions.announcement_uploads, 0)) * 10 >= 150 then 'Kontributor'
    when (coalesce(contributions.task_uploads, 0) + coalesce(contributions.announcement_uploads, 0)) * 10 >= 50 then 'Informan'
    else 'Pemula'
  end
  from public.if26e_admins as admins
  left join public.if26e_admin_contributions as contributions
    on contributions.user_id = admins.user_id
  where admins.user_id = p_user_id;
$$;

revoke all on function public.get_if26e_public_admin_rank(uuid) from public, anon, authenticated;
grant execute on function public.get_if26e_public_admin_rank(uuid) to anon, authenticated;
