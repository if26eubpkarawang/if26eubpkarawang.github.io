create or replace function public.if26e_enforce_class_member_capacity()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
declare
  current_count integer;
begin
  if not new.is_active or new.is_cross_out then
    return new;
  end if;

  if tg_op = 'UPDATE' then
    if old.is_active and not old.is_cross_out then
      return new;
    end if;
  end if;

  -- Serialize admissions so concurrent changes cannot exceed the seat limit.
  perform pg_advisory_xact_lock(260126, 40);

  select count(*)
    into current_count
    from public.if26e_class_members
    where is_active and not is_cross_out;

  if current_count >= 40 then
    raise exception 'Class capacity reached (40/40).'
      using errcode = 'P0001',
            constraint = 'if26e_class_members_capacity';
  end if;

  return new;
end;
$$;

drop trigger if exists if26e_class_members_enforce_capacity on public.if26e_class_members;

create trigger if26e_class_members_enforce_capacity
  before insert or update on public.if26e_class_members
  for each row
  execute function public.if26e_enforce_class_member_capacity();
