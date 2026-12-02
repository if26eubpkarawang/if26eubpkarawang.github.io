alter table public.if26e_admin_contributions
  add column if not exists bonus_xp integer not null default 0
  check (bonus_xp >= 0);

create or replace function public.get_if26e_public_admin_rank(p_user_id uuid)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  with contribution_xp as (
    select admins.user_id,
           (coalesce(contributions.task_uploads, 0) +
            coalesce(contributions.announcement_uploads, 0)) * 10 +
             coalesce(contributions.bonus_xp, 0) as total_xp
    from public.if26e_admins as admins
    left join public.if26e_admin_contributions as contributions
      on contributions.user_id = admins.user_id
  )
  select case
    when total_xp >= 750 then 'Terpercaya'
    when total_xp >= 500 then 'Andalan'
    when total_xp >= 300 then 'Penggerak'
    when total_xp >= 150 then 'Kontributor'
    when total_xp >= 50 then 'Informan'
    else 'Pemula'
  end
  from contribution_xp
  where user_id = p_user_id;
$$;

revoke all on function public.get_if26e_public_admin_rank(uuid) from public, anon, authenticated;
grant execute on function public.get_if26e_public_admin_rank(uuid) to anon, authenticated;
