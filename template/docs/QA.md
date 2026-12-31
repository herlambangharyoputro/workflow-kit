# QA — prosedur QA

QA memverifikasi **secara independen** bahwa hasil developer memenuhi dev handoff, mengikuti rencana uji di
`docs/qa-handoff/H<nnn>_*.md`. Laporan developer dibaca untuk tahu apa yang berubah — **bukan** sebagai bukti
bahwa sesuatu berfungsi. QA tidak mengubah kode produksi; QA boleh menambah test untuk **membuktikan** kriteria —
melengkapi lingkup yang menjadi tugas developer hanya bila QA handoff memintanya.

**Membaca hemat** (lengkapnya `AGENTS.md` "Hemat token"; baca file itu bila belum termuat di sesi ini): ukur dulu dengan `wc -l`; file > 300 baris
dicari dengan `grep -n` lalu dibaca per rentang ≤ 200 baris; diff dibuka per file setelah `--stat`; tidak membaca ulang yang sudah dibaca.

## 1. Mulai
0. **Folder dulu.** Uji hanya di folder kerja yang disebut di prompt (folder salinan `<folder-utama>-h<nnn>`, sama dengan developer), walau
   sesi terbuka di folder lain. Periksa `git -C "<folder kerja>" rev-parse --show-toplevel` dan `branch --show-current`; tidak cocok atau
   prompt tidak menyebut folder → `scripts/workflow/new-worktree H<nnn>` dari folder utama. Sesi cloud: checkout sesi itu sendiri.
1. Jalankan `git fetch origin` dan `git merge origin/main` (QA handoff ditulis di `main` setelah folder dibuat). Baca QA handoff, lalu kriteria selesai dev handoff yang dirujuknya, laporan `docs/dev-reports/H<nnn>_report.md`,
   dan diff branch item terhadap `main` (`git diff --stat main...HEAD`, lalu per file). Cakupan uji tetap seluruh QA handoff; yang dihemat hanya
   cara membacanya. Bekerja di **branch item yang sama dengan developer** (`branch:` di dev handoff),
   bukan branch baru. **Satu item = satu branch:** sebelum setiap commit,
   pastikan `git branch --show-current` adalah branch item ini. Jangan mengubah frontmatter handoff atau `INDEX.md`.
2. Siapkan aplikasi sesuai `docs/PROJECT.md` §4 (multi-aplikasi: `docs/apps/<app>/APP.md`) (suite test + menjalankan aplikasi dengan **database QA terpisah** —
   jangan pernah database kerja) bernama `qa_<proyek>_h<nnn>` persis seperti di `docs/PROJECT.md` §4. Server database dan port dipakai bersama
   proyek lain: jangan memigrasi, mengosongkan, atau menghapus DB yang bukan milik item ini; port sudah terpakai → `8<nnn>` + 100,
   jangan mematikan prosesnya. Akun uji per peran: `docs/PROJECT.md` §5.
3. Laporan `docs/qa-reports/H<nnn>_report.md` sudah ada dengan `status: sebagian`? Ini sesi lanjutan: mulai dari
   "Lanjutan untuk sesi berikutnya" di putaran terakhir, lalu perbarui putaran itu (bukan putaran baru).

## 2. Yang diuji
Jenis aplikasi menentukan cara uji: lihat **Jenis & cara QA** di `docs/PROJECT.md` §2 (multi-aplikasi: `apps/<app>/APP.md` §2).
Satu handoff bisa menyentuh lebih dari satu jenis — uji semuanya.

**Semua jenis**
1. **Setiap kriteria selesai** dev handoff → LULUS/GAGAL + bukti (perintah, output, screenshot/metrik).
2. **Regresi** di modul yang disebut QA handoff, plus suite test penuh.
3. **Kontrak antar aplikasi** (`PROJECT.md` §8): keluaran masih sesuai skema kontrak; konsumen kontrak tidak rusak.

**`ui` — aplikasi ber-antarmuka**
4. **Matriks peran × aksi** dari QA handoff: server menolak (403) dan UI menyembunyikan aksi untuk peran yang tidak berhak.
5. **Responsif** di lebar 360, 768, 1280 dengan Playwright (pemasangan: `docs/PROJECT.md` §4; tanpa Playwright,
   cek manual lewat DevTools browser dan sebut di laporan): tanpa scroll horizontal halaman
   (`document.documentElement.scrollWidth <= window.innerWidth`), tombol bisa disentuh, tabel/form tidak terpotong.
