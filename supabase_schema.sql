-- ---------- TABEL ----------
create table public.profiles (
  id        bigint generated always as identity primary key,
  auth_id   uuid not null unique references auth.users(id) on delete cascade,
  nama      text not null,
  email     text not null unique,
  role      text not null default 'staf' check (role in ('admin','staf'))
);

create table public.kategori (
  id    bigint generated always as identity primary key,
  nama  text not null unique
);

create table public.pemasok (
  id       bigint generated always as identity primary key,
  nama     text not null,
  telepon  text not null,
  alamat   text not null
);

create table public.barang (
  id           bigint generated always as identity primary key,
  kode         text not null unique,
  nama         text not null,
  kategori_id  bigint not null references public.kategori(id),
  pemasok_id   bigint not null references public.pemasok(id),
  stok         integer not null default 0 check (stok >= 0),
  satuan       text not null
);

create table public.permintaan (
  id        bigint generated always as identity primary key,
  user_id   bigint not null references public.profiles(id),
  tanggal   timestamptz not null default now(),
  status    text not null default 'diajukan'
            check (status in ('diajukan','disetujui','diterima')),
  catatan   text not null default ''
);

create table public.permintaan_item (
  id             bigint generated always as identity primary key,
  permintaan_id  bigint not null references public.permintaan(id) on delete cascade,
  barang_id      bigint not null references public.barang(id),
  jumlah         integer not null check (jumlah > 0)
);

-- ---------- FUNGSI BANTU ----------
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles
                 where auth_id = auth.uid() and role = 'admin');
$$;

create or replace function public.my_profile_id() returns bigint
language sql stable security definer set search_path = public as $$
  select id from public.profiles where auth_id = auth.uid();
$$;

-- Profil dibuat otomatis saat ada akun baru (selalu role staf).
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (auth_id, nama, email, role)
  values (new.id,
          coalesce(nullif(new.raw_user_meta_data->>'nama',''), split_part(new.email,'@',1)),
          lower(new.email),
          'staf');
  return new;
end $$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- FUNGSI TRANSAKSI (RPC) ----------
-- Membuat permintaan + itemnya sekaligus. p_items: [{"barang_id":1,"jumlah":5}, ...]
create or replace function public.buat_permintaan(p_catatan text, p_items jsonb)
returns bigint
language plpgsql security definer set search_path = public as $$
declare
  v_user bigint := public.my_profile_id();
  v_id   bigint;
begin
  if v_user is null then raise exception 'Belum login'; end if;
  if p_items is null or jsonb_array_length(p_items) = 0 then
    raise exception 'Pilih minimal satu barang';
  end if;
  insert into public.permintaan (user_id, catatan)
  values (v_user, coalesce(trim(p_catatan), '')) returning id into v_id;
  insert into public.permintaan_item (permintaan_id, barang_id, jumlah)
  select v_id, (e->>'barang_id')::bigint, (e->>'jumlah')::int
  from jsonb_array_elements(p_items) e;
  return v_id;
end $$;

-- Memajukan status satu tahap (hanya admin). Saat 'diterima' stok bertambah.
-- Mengembalikan status baru, atau null bila sudah tahap akhir.
create or replace function public.majukan_status(p_id bigint)
returns text
language plpgsql security definer set search_path = public as $$
declare
  v_status text;
  v_baru   text;
begin
  if not public.is_admin() then raise exception 'Hanya Kepala Gudang'; end if;
  select status into v_status from public.permintaan where id = p_id for update;
  if v_status is null then return null; end if;
  v_baru := case v_status when 'diajukan' then 'disetujui'
                          when 'disetujui' then 'diterima' else null end;
  if v_baru is null then return null; end if;
  update public.permintaan set status = v_baru where id = p_id;
  if v_baru = 'diterima' then
    update public.barang b set stok = b.stok + i.jumlah
    from public.permintaan_item i
    where i.permintaan_id = p_id and i.barang_id = b.id;
  end if;
  return v_baru;
