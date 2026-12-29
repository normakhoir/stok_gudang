alter table public.profiles add column if not exists username text;
update public.profiles set username = lower(split_part(email, '@', 1)) where username is null;
alter table public.profiles alter column username set not null;
alter table public.profiles add constraint profiles_username_key unique (username);
alter table public.profiles drop column if exists email;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (auth_id, nama, username, role)
  values (new.id,
          coalesce(nullif(new.raw_user_meta_data->>'nama',''), split_part(new.email,'@',1)),
          lower(coalesce(nullif(new.raw_user_meta_data->>'username',''), split_part(new.email,'@',1))),
          'staf');
  return new;
end $$;