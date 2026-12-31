# workflow-kit

Alur kerja **Lead → Developer → QA** (+ Arsitek) untuk proyek software yang dikerjakan satu pemilik bersama sesi-sesi
Claude Code, dengan luaran publikasi bila ada. Lahir dan diuji di proyek SIMANTARA (Okt 2026).

## Isi
| Path | Isi |
|---|---|
| `template/` | berkas yang disalin ke root repo proyek: `AGENTS.md` (titik masuk semua agen), `CLAUDE.md` (mengimpor `AGENTS.md`), dan `docs/` |
| `template-migrasi/` | tambahan untuk proyek dengan alur kerja lama: `docs/MIGRASI.md` dan decision `D-H000-02` |
| `scripts/install.sh`, `scripts/install.ps1` | memasang `template/` ke repo proyek tanpa menimpa berkas yang sudah ada |
| `scripts/new-worktree.sh`, `scripts/new-worktree.ps1` | menyiapkan folder salinan (worktree) per item kerja untuk Dev dan QA |
| `scripts/close-worktree.sh`, `scripts/close-worktree.ps1` | menghapus folder salinan dan branch lokal item yang sudah ditutup, dengan pemeriksaan keamanan |
| `scripts/check-docs.sh`, `scripts/check-docs.ps1` | pemeriksaan otomatis (frontmatter, id, status; per item: branch, file milik Lead, laporan & `model`, rahasia/berkas besar di diff) |
| `scripts/usage-report.py` | mengukur pemakaian token sesi Claude Code di laptop per peran (hanya angka); dijalankan dari repo kit, tidak disalin ke proyek |
| `VERSION`, `CHANGELOG.md` | versi kit |

Installer menyalin `check-docs`, `new-worktree`, dan `close-worktree` ke `scripts/workflow/` di proyek, sehingga agen mana pun (lokal/cloud) bisa menjalankannya.

## Konsep singkat
- **Peran** (satu sesi Claude Code per peran): Lead (brainstorming, menulis handoff, review, menutup item), Developer, QA
  (independen dari developer), Arsitek (mengubah alur kerja itu sendiri). Hanya satu sesi Lead pada satu waktu.
- **Dokumen di `docs/`**, satu penulis per file: Lead menulis handoff/finding/decision/INDEX langsung ke `main`;
  Developer & QA hanya menulis kode, test, laporan, dan bukti di **satu branch per item** `h<nnn>-<slug>`.
- **Satu urutan id** `H<nnn>` untuk seluruh repo; dev & QA handoff memakai nomor yang sama.
- **Laporan dev/QA dihapus saat item ditutup** setelah isinya diekstrak; riwayat lengkap tetap ada karena merge commit.
- **Register asumsi** (`docs/requirements/ASUMSI.md`) untuk hal yang belum pasti dari mitra.
- Peta lengkap: `template/docs/README.md`.

## Netral terhadap model
- `AGENTS.md` dibaca klien selain Claude Code (opencode, Codex, Cursor, …); `CLAUDE.md` hanya `@AGENTS.md`.
- Rubrik `LEAD.md` memakai **tingkat** (tinggi/menengah/ringan); pemetaannya ke model nyata ditulis sekali di `PROJECT.md` §2.
- Laporan dev/QA mencatat `model:` yang benar-benar mengerjakan. QA sebaiknya model berbeda dari developer, tetapi itu anjuran:
  tingkat yang sesuai lebih penting, dan pilihan model ada di tangan pemilik proyek (`LEAD.md` §2).
- Kepatuhan tidak bergantung pada model: `scripts/workflow/check-docs` menangkap pelanggaran yang paling sering.
- **Sesi panjang**: Lead, Developer, dan QA wajib memberi tahu pemilik proyek dan serah terima ke sesi baru (`AGENTS.md`).
- **Gerbang risiko** (`LEAD.md` §2a): item yang menyentuh dana nyata, kunci/rahasia, data produksi, atau deploy wajib decision,
  simulasi/dry-run, canary, dan langkah nyata selalu dijalankan pemilik proyek.

