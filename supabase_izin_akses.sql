grant usage on schema public to anon, authenticated;

grant select on all tables in schema public to authenticated;
grant insert, update, delete on public.pemasok, public.barang, public.kategori to authenticated;

grant execute on all functions in schema public to authenticated;
revoke execute on all functions in schema public from anon;

alter default privileges in schema public grant select on tables to authenticated;
alter default privileges in schema public grant execute on functions to authenticated;