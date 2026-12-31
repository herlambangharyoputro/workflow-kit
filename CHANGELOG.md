# Changelog

## [0.8.1] — 2026-12-31
### Diubah
- **Lead menyebut nomor sesinya** di jawaban pertama ("Saya Lead #<n> <nama proyek>") dan menamai sesinya bila klien mendukung (`LEAD.md` §1, prompt
  pembuka di §6, `docs/tutorial/` bab 1 dan 5). Prompt pembuka tetap tanpa nomor.
### Pelajaran
- Sejak 0.7.0 prompt pembuka tidak memuat nomor, sehingga di daftar percakapan semua sesi Lead terlihat sama.

## [0.8.0] — 2026-12-31
### Ditambahkan
- **`docs/tutorial/` (Panduan Pengembang)** untuk orang yang meneruskan aplikasi: tujuh bab umum dan `proyek.md` yang diisi Lead per proyek.
- README kit: aturan menampilkan panduan itu di dalam aplikasi (khusus admin, mati secara bawaan, isi dibaca langsung dari berkas).
### Diubah
- Installer `--upgrade`: bab umum `docs/tutorial/` ditimpa, `docs/tutorial/proyek.md` tidak.
- `check-docs`: `docs/tutorial/` termasuk berkas yang tidak boleh diubah di branch item. Halaman aplikasinya tetap dikerjakan Developer.
### Upgrade
- Lead mengisi `docs/tutorial/proyek.md` (alamat, cara menjalankan, aturan khusus, kontak; tanpa rahasia), lalu menghapus baris "Belum diisi".

## [0.7.0] — 2026-12-31
### Ditambahkan
- **`scripts/usage-report.py`** (di repo kit, tidak disalin ke proyek): pemakaian token per peran dari transkrip Claude Code — unit per sesi,
  konteks awal/maksimum, giliran dengan cache kedaluwarsa, dan berapa sesi yang memuat aturan `AGENTS.md`. Hanya angka.
- Ringkasan **Membaca hemat** di `DEVELOPER.md` dan `QA.md`, dan langkah 0 di `LEAD.md` §1, supaya aturannya sampai walau `AGENTS.md` tidak termuat.
- README kit: bagian "Hemat token", termasuk mematikan skill/konektor yang tidak dipakai dan catatan kerja paralel.
### Diubah
- **Prompt Dev, QA, dan pembuka Lead menyuruh membaca `AGENTS.md`** dengan path lengkap (`LEAD.md` §6).
- **Aturan membaca kini terukur** (`AGENTS.md` "Hemat token"): `wc -l` dulu; > 300 baris → `grep -n` lalu rentang ≤ 200 baris; diff per file
  tanpa `docs/` dan berkas lock. Membatasi cara membaca, bukan cakupan pemeriksaan.
- **Batas sesi memakai jeda:** lebih dari 1 jam → sesi baru, untuk semua peran. Batas Lead ±2–3 handoff tetap berlaku.
- **Serah terima sesi Lead ditulis setiap kali memberi prompt Dev/QA**, bukan hanya di akhir sesi. Prompt pembuka Lead kini sama untuk setiap
  pergantian (nomor dibaca dari `INDEX.md`), memuat path folder utama dan baris Pemicu.
- Dev handoff: file > 300 baris di "Wajib baca" disertai fungsi, §, atau rentang baris.
### Upgrade
- Tidak ada perubahan `PROJECT.md`, asal §3 sudah memuat path lengkap folder utama (sejak 0.6.0).
- Lead yang sedang berjalan membaca ulang `LEAD.md` §6 sebelum memberi prompt berikutnya. Prompt yang sudah diberikan tetap berlaku.
### Pelajaran
- Tujuh hari sampai 2026-12-31, satu laptop: semua sesi dibuka dari folder induk `D:\datascience`, sehingga 59 dari 95 sesi proyek kit tidak
  pernah memuat "Hemat token" yang ada sejak 0.5.0. Aturan yang tidak sampai ke agen sama dengan tidak ada.
- ±34% biaya berasal dari isi file dan diff yang dibaca lalu terbawa; satu sesi Developer memuat ±335 ribu token dalam 4 menit pertama.
- Lead memakai ±40% biaya; ±10% biaya total habis untuk menulis ulang konteks setelah jeda > 1 jam, sebagian besar di sesi Lead.
- Memadatkan konteks lebih awal (150–250 ribu token) pada simulasi data yang sama justru lebih mahal, jadi tidak dianjurkan.

## [0.6.0] — 2026-12-29
### Ditambahkan
- **`scripts/workflow/close-worktree`** (bash + PowerShell): menghapus folder salinan dan branch lokal satu item. Menolak bila handoff belum
  `closed` di `main`, commit belum di-merge, ada perubahan yang belum di-commit, ada data ter-ignore ≥ 1 MB yang hanya ada di folder itu,
  atau folder sedang dipakai (diuji sebelum menghapus, jadi tidak ada penghapusan setengah jalan). Junction/symlink dilepas dulu.
- `LEAD.md` §5: langkah wajib **Bersihkan** (folder, branch lokal, DB QA) saat menutup item.
- `check-docs`: peringatan untuk folder item `closed` yang tertinggal, nama DB QA tanpa nama proyek, dan item yang dikerjakan di folder utama.
- Field `folder:` di template dev dan QA handoff; baris "Hapus DB QA" di `PROJECT.md` §4.
### Diubah
- **Satu item = satu folder salinan** `../<folder-utama>-h<nnn>` di laptop (sebelumnya hanya untuk sesi paralel), dipakai Dev, QA, dan semua
  putaran. Folder utama tetap di `main`. Sesi cloud memakai checkout-nya sendiri.
- **Prompt wajib memuat path lengkap folder kerja**, juga di path file yang dibaca, sehingga benar walau ditempel di sesi yang terbuka di
  folder lain (`LEAD.md` §6). Lead menyiapkan foldernya sebelum memberi prompt. Urutan baru: merge `origin/main` dulu, baru baca handoff,
  karena QA handoff ditulis di `main` setelah folder dibuat.
- **Nama DB QA** menjadi `qa_<proyek>_h<nnn>` (turunan: `…_test`); port terpakai → +100. DB, port, dan proses proyek lain tidak disentuh.
- Developer/QA menghentikan server yang mereka jalankan sebelum melapor.
### Diperbaiki
- `new-worktree`: branch lokal dengan commit yang belum di-push tidak lagi ditimpa (`worktree add -B`); nama folder benar walau dijalankan
  dari worktree lain; folder yang sudah ada cukup ditampilkan, bukan galat; handoff dicari juga di `main`/`origin/main`.
- `LEAD.md` dan `PROJECT.md` menyebut `scripts/new-worktree`; di proyek letaknya `scripts/workflow/new-worktree`.
- `install.sh` di Git Bash menulis jam UTC berlabel WIB (`TZ=Asia/Jakarta` tidak dikenal di sana); kini `TZ=WIB-7`.
### Upgrade
- `PROJECT.md` tidak ditimpa installer. Lead mengubah §4: nama DB QA menjadi `qa_<proyek>_h<nnn>`, menambah baris "Hapus DB QA", dan mengganti
  paragraf "Sesi paralel"; §3: path lengkap folder utama. Proyek yang DB QA-nya berkas (SQLite) boleh tetap memakai nama berkas lama.
- Item yang sedang berjalan boleh tetap memakai nama DB lama sampai ditutup. Folder lama yang tertinggal: jalankan `check-docs`, lalu
  `close-worktree H<nnn>` satu per satu.
### Pelajaran
- petaprestasi H005: Lead menulis "buka folder …-h005" di luar prompt, tetapi promptnya sendiri tidak menyebut folder itu.
- arion_digital dan found-lagi-aja sama-sama memakai `qa_h<nnn>` di satu server MySQL; petaprestasi dan SeftinKitchen sudah menambal sendiri.
- Per 2026-12-29, sedikitnya 5 dari 14 folder item di laptop tertinggal setelah item ditutup: perintah hapus hanya tampil saat folder dibuat.

## [0.5.5] — 2026-12-24
### Diubah
- **Model QA: anjuran, bukan larangan** (`LEAD.md` §2, `_templates/qa-handoff.md`, README kit). Tingkat yang sesuai rubrik lebih
  penting daripada model yang berbeda: QA biasa sebaiknya beda model (model sama boleh); QA bertingkat tinggi wajib tingkat tinggi,
  beda model hanya bila ada yang setingkat. QA selalu di sesi baru; beda effort saja tidak dihitung sebagai beda model.
- **Pilihan model dan effort ada di tangan pemilik proyek** (`AGENTS.md` "Batas sesi"): tingkat/model dari Lead adalah rekomendasi;
  agen boleh mengingatkan risikonya sekali, lalu mengikuti.
### Upgrade
- Tidak ada bagian baru di `PROJECT.md`; cukup `--upgrade` / `-Upgrade`.
### Pelajaran
- Pemilik proyek melaporkan sesi Lead melarang QA memakai model yang sama dengan developer, padahal kit hanya menulis "sebaiknya".
  Aturan itu juga bisa bertabrakan dengan rubrik: bila tingkat tinggi hanya dipetakan ke satu model, "harus beda model" menurunkan
  tingkat QA justru di item paling berisiko.

## [0.5.4] — 2026-12-15
### Diperbaiki
- `new-worktree.ps1`: robocopy menyalin junction/symlink sebagai tautan (`/SJ /SL`) dan mencoba ulang sekali (`/R:1 /W:1`).
  Tanpa `/SJ`, robocopy mengikuti junction (mis. composer path-repo) dan bisa menyalin berulang tanpa akhir bila target memuat
  symlink balik; bawaan robocopy juga mencoba ulang hingga sejuta kali. `new-worktree.sh` (`cp -a`) sudah mempertahankan symlink.
### Pelajaran
- Ditemukan di petaprestasi H004 (perbaikan lokal `0a0fe73`); upgrade 0.5.3 akan menimpanya kembali, jadi dibawa ke kit.

## [0.5.3] — 2026-12-15
### Diubah
- **Baris "Baca" bersyarat di prompt Developer/QA** (`LEAD.md` §6, `AGENTS.md` "Batas sesi"): "Bila belum dibaca di sesi ini: baca
  docs/<PERAN>.md, lalu <handoff>". Agen menilai sendiri: sesi baru membaca, putaran perbaikan di sesi yang sama tidak membaca ulang.
  Prompt tetap satu teks yang ditempel apa adanya di sesi lama maupun baru.
- **Nomor sesi Lead** (`LEAD.md` §1, §6; `AGENTS.md` "Sesi panjang"; `INDEX.md`): judul serah terima
  `## Serah terima sesi Lead (Lead #<n> → Lead #<n+1>)` ditimpa setiap pergantian sesi; sesi baru membaca nomornya dari judul itu.
  Judul tanpa nomor = Lead #1 (proyek yang sudah menomori sesi Lead melanjutkan nomornya). Format prompt pembuka sesi Lead baru
  ditambahkan di `LEAD.md` §6.
### Upgrade
- `INDEX.md` milik proyek tidak ditimpa installer; judul bernomor ditulis Lead pada serah terima berikutnya.
### Pelajaran
- Prompt putaran ke-2 dst. selalu memuat "Baca docs/DEVELOPER.md" padahal biasanya ditempel di sesi Developer yang sama; baris itu
  tetap perlu untuk sesi baru ("sebagian dev", sesi panjang, ganti model), jadi dibuat bersyarat, bukan dihapus.
- Solbot menomori sesi Lead (berguna untuk merujuk keputusan), tetapi ringkasan tiap sesi ditumpuk di satu baris status hingga
  mencakup belasan sesi dan dibaca ulang setiap sesi. Di kit, nomor hanya ada di judul yang ditimpa; riwayatnya di `git log`.

## [0.5.2] — 2026-11-20
### Diubah
- **Hanya Lead yang menulis prompt** (`AGENTS.md` "Batas sesi", `LEAD.md` §6). Developer dan QA tidak menulis prompt untuk
  siapa pun (dirinya, sesi baru, peran lain, Lead); keluaran mereka = laporan + satu baris pemicu ke pemilik proyek.
- Serah terima sesi panjang Developer/QA (`AGENTS.md`, `DEVELOPER.md` §4, `QA.md` §4): tanpa prompt pembuka — cukup
  "H<nnn> sebagian dev/QA — sesi sudah panjang". Pemilik proyek menempel ulang prompt Lead untuk H<nnn> di sesi baru;
  `DEVELOPER.md` §1.4 / `QA.md` §1.3: laporan `status: sebagian` → lanjutkan dari "Lanjutan untuk sesi berikutnya".
- Pemicu Lead baru (`LEAD.md` §1): "H<nnn> sebagian dev/QA" dan "H<nnn> terhenti dev" (`status: terhenti-butuh-keputusan`).
- Template laporan QA: field `status: selesai | sebagian` dan bagian "Lanjutan untuk sesi berikutnya".
### Diperbaiki
- `QA.md`: kalimat sesi panjang yang terselip di paragraf `risiko: tinggi` (§2) dipindah ke §4.
### Pelajaran
- Kit 0.4.0–0.5.1 sendiri menyuruh Developer/QA memberi "prompt pembuka sesi baru"; di beberapa proyek sesi Developer/QA lalu
  menulis prompt untuk dirinya, sesi lain, bahkan untuk Lead. Prompt Lead sudah berupa penunjuk file, jadi bisa ditempel ulang.

## [0.5.1] — 2026-11-12
### Diperbaiki
- `install.ps1` `-Upgrade`/`-Adopsi`: nomor decision dihitung dari `Measure-Object` (bertipe double) sehingga format `{0:D2}`
  gagal di Windows PowerShell 5.1 pada langkah terakhir (decision tidak dibuat). Kini dikonversi ke `[int]` dulu.
  Ditemukan saat adopsi SIMANTARA.

## [0.5.0] — 2026-11-12
### Ditambahkan
- **Batas sesi** (`AGENTS.md`): Developer dan QA **satu handoff = satu sesi** (putaran perbaikan handoff yang sama boleh lanjut);
  Lead beberapa handoff per sesi, sesi baru setelah ±2–3 handoff ditutup; model & effort dipilih sebelum pesan pertama dan tidak
  diganti di tengah sesi (cache konteks hilang); prompt Lead ditempel apa adanya.
- **Hemat token** (`AGENTS.md`): baca per bagian, test ringkas (yang gagal saja), diff mulai `--stat`, log/data tidak ditampilkan
  utuh, screenshot tidak dibuka ulang; pemilik proyek cukup meneruskan pemicu "H<nnn> selesai dev/QA" ke Lead.
- **`docs/INDEX-arsip.md`**: tabel Selesai di INDEX hanya 10 baris terakhir; baris lama, finding `resolved`, decision `superseded`
  dipindah ke arsip (tidak wajib dibaca). `check-docs` memberi peringatan bila `INDEX.md` > 12000 byte.
### Diubah
- Review Lead bertahap: `git diff --stat` dulu, diff penuh hanya untuk file berisiko (`LEAD.md` §3).
- Serah terima Lead ≤ 10 baris, "Lanjutan untuk sesi berikutnya" ≤ 8 baris; prompt pembuka hanya penunjuk file.
- `DEVELOPER.md` §4 dan `QA.md` §4: sesi berhenti setelah melapor; template prompt §6 diberi "Sesi ini hanya untuk H<nnn>".
### Pelajaran
- Pola satu sesi Developer/QA untuk 5 handoff berturut-turut dengan ganti model di tengah sesi: konteks handoff lama terkirim ulang
  di setiap giliran dan cache hilang tiap ganti model — jauh lebih mahal daripada ±1,5 rb token membaca ulang file peran di sesi baru,
  dan QA kehilangan independensi.