## Hemat token
Aturannya ada di `AGENTS.md` ("Batas sesi", "Hemat token") dengan ringkasan di setiap file peran. Pokoknya:
- **Prompt menyuruh membaca `AGENTS.md`.** Klien hanya memuatnya otomatis bila sesi dibuka di folder proyek; dari folder induk
  (mis. `D:\datascience` untuk banyak proyek) aturan itu tidak pernah terbaca.
- **Ukur dulu, baru baca**; file > 300 baris dibaca per rentang, diff per file.
- **Jeda lebih dari 1 jam → sesi baru**, terutama Lead: cache sudah kedaluwarsa. Prompt pembuka Lead sama untuk setiap pergantian (`LEAD.md` §6).

Mengukur hasilnya (Python 3.8+, tanpa paket tambahan, isi percakapan tidak ditampilkan):
```powershell
python scripts\usage-report.py --hari 7
python scripts\usage-report.py --mulai 2027-01-01 --sampai 2027-01-08 --proyek simantara
```
Yang dibandingkan antar periode: `unit/sesi` per peran, `% dingin`, `AGENTS` (sesi yang memuat aturan), dan `besar`.

**Pengaturan klien** (sekali per laptop, `~/.claude/settings.json`): skill dan konektor yang tidak dipakai ikut terkirim di setiap sesi.
Matikan dengan `"skillOverrides": {"anthropic-skills:<nama>": "off"}` dan `"deniedMcpServers": [{"serverName": "claude.ai <Nama>"}]`
(teruji di Claude Code 2.1.358; berlaku untuk sesi baru).

**Kerja paralel antar proyek** tidak menambah token, hanya menghabiskan limit lebih cepat. Yang mahal adalah sesi yang ditinggal > 1 jam lalu
dilanjutkan; kerjakan beberapa proyek sebanyak yang sempat ditanggapi, dan buka sesi baru untuk yang sudah lama menunggu.

## Panduan Pengembang (`docs/tutorial/`)
Bahan untuk **orang** yang meneruskan aplikasi: cara memasang alat, alur, peran, contoh satu item, prompt siap salin, hemat token, dan masalah umum.
Agen tidak perlu membacanya. Ditulis dalam Markdown supaya terbaca di GitHub walau aplikasinya belum bisa dijalankan.
- `README.md` dan bab bernomor `01-…` dst.: sama di semua proyek, ditimpa saat upgrade. Koreksi dibuat di kit, bukan di proyek.
- `proyek.md`: khusus proyek, diisi Lead, tidak ditimpa.

**Menampilkannya di aplikasi** (opsional, dikerjakan sebagai item biasa di proyek itu). Yang berlaku untuk semua proyek:
1. Halaman membaca berkas `docs/tutorial/*.md` langsung. Isinya tidak disalin ke view atau config, supaya upgrade kit cukup menimpa berkas.
2. Urutan menu: `README.md`, bab menurut nama berkas, lalu `proyek.md`. Judul diambil dari baris `# …` pertama. Bab yang diminta dicocokkan dengan
   daftar berkas yang ada, tidak dirangkai langsung dari URL menjadi path.
3. Tautan antar bab (`01-….md`, `proyek.md`, `README.md`) diubah menjadi alamat halaman. Tabel, daftar centang, kutipan, dan blok kode harus tampil;
   setiap blok kode diberi tombol **Salin**. Komentar HTML tidak ditampilkan.
4. Menu "Panduan Pengembang" hanya untuk admin dan **mati secara bawaan** lewat env. Saat mati, alamatnya menjawab 404.
5. Tampilan memakai komponen template UI proyek (`docs/uiux/STANDAR-UI.md`), terpisah dari panduan pengguna aplikasi.
6. Pastikan `docs/tutorial/` ikut ter-deploy ke server yang menyalakannya, dan tidak ikut di paket untuk pihak yang tidak membutuhkannya.

## Jenis aplikasi
Cara QA dan Definition of Done mengikuti jenis aplikasi yang dicatat di `PROJECT.md` §2 / `APP.md` §2:
`ui` (matriks peran, responsif 360/768/1280, standar UI), `data` (validasi skema keluaran, metrik dataset uji vs baseline,
sampel manual, dapat diulang, data RAW tidak di-commit), `api` (kontrak endpoint, otorisasi). Kontrak antar aplikasi
(`PROJECT.md` §8) diuji di semua jenis.

