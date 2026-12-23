-- ============================================================
-- UMKM Desa Jatijaya — jalankan SEKALI di SQL Editor Supabase
-- (Dashboard Supabase > SQL Editor > New query > paste > Run)
--
-- Membuat tabel `umkm` untuk daftar UMKM di Potensi Desa.
-- Foto diunggah panel admin ke bucket storage `foto-berita`
-- yang sudah ada. Tanpa tabel ini, Potensi Desa tetap
-- menampilkan kartu contoh; tab UMKM di panel admin baru
-- bisa dipakai setelah SQL ini dijalankan.
-- ============================================================

create table if not exists public.umkm (
  id          uuid primary key default gen_random_uuid(),
  nama        text not null,
  kategori    text,
  deskripsi   text,
  pemilik     text,
  lokasi      text,
  whatsapp    text,
  foto_url    text,
  status      text not null default 'terbit'
              check (status in ('terbit', 'draft')),
  created_at  timestamptz not null default now()
);

alter table public.umkm enable row level security;

-- Warga (anon) hanya bisa membaca UMKM yang sudah terbit.
drop policy if exists "umkm publik baca terbit" on public.umkm;
create policy "umkm publik baca terbit"
  on public.umkm
  for select
  to anon, authenticated
  using (status = 'terbit');

-- Admin desa (terdaftar di tabel admin_desa) bisa mengelola semua UMKM,
-- termasuk draft.
drop policy if exists "umkm admin kelola" on public.umkm;
create policy "umkm admin kelola"
  on public.umkm
  for all
  to authenticated
  using (
    exists (
      select 1 from public.admin_desa
      where admin_desa.user_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.admin_desa
      where admin_desa.user_id = auth.uid()
    )
  );

grant select on public.umkm to anon;
grant select, insert, update, delete on public.umkm to authenticated;
