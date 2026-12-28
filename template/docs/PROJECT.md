# PROJECT — profil proyek {{NAMA_PROYEK}}

Semua hal **khusus proyek ini** yang dirujuk oleh `LEAD.md`, `DEVELOPER.md`, dan `QA.md`.
<!-- [multi-app] -->
Proyek ini **multi-aplikasi**: file ini memuat yang berlaku untuk seluruh repo dan yang dipakai bersama (`app: shared`);
hal khusus tiap aplikasi ada di `apps/<app>/APP.md`.
<!-- [/multi-app] -->

## 1. Identitas
| | |
|---|---|
| Nama | {{NAMA_PROYEK}} |
| Repo | `{{REPO}}` (branch utama `main`) |
| Pemilik proyek | {{PEMILIK}} |
| Mitra / pengguna | <!-- isi --> |
| Acuan lingkup | <!-- mis. proposal/kontrak di proposal/ --> |
| Bahasa & zona waktu | Dokumen dan commit dalam Bahasa Indonesia; waktu dalam WIB |
<!-- [multi-app] -->

## 1a. Aplikasi
| App | Folder kode | Profil | Status |
|---|---|---|---|
| {{BARIS_APP}} |

**Dipakai bersama (`app: shared`):** <!-- mis. login, database, template UI -->
<!-- [/multi-app] -->

## 2. Stack & konvensi kode
- **Jenis & cara QA:** <!-- ui | data | api; cara uji khusus proyek ini --> (`QA.md` §2) <!-- [single-app] -->
- **Jenis & cara QA:** per aplikasi di `apps/<app>/APP.md` §2 (`QA.md` §2) <!-- [multi-app] -->
- **Pemetaan tingkat model** (rubrik `LEAD.md` §2): tinggi = <!-- mis. Claude Opus --> · menengah = <!-- mis. Claude Sonnet / DeepSeek … -->
  · ringan = <!-- mis. Claude Haiku --> · klien yang dipakai: <!-- Claude Code, opencode, … -->
- <!-- framework, bahasa, template UI -->
- Konvensi kode & aturan domain: <!-- file, mis. SKILL.md -->
- Pemakaian template UI: `uiux/STANDAR-UI.md`.
- Panduan pengguna di aplikasi bersumber dari: <!-- isi, atau "tidak ada" -->

## 3. Lingkungan
| Lingkungan | Keterangan |
|---|---|
| Lokal | <!-- path lengkap folder utama (mis. D:\repo\proyek), OS, DB kerja, DB test --> |
| Demo / staging | <!-- --> |
| Produksi | <!-- --> |

**Label perintah untuk pemilik proyek:** `💻 LOKAL` (laptop) · `🖥️ VPS` / `☁️ SERVER` (sesuaikan) — dipakai di setiap blok perintah.

## 4. Perintah
| Tujuan | Perintah |
|---|---|
| Pasang dependensi | <!-- --> |
| Suite test | <!-- --> |
| Database yang didukung | <!-- perubahan skema wajib lulus di semua yang disebut --> |
| Jalankan aplikasi untuk QA | DB `qa_{{NAMA_DB}}_h<nnn>`, port `8<nnn>` <!-- perintah membuat DB & menjalankan aplikasi, flag data demo --> |
| Hapus DB QA (Lead, saat item ditutup) | <!-- perintah menghapus qa_{{NAMA_DB}}_h<nnn> dan turunannya --> |

**Dilarang:** perintah yang menghapus/mengosongkan database kerja (mis. `migrate:fresh`, `db:wipe`) — selalu pakai DB QA terpisah.

**Nama DB QA:** `qa_{{NAMA_DB}}_h<nnn>`; turunannya berakhiran, mis. `qa_{{NAMA_DB}}_h<nnn>_test` untuk suite test. Nama proyek wajib ada: server
database laptop dipakai bersama proyek lain. DB berawalan lain bukan milik proyek ini — jangan disentuh. **Port** `8<nnn>` juga bisa
dipakai proyek lain: periksa dulu; terpakai → `8<nnn>` + 100 dan sebut di laporan. Jangan mematikan proses yang bukan milik sesi Anda.

**Folder salinan per item:** di laptop setiap item dikerjakan di `../<folder-utama>-h<nnn>` (`scripts/workflow/new-worktree H<nnn>`), dipakai
bersama oleh Dev dan QA item itu, dan dihapus Lead saat item ditutup (`scripts/workflow/close-worktree H<nnn>`). Folder utama tetap di `main`. Berkas yang perlu disalin ke worktree (mis. dependensi terpasang, `.env`): <!-- isi `.worktree-copy` -->.
Jangan symlink folder dependensi ke checkout utama — autoloader/interpreter bisa memuat kode dari branch lain.

## 5. Peran aplikasi & akun uji
Peran: <!-- daftar peran, urutan ini dipakai untuk kolom matriks peran × aksi di QA handoff -->

| Peran | Akun uji |
|---|---|
| | |

## 6. Luaran
- **Software:** <!-- -->
- **Publikasi** (`publications/`): <!-- atau "tidak ada" -->

## 7. Data
| | |
|---|---|
| Data mentah (RAW) | <!-- lokasi di luar git, ukuran, cara mendapatkan; "tidak ada" bila bukan proyek data --> |
| Data antara / matang | <!-- lokasi, format, siapa yang memakai --> |
| Dataset uji tetap | <!-- path (kecil, boleh di git), versi/hash; mengganti dataset uji = decision baru --> |
| Baseline metrik | <!-- publications/_bukti/H<nnn>/metrik.md terakhir yang LULUS --> |

**Dilarang commit:** data RAW, data besar, kredensial. Pastikan `.gitignore` memuatnya sebelum commit pertama.

## 8. Kontrak antar aplikasi
| Kontrak | Produsen | Konsumen | Berkas skema | Test |
|---|---|---|---|---|
| | | | <!-- mis. contracts/… --> | |

Perubahan kontrak dikerjakan dalam **satu** handoff yang menyentuh produsen dan konsumen (`app: [produsen, konsumen]`),
termasuk memperbarui berkas skema dan test konsumennya.
