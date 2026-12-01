alter table public.if26e_class_members
  drop constraint if exists if26e_class_members_member_nim_format;

alter table public.if26e_class_members
  add constraint if26e_class_members_member_nim_format
  check (member_nim is null or member_nim ~ '^[0-9]+$');