## Mode
| Mode | Kapan | Bedanya |
|---|---|---|
| Satu aplikasi | satu repo = satu aplikasi | `docs/PROJECT.md` saja |
| Multi-aplikasi | satu repo berisi beberapa aplikasi yang berbagi login/database/template UI | + `docs/apps/<app>/APP.md` per aplikasi, field `app:` (`<app>`, daftar, atau `shared`), kolom App di INDEX & ASUMSI, tag aplikasi di nama file handoff |

Tetap satu alur kerja, satu urutan id, dan satu INDEX untuk semua aplikasi. Aplikasi yang menyusul (mis. tahun berikutnya)
ditambahkan dengan menjalankan ulang installer dengan `--apps`/`-Apps` berisi daftar lengkap; berkas yang sudah ada dilewati.

## Memasang ke proyek
Windows (PowerShell), dari folder kit:
```powershell
.\scripts\install.ps1 -Target D:\repo\proyek -Nama "Nama Proyek" -Repo owner/repo -Pemilik "Nama"
```
Multi-aplikasi:
```powershell
.\scripts\install.ps1 -Target D:\repo\proyek -Nama "Nama Proyek" -Repo owner/repo -Pemilik "Nama" -Apps produksi
```
Bash (Linux/macOS/Git Bash):
```bash
scripts/install.sh /path/repo --nama "Nama Proyek" --repo owner/repo --pemilik "Nama" [--apps produksi,gis]
```
Lalu di repo proyek: isi `docs/PROJECT.md` (dan `docs/apps/*/APP.md`), isi `.worktree-copy`, commit ke `main`.
Proyek yang sudah punya `docs/` dengan isi lain: installer hanya menambah berkas yang belum ada dan melaporkan yang dilewati —
sesi Arsitek di proyek itu yang menyelaraskan sisanya.

## Memigrasikan proyek dengan alur kerja lama
Installer **menolak** memasang kit bila `docs/` sudah berisi alur kerja lain (`docs/handoff/` atau `docs/**/INDEX.md`), supaya
tidak ada dua sistem aktif. Caranya:
1. Selesaikan dan commit pekerjaan alur lama yang sedang berjalan; tutup sesi Lead lama.
2. Pindahkan alur lama dengan `git mv` (riwayat ikut pindah), lalu commit:
   ```powershell
   git mv docs docs-old
   git mv PLAN_master.md docs-old/v1/PLAN_master.md   # berkas v1 di root, satu per satu (installer menampilkan daftarnya)
   git commit -m "H000: pindahkan alur kerja lama ke docs-old"
   ```
3. Pasang dengan `-Migrasi` / `--migrasi` (plus `-Apps` bila multi-aplikasi). Ditambahkan `docs/MIGRASI.md`, decision `D-H000-02`,
   baris migrasi di INDEX, field `legacy_id` di template, dan peringatan di `CLAUDE.md` agar sesi lain tidak mengikuti `docs-old/`.
4. Commit, lalu beri tahu sesi Lead: *"Kamu Lead. Jalankan docs/MIGRASI.md."* Lead menulis ulang hanya yang masih hidup (item aktif,
   finding & asumsi terbuka, decision berlaku), mencatat sisanya di tabel Peta, lalu menghapus `docs-old/` saat checklist selesai.

Id baru melanjutkan dari nomor main lama tertinggi; id lama dicatat di `legacy_id` sehingga commit dan komentar kode lama tetap bisa ditelusuri.

