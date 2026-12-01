alter table public.if26e_class_members
  add column source_class text;

alter table public.if26e_class_members
  add constraint if26e_class_members_source_class_nonempty
  check (source_class is null or char_length(btrim(source_class)) > 0);
