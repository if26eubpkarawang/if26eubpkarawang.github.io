alter table public.if26e_class_members
  add column member_nim text;

alter table public.if26e_class_members
  add constraint if26e_class_members_member_nim_format
  check (member_nim is null or member_nim ~ '^[0-9]{14}$');

create unique index if not exists if26e_class_members_member_nim_key
  on public.if26e_class_members (member_nim)
  where member_nim is not null;