end $$;

create or replace function public.ringkasan_admin() returns json
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Hanya Kepala Gudang'; end if;
  return json_build_object(
    'barang',       (select count(*) from public.barang),
    'pemasok',      (select count(*) from public.pemasok),
    'staf',         (select count(*) from public.profiles where role = 'staf'),
    'permintaan',   (select count(*) from public.permintaan),
    'stok_menipis', (select count(*) from public.barang where stok <= 5),
    'diajukan',     (select count(*) from public.permintaan where status = 'diajukan'),
    'disetujui',    (select count(*) from public.permintaan where status = 'disetujui'),
    'diterima',     (select count(*) from public.permintaan where status = 'diterima'));
end $$;

create or replace function public.ringkasan_user() returns json
language sql stable security definer set search_path = public as $$
  select json_build_object(
    'permintaan', count(*),
    'diajukan',   count(*) filter (where status = 'diajukan'),
    'disetujui',  count(*) filter (where status = 'disetujui'),
    'diterima',   count(*) filter (where status = 'diterima'))
  from public.permintaan where user_id = public.my_profile_id();
$$;

revoke execute on all functions in schema public from anon;

-- ---------- KEAMANAN (Row Level Security) ----------
alter table public.profiles        enable row level security;
alter table public.kategori        enable row level security;
alter table public.pemasok         enable row level security;
alter table public.barang          enable row level security;
alter table public.permintaan      enable row level security;
alter table public.permintaan_item enable row level security;

-- Semua pengguna yang login boleh membaca (staf boleh melihat permintaan staf lain).
create policy "baca profiles"        on public.profiles        for select to authenticated using (true);
create policy "baca kategori"        on public.kategori        for select to authenticated using (true);
create policy "baca pemasok"         on public.pemasok         for select to authenticated using (true);
create policy "baca barang"          on public.barang          for select to authenticated using (true);
create policy "baca permintaan"      on public.permintaan      for select to authenticated using (true);
create policy "baca permintaan_item" on public.permintaan_item for select to authenticated using (true);

-- Hanya admin yang boleh mengubah data pemasok dan barang.
create policy "admin tulis pemasok" on public.pemasok for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
create policy "admin tulis barang" on public.barang for all to authenticated
  using (public.is_admin()) with check (public.is_admin());
-- Permintaan dibuat/diubah hanya lewat fungsi buat_permintaan & majukan_status.

-- ---------- DATA AWAL ----------
insert into public.kategori (nama) values
  ('Elektronik'), ('Alat Tulis Kantor'), ('Bahan Baku'),
  ('Perlengkapan Kebersihan'), ('Lainnya');

insert into public.pemasok (nama, telepon, alamat) values
  ('PT Sumber Makmur', '081234567890', 'Jl. Slamet Riyadi No. 10, Surakarta'),
  ('CV Maju Jaya',     '082198765432', 'Jl. Ahmad Yani No. 25, Sukoharjo');

insert into public.barang (kode, nama, kategori_id, pemasok_id, stok, satuan)
select v.kode, v.nama, k.id, p.id, v.stok, v.satuan
from (values
  ('8999999000011','Kertas A4 80gr',          'Alat Tulis Kantor',       'PT Sumber Makmur', 40,'rim'),
  ('8999999000028','Spidol Whiteboard',       'Alat Tulis Kantor',       'PT Sumber Makmur', 24,'pcs'),
  ('8999999000035','Kabel LAN 5m',            'Elektronik',              'CV Maju Jaya',     12,'pcs'),
  ('8999999000042','Cairan Pembersih Lantai', 'Perlengkapan Kebersihan', 'CV Maju Jaya',      8,'botol')
) as v(kode,nama,kat,pem,stok,satuan)
join public.kategori k on k.nama = v.kat
join public.pemasok  p on p.nama = v.pem;