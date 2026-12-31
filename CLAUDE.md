# CLAUDE.md — workflow-kit

Repo ini adalah **kit alur kerja**, bukan proyek aplikasi. Sesi yang bekerja di sini berperan **Arsitek**
(`template/docs/ARSITEK.md`).

- Yang disalin ke proyek ada di `template/` (+ `template-migrasi/` bila `--migrasi`); placeholder `{{NAMA_PROYEK}}`, `{{REPO}}`, `{{PEMILIK}}`, `{{VERSI_KIT}}`,
  `{{TANGGAL}}`, `{{TS}}`, `{{NAMA_DB}}` (nama repo untuk DB QA), `{{BARIS_APP}}` diisi installer.
- Penanda mode di berkas `.md` template — tag `multi-app`, `single-app`, `migrasi`, `tanpa-migrasi`: baris berakhiran `<!-- [tag] -->`,
  YAML `# [tag]`, dan blok/span `<!-- [tag] -->` … `<!-- [/tag] -->`. Installer menghapus yang tidak sesuai mode.
- Setiap perubahan template/skrip: uji `scripts/install.sh` untuk mode satu, multi, dan migrasi, pastikan tidak ada sisa
  penanda/placeholder (`grep -rn "\[multi-app\]\|\[migrasi\]\|{{"`), dan sesuaikan pasangan `.ps1`-nya (`install`, `check-docs`, `new-worktree`, `close-worktree`) secara setara.
- `scripts/usage-report.py` tidak punya pasangan `.ps1` dan tidak disalin ke proyek (transkrip semua proyek ada di satu laptop). Keluarannya hanya angka.
- Skrip `.ps1` hanya berisi karakter ASCII (Windows PowerShell 5.1 membaca skrip tanpa BOM sebagai ANSI).
- Template berisi `AGENTS.md` (aturan semua agen) dan `CLAUDE.md` tipis (`@AGENTS.md`); aturan baru masuk `AGENTS.md`.
- Naikkan `VERSION`, tulis `CHANGELOG.md`, dan beri tag git `v<versi>` (push tag) untuk setiap rilis. Bahasa Indonesia untuk dokumen dan commit.