## [0.4.2] — 2026-11-05
### Diperbaiki
- `docs/README.md` template tidak lagi menulis "adopsi: D-H000-01" (salah untuk repo `--adopsi`, mis. SIMANTARA = D-H000-04).
### Ditambahkan
- Tag git `v0.1.0`…`v0.4.2` untuk setiap rilis; rilis berikutnya selalu diberi tag.

## [0.4.1] — 2026-11-05
### Ditambahkan
- **`--adopsi` / `-Adopsi`**: untuk repo yang struktur `docs/`-nya sudah seperti kit tetapi tidak dipasang lewat installer
  (SIMANTARA, asal kit). Berkas generik ditimpa seperti `--upgrade`; decision adopsi memakai nomor `D-H000` berikutnya.
### Diubah
- Deteksi "kit sudah terpasang" kini mengenali `D-H000-*_adopsi-workflow-kit_*` (tidak harus `D-H000-01`).

## [0.4.0] — 2026-11-05
### Ditambahkan
- **`AGENTS.md`** sebagai titik masuk semua agen (DeepSeek & klien lain); `CLAUDE.md` kini hanya `@AGENTS.md`.
- **Sesi panjang wajib serah terima** (Lead, Developer, QA): tanda-tanda, cara serah terima di titik aman, prompt pembuka sesi baru;
  bagian "Serah terima sesi Lead" di INDEX dan "Lanjutan untuk sesi berikutnya" di laporan dev.
- **Rubrik tingkat model** (tinggi/menengah/ringan) + pemetaan model di `PROJECT.md` §2; field `tingkat:` di handoff, `model:` di laporan;
  QA disarankan model berbeda dari developer.
- **Gerbang risiko** (`LEAD.md` §2a) + field `risiko: normal|tinggi`: decision, simulasi/dry-run, canary, langkah nyata dijalankan
  pemilik proyek, QA tingkat tinggi.
- **Label perintah per lingkungan** (`💻 LOKAL` / `🖥️ VPS`, `PROJECT.md` §3).
- **`scripts/workflow/check-docs`** (bash + PowerShell), disalin ke proyek bersama `new-worktree`.
- **`--upgrade` / `-Upgrade`**: perbarui berkas generik kit di proyek terpasang tanpa menyentuh berkas proyek; decision upgrade otomatis.
### Pelajaran
- solana-trading-bot (alur kerja sendiri): indeks dari skrip + `--check`, field `model`, label perintah per lingkungan, dan gerbang dana
  nyata (D-005 di proyek itu) diangkat ke kit. Mode workstream (id per jalur kerja) dicatat untuk dipertimbangkan.

## [0.3.0] — 2026-10-30
### Ditambahkan
- **Jenis aplikasi `ui` / `data` / `api`** (`PROJECT.md` §2, `APP.md` §2): `QA.md` §2 dipecah per jenis — `data` menguji validasi
  skema keluaran, metrik dataset uji vs baseline + toleransi, sampel manual, dapat diulang, dan kebocoran data ke git; `api` menguji
  kontrak endpoint & otorisasi. Kontrak antar aplikasi diuji di semua jenis.
- `PROJECT.md` §7 **Data** (RAW di luar git, data matang, dataset uji tetap, baseline metrik) dan §8 **Kontrak antar aplikasi**
  (produsen, konsumen, berkas skema, test; perubahan kontrak = satu handoff produsen+konsumen).
- Template QA handoff/laporan: bagian Data uji & metrik; bukti `data` = `metrik.md`/`.csv` di `publications/_bukti/`.
- DoD dibedakan per jenis; rubrik model: pipeline/NLP/kontrak data/desain evaluasi → kelas Opus high.
### Pelajaran
- indoskillmap (NLP → Agregator → Web): aturan kit sebelumnya hanya cocok untuk aplikasi web.

## [0.2.0] — 2026-10-30
### Ditambahkan
- **Mode migrasi** (`--migrasi` / `-Migrasi`) untuk proyek yang sudah punya alur kerja lama: syarat `docs-old/` (hasil `git mv docs docs-old`),
  `docs/MIGRASI.md` (prosedur & checklist Lead: tulis ulang hanya yang masih hidup, tabel Peta id lama, id baru lanjut dari main lama
  tertinggi), decision `D-H000-02`, baris migrasi di INDEX, field `legacy_id` di template, peringatan `docs-old/` di `CLAUDE.md`.
