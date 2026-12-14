-- Career Days: jalankan seluruh isi file ini di Supabase > SQL Editor
-- =========================================================

-- 1. TABEL PESERTA
create table if not exists public.attendees (
  id          uuid primary key default gen_random_uuid(),
  created_at  timestamptz not null default now(),
  nama        text not null check (char_length(trim(nama)) between 2 and 120),
  ktm         text check (ktm is null or char_length(ktm) <= 40),
  angkatan    text not null check (angkatan ~ '^20[0-9]{2}/[0-9]{2}$'),
  wa          text not null check (wa ~ '^[0-9+][0-9 +-]{7,18}$'),
  region      text not null check (region in ('Sumatera','Jabodetabek','Jawa Barat','Jawa Tengah','Yogyakarta','Jawa Timur & Bali')),
  jenis       text not null check (jenis in ('Universitas','UIN','Politeknik','Poltekkes','Institut')),
  kampus      text not null check (char_length(trim(kampus)) between 2 and 150),
  jurusan     text not null check (char_length(trim(jurusan)) between 2 and 150),
  ket         text not null check (ket in ('Pemateri Kelas','Pemateri Beasiswa','Instansi Dunia Kerja','Instansi Pendidikan','Instansi Non Pendidikan','Instansi Kesehatan')),
  hadir       boolean not null default false,
  -- Pemateri Kelas / Pemateri Beasiswa wajib mengisi KTM
  constraint ktm_wajib_pemateri check (
    ket not in ('Pemateri Kelas','Pemateri Beasiswa') or char_length(trim(coalesce(ktm,''))) > 0
  )
);
create index if not exists attendees_created_idx on public.attendees (created_at desc);

-- 2. TABEL PENGATURAN (satu baris)
create table if not exists public.settings (
  id     int primary key default 1 check (id = 1),
  school text not null default 'SMAN 1 Kota Gajah',
  tag    text not null default 'Career Days',
  logo   text not null default '' check (char_length(logo) < 400000)
);
insert into public.settings (id) values (1) on conflict (id) do nothing;

-- 3. ROW LEVEL SECURITY
alter table public.attendees enable row level security;
alter table public.settings  enable row level security;

drop policy if exists "alumni boleh mengisi"   on public.attendees;
drop policy if exists "admin lihat peserta"    on public.attendees;
drop policy if exists "admin ubah peserta"     on public.attendees;
drop policy if exists "admin hapus peserta"    on public.attendees;
drop policy if exists "semua baca pengaturan"  on public.settings;
drop policy if exists "admin tambah pengaturan" on public.settings;
drop policy if exists "admin ubah pengaturan"  on public.settings;

-- Siapa pun boleh MENGISI (insert), tetapi tidak boleh membaca data peserta lain
create policy "alumni boleh mengisi" on public.attendees
  for insert to anon, authenticated with check (hadir = false);

-- Hanya admin (login Supabase Auth) yang boleh melihat, mengubah, menghapus
create policy "admin lihat peserta" on public.attendees for select to authenticated using (true);
create policy "admin ubah peserta"  on public.attendees for update to authenticated using (true) with check (true);
create policy "admin hapus peserta" on public.attendees for delete to authenticated using (true);

-- Pengaturan: semua boleh baca (nama sekolah & logo), hanya admin yang boleh ubah
create policy "semua baca pengaturan"   on public.settings for select to anon, authenticated using (true);
create policy "admin tambah pengaturan" on public.settings for insert to authenticated with check (id = 1);
create policy "admin ubah pengaturan"   on public.settings for update to authenticated using (true) with check (id = 1);

-- 4. STATISTIK DASHBOARD (hanya angka, tanpa data pribadi)
create or replace function public.get_stats()
returns jsonb
language sql
stable
security definer
set search_path = public
as $$
  select jsonb_build_object(
    'total', (select count(*) from attendees),
    'hadir', (select count(*) from attendees where hadir),
    'by_ket', coalesce((select jsonb_object_agg(ket, c) from (select ket, count(*) c from attendees group by ket) t), '{}'::jsonb)
  );
$$;
grant execute on function public.get_stats() to anon, authenticated;
