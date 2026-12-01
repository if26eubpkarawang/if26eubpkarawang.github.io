alter table public.if26e_class_members
  add column is_cross_out boolean not null default false;

alter table public.if26e_class_members
  add constraint if26e_class_members_cross_out_requires_regular
  check (not is_cross_enrolled or not is_cross_out);

grant update (is_active, is_cross_out) on public.if26e_class_members to authenticated;
