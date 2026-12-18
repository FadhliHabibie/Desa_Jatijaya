-- ============================================================
-- Galeri Desa Jatijaya — jalankan SEKALI di SQL Editor Supabase
-- (Dashboard Supabase > SQL Editor > New query > paste > Run)
--
-- Membuat tabel `galeri` untuk fitur Galeri Desa di website.
-- Foto diunggah panel admin ke bucket storage `foto-berita`
-- yang sudah ada (sama seperti foto berita), jadi tidak perlu
-- bucket baru. Tanpa tabel ini, galeri publik tetap menampilkan
-- foto dari berita terbit; tab Galeri di panel admin baru bisa
-- dipakai setelah SQL ini dijalankan.
-- ============================================================

create table if not exists public.galeri (
  id          uuid primary key default gen_random_uuid(),
  judul       text not null,
  keterangan  text,
  foto_url    text not null,
  tanggal     date,
  status      text not null default 'terbit'
              check (status in ('terbit', 'draft')),
  created_at  timestamptz not null default now()
);

alter table public.galeri enable row level security;

-- Warga (anon) hanya bisa membaca foto yang sudah terbit.
drop policy if exists "galeri publik baca terbit" on public.galeri;
create policy "galeri publik baca terbit"
  on public.galeri
  for select
  to anon, authenticated
  using (status = 'terbit');

-- Admin desa (terdaftar di tabel admin_desa) bisa mengelola semua foto,
-- termasuk draft. Pola ini mengikuti pemeriksaan admin yang sudah
-- dipakai panel admin website (admin_desa.user_id = auth.uid()).
drop policy if exists "galeri admin kelola" on public.galeri;
create policy "galeri admin kelola"
  on public.galeri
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

-- Hak akses API (PostgREST). RLS di atas tetap menjadi pagarnya:
-- anon hanya lolos untuk baris berstatus 'terbit'.
grant select on public.galeri to anon;
grant select, insert, update, delete on public.galeri to authenticated;