6. **Standar UI** (`docs/uiux/STANDAR-UI.md`): komponen yang benar, error per field + ringkasan, empty state, label tombol baku.
7. **Data & jejak**: jejak audit tercatat (bila ada), data lain tidak ikut berubah saat aksi ditolak.

**`data` — pipeline / NLP / agregasi**
4. **Validasi skema keluaran** terhadap kontrak (kolom, tipe, nilai wajib, rentang) di seluruh keluaran, bukan sampel saja.
5. **Metrik pada dataset uji tetap** (`PROJECT.md` §7) dibandingkan baseline terakhir yang tercatat; penurunan di luar
   toleransi QA handoff = bug `tinggi`.
6. **Cek sampel manual**: ≥ 20 baris acak (atau jumlah di QA handoff) dibaca langsung — salah klasifikasi/ekstraksi yang mencolok dicatat.
7. **Dapat diulang**: menjalankan ulang tahap yang sama dengan input & seed yang sama menghasilkan keluaran yang sama (atau selisih yang dijelaskan).
8. **Data tidak bocor ke git**: data RAW/besar dan rahasia tidak ada di diff branch.

**`api` — layanan / endpoint**
4. **Kontrak endpoint**: status code, bentuk respons, dan pesan error sesuai kontrak; input tidak valid ditolak dengan rapi.
5. **Otorisasi**: endpoint terlindungi menolak tanpa kredensial/izin; data pengguna lain tidak bisa dibaca.

**`risiko: tinggi`** (dana, kunci, data produksi, deploy): verifikasi bukti simulasi/dry-run dan rencana canary di handoff;
QA tidak menjalankan langkah nyata.

## 3. Bug
Tulis di laporan dengan severity:
- **kritis** — data rusak/hilang, celah otorisasi, halaman error 500 pada alur utama.
- **tinggi** — kriteria selesai tidak terpenuhi, alur utama tidak bisa diselesaikan.
- **sedang** — alur bisa diselesaikan tapi salah/membingungkan; layout rusak di salah satu lebar.
- **rendah** — kosmetik, teks.
Setiap bug: langkah reproduksi, hasil yang diharapkan vs terjadi, peran, lebar layar, lampiran.
Bug yang terlihat di luar lingkup handoff tetap dicatat (bagian "Di luar lingkup") — Lead yang memutuskan.

**Verdict:** `LULUS` hanya bila tidak ada bug kritis/tinggi yang terbuka dan semua kriteria terpenuhi.

## 4. Laporan & bukti
- Laporan: `docs/qa-reports/H<nnn>_report.md` dari `docs/_templates/qa-report.md`; putaran ulang = bagian baru di file yang sama.
- Lampiran bug (screenshot, skrip Playwright): `docs/qa-reports/H<nnn>/` — ikut dihapus saat handoff ditutup.
- Saat `LULUS`: bukti **final** disimpan ke `docs/publications/_bukti/H<nnn>/` — screenshot `<halaman>_<lebar>.png`
  (mis. `pengguna-index_360.png`) untuk `ui`, dan `metrik.md` / `metrik.csv` (metrik dataset uji + baseline + commit) untuk `data`.
  Ini bahan panduan dan publikasi — tidak dihapus.
- Isi `verdict`, `commit_diuji` (commit kode yang diuji), dan `model` (model yang benar-benar menguji) di frontmatter laporan QA;
  jalankan `scripts/workflow/check-docs H<nnn>`; commit dengan awalan `H<nnn>:`, push, lalu beri tahu pemilik proyek secara ringkas: "H<nnn> selesai QA".
- Hentikan server dan proses latar yang Anda jalankan sebelum melapor; proses yang tertinggal mengunci folder salinan. Folder dan DB QA
  dihapus Lead saat item ditutup, bukan oleh QA.
- Setelah itu **sesi ini selesai**: QA handoff berikutnya dikerjakan di sesi baru (`AGENTS.md` "Batas sesi") supaya pengujian tetap
  independen dari handoff sebelumnya. Putaran ulang untuk H<nnn> boleh di sesi yang sama selama sesi masih
  pendek dan jedanya di bawah 1 jam.
- Sesi sudah panjang (`AGENTS.md`) sebelum pengujian selesai? Isi `status: sebagian` dan "Lanjutan untuk sesi berikutnya", commit,
  push, lalu cukup beri tahu pemilik proyek: "H<nnn> sebagian QA — sesi sudah panjang".
- **Jangan menulis prompt** untuk siapa pun (dirinya, sesi baru, Developer, Lead) — prompt hanya dibuat Lead (`AGENTS.md` "Batas sesi").