## Satu item = satu folder salinan
Di laptop setiap item dikerjakan di foldernya sendiri; Dev, QA, dan semua putaran item itu memakai folder yang sama. Folder utama tetap
di `main` untuk Lead. Dari folder utama proyek:
```powershell
.\scripts\workflow\new-worktree.ps1 H027
```
Membuat `..\<folder-utama>-h027` di branch dari frontmatter `branch:` dev handoff H027 (dari `origin` bila sudah ada, atau baru dari
`origin/main`), lalu menyalin berkas di `.worktree-copy` (mis. `vendor`, `.env`). Path lengkap yang
ditampilkan ditulis Lead di prompt, sehingga prompt benar walau ditempel di sesi yang terbuka di folder lain. Setelah item ditutup:
```powershell
.\scripts\workflow\close-worktree.ps1 H027 -Cek   # periksa saja
.\scripts\workflow\close-worktree.ps1 H027
```
Skrip menolak bila handoff belum `closed`, commit belum ada di `main`, ada perubahan yang belum di-commit, ada data ter-ignore yang hanya
ada di folder itu, atau folder sedang dipakai. `check-docs` memperingatkan folder item `closed` yang masih tertinggal.

**DB QA** bernama `qa_<proyek>_h<nnn>`: server database laptop dipakai bersama proyek lain, jadi `qa_h<nnn>` saja akan bentrok.

## Repo yang strukturnya sudah seperti kit
Repo yang `docs/`-nya sudah berisi `INDEX.md` dan `dev-handoff/` (mis. SIMANTARA, asal kit) tetapi tidak dipasang lewat installer:
pakai `-Adopsi` / `--adopsi` (working tree bersih). Hasilnya sama dengan upgrade; berkas generik yang memuat catatan khas proyek
(mis. tabel path lama di `README.md`) perlu dipindah ke `PROJECT.md` atau decision adopsi — periksa baris yang hilang di `git diff`.

## Memperbarui proyek ke versi kit baru
Dengan working tree bersih:
```powershell
.\scripts\install.ps1 -Target D:\repo\proyek -Nama "Nama Proyek" -Repo owner/repo -Pemilik "Nama" -Upgrade
```
Hanya berkas generik kit yang ditimpa (`AGENTS.md`, `CLAUDE.md`, file peran, `docs/_templates/`, `docs/tutorial/` kecuali `proyek.md`, `scripts/workflow/`); berkas
milik proyek (INDEX, PROJECT, APP, `tutorial/proyek.md`, ASUMSI, handoff, finding, decision) tidak disentuh; mode multi-aplikasi dan migrasi yang masih
berjalan dikenali otomatis; decision `D-H000-<nn>` upgrade dibuat. Tinjau `git diff`, lengkapi `PROJECT.md` bila CHANGELOG meminta
bagian baru, lalu commit. Pelajaran dari proyek yang berlaku umum dibawa balik ke kit oleh sesi Arsitek.

## Status pengujian
- `usage-report.py`: diuji di Windows (Python 3.11, 7 hari transkrip nyata, filter proyek, periode kosong). Belum diuji di Linux/macOS.
- `check-docs.sh`: diuji (data nyata SIMANTARA + kasus pelanggaran: status/nama file, branch, file milik Lead, rahasia, berkas besar,
  token, laporan & `model`, pemeriksaan ref oleh Lead). `check-docs.ps1`: **belum diuji** di Windows.
- `install.sh --upgrade`: diuji (0.3.0 → 0.4.0, mode multi & migrasi aktif, tree kotor ditolak). `install.ps1 -Upgrade`: **belum diuji**.
- `new-worktree` dan `close-worktree` (`.sh` di Git Bash dan `.ps1` di Windows PowerShell 5.1): diuji di 0.6.0 — folder sudah ada, dijalankan
  dari worktree lain, commit lokal belum di-push, item belum closed/belum di-merge, berkas belum di-commit, data ter-ignore, folder
  terkunci, junction di `vendor`, dan sisa folder tak terdaftar. Belum diuji di Linux/macOS.
- `install.sh`: diuji untuk mode satu/multi aplikasi, migrasi, deteksi alur lama, pemasangan ulang, dan template ber-CRLF.
- `install.ps1`: diuji di Windows PowerShell 5.1 — deteksi alur kerja lama (GAGAL + saran `git mv`) dan mode multi + migrasi
  (indoskillmap, 30 Okt 2026: 33 berkas, tanpa sisa penanda). Mode satu aplikasi di Windows belum diuji ulang sejak perbaikan CRLF 0.2.0.
- Skrip `.ps1` sengaja hanya berisi karakter ASCII (PowerShell 5.1 membaca skrip tanpa BOM sebagai ANSI).