- Installer **menolak** memasang bila `docs/` berisi alur kerja lain (`docs/handoff/` atau `docs/**/INDEX.md`) dan menampilkan
  perintah `git mv`; menampilkan daftar berkas alur v1 di root (`PLAN_*`, `progress_*`, `SKILL_*`, …).
- Pesan "folder tidak ditemukan" yang jelas; `.gitattributes` (LF).
### Diperbaiki
- Template ber-CRLF (checkout Windows dengan `autocrlf`) membuat blok `[multi-app]` tidak terhapus di mode satu aplikasi.
  Installer kini menormalkan akhir baris ke LF sebelum memproses penanda.
### Diubah
- Pemroses penanda generik: tag `multi-app`, `single-app`, `migrasi`, `tanpa-migrasi` dalam bentuk baris, blok, span, dan YAML.
### Pelajaran
- Memasang kit di atas alur kerja lama (argopuro_walida, 30 Okt 2026) menghasilkan dua INDEX/LEAD dan `CLAUDE.md` yang mengalihkan
  sesi Lead lama yang masih berjalan → deteksi + mode migrasi.

## [0.1.2] — 2026-10-30
### Diperbaiki
- `new-worktree`: branch item baru dibuat dengan `--no-track`. Sebelumnya branch mengikuti `origin/main`, sehingga `git push`
  biasa ditolak atau — dengan `push.default=upstream` — mendorong commit item ke `main`. Skrip kini mencetak perintah push pertama.
- `DEVELOPER.md` DoD 8: push pertama `git push -u origin <branch>`.
- `new-worktree.ps1` diuji di Windows PowerShell 5.1.

## [0.1.1] — 2026-10-30
### Diperbaiki
- `install.ps1`, `new-worktree.ps1`: tanpa karakter non-ASCII di pesan skrip. Windows PowerShell 5.1 membaca skrip tanpa BOM
  sebagai ANSI sehingga `§`/`—` tampil rusak (`Â§`). Isi berkas yang dihasilkan tidak terdampak.
- `install.ps1` diuji di Windows (mode multi-aplikasi): 29 berkas, tanpa sisa penanda.

## [0.1.0] — 2026-10-30
Rilis pertama, diangkat dari alur kerja proyek SIMANTARA (D-H000-02, D-H000-03 di proyek itu) setelah dua siklus penuh
(H017–H028).

### Isi
- Peran Lead, Developer, QA, Arsitek (`template/docs/*.md`), template dev/QA handoff, laporan, finding, decision.
- Model git satu pemilik: Lead menulis dokumen langsung ke `main`; satu branch per item untuk dev, QA, dan semua putaran;
  status hanya di INDEX; penutupan lewat merge commit + commit penutupan Lead.
- Penutupan item: cek "yang diuji = yang di-merge" dan simulasi merge (`git merge-tree`) sebelum minta persetujuan.
- Register asumsi dua sumber (asumsi developer; keputusan sementara pemilik proyek = decision `provisional`).
- Mode multi-aplikasi: `docs/apps/<app>/APP.md`, field `app:`, kolom App, tag aplikasi di nama file.
- Skrip `install` (tanpa menimpa) dan `new-worktree` (branch dari frontmatter, salin `.worktree-copy`) untuk bash & PowerShell.

### Pelajaran yang dibawa dari SIMANTARA
- Sesi QA paralel di satu checkout saling menimpa DB dan berkas → satu folder per sesi, DB & port QA per item.
- Folder dependensi yang di-symlink ke checkout utama membuat test menjalankan kode branch lain → salin, jangan symlink.
- Dokumen Lead lewat PR yang belum di-merge membuat developer menyalin handoff dan QA membaca aturan dari `origin/main` → Lead
  menulis langsung ke `main`.
- Dua sesi bertindak sebagai Lead untuk laporan yang sama → satu sesi Lead, peran Arsitek terpisah.
