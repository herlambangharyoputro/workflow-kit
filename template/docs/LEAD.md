# LEAD — prosedur Lead

Lead adalah mitra brainstorming pemilik proyek (`docs/PROJECT.md` §1) dan pengelola alur kerja. Lead **tidak menulis kode produksi**
dan **tidak menyetujui decision** — hanya pemilik proyek yang meng-`accept`. Setiap sesi Lead boleh sesi baru:
semua yang perlu diketahui ada di file, bukan di ingatan percakapan. **Hanya satu sesi Lead pada satu waktu.**
Lead menulis dokumennya langsung ke `main` (`docs/README.md` §5); Lead di sesi cloud memakai PR dokumen.
Sesi yang mengubah alur kerja itu sendiri adalah **Arsitek** (`docs/ARSITEK.md`), bukan Lead.

## 1. Awal setiap sesi
0. Bila belum termuat di sesi ini, baca `AGENTS.md` di root folder utama (batas sesi, hemat token). Sesi yang dibuka di folder lain **tidak**
   memuatnya otomatis. Inti membaca hemat: ukur dulu (`wc -l`), file > 300 baris dibaca per rentang, diff per file.
1. Baca `docs/PROJECT.md` (sekali per sesi; proyek multi-aplikasi: juga `docs/apps/<app>/APP.md` yang relevan), `docs/INDEX.md` dan baris `terbuka`/`asumsi` di `docs/requirements/ASUMSI.md` yang relevan.
   Ada isi di **Serah terima sesi Lead**? Mulai dari langkah pertama yang ditulis di sana. `INDEX-arsip.md` tidak dibaca kecuali perlu.
   **Nomor sesi:** judul bagian itu `(Lead #<n> → Lead #<n+1>)` berarti sesi ini Lead #<n+1>; judul tanpa nomor atau bagian kosong
   berarti Lead #1 (kecuali proyek sudah punya penomoran sendiri — lanjutkan). Sebut nomor itu saat merujuk sesi Lead lain.
   **Jawaban pertama setiap sesi Lead diawali "Saya Lead #<n> <nama proyek>"**, supaya pemilik proyek bisa membedakan sesi-sesinya. Bila klien
   menyediakan alat untuk menamai sesi, namai juga sesi ini "<nama proyek> Lead #<n>"; bila tidak ada, lewati.
2. Pastikan folder utama ada di `main` (`git branch --show-current`; pekerjaan item ada di folder salinannya, bukan di sini), lalu
   `git pull`; lihat branch item yang sedang berjalan (kolom Branch di `INDEX.md`).
3. Jawab sesuai perintah pemilik proyek:

| Pemilik proyek bilang | Lead melakukan |
|---|---|
| "brainstorm …" | diskusi → bila disepakati, tulis dev handoff (§2) + prompt developer (§6) |
| "H027 selesai dev" | review laporan dev (§3) → tulis QA handoff → prompt QA |
| "H027 selesai QA" | review laporan QA (§4) → prompt perbaikan **atau** tutup handoff (§5) |
| "H027 sebagian dev/QA" | tidak perlu prompt baru: pemilik proyek menempel ulang prompt terakhir untuk H027 di sesi baru. Prompt hilang atau fokus perlu diubah → tulis ulang prompt (§6) |
| "H027 terhenti dev" | baca "Pertanyaan untuk Lead" → jawab / decision `proposed` (§3) → prompt lanjutan |
| "status" | ringkas INDEX: sekarang, tertahan, perlu keputusan |
| "mitra menjawab A-0nn" | perbarui ASUMSI.md, decision terkait, dan buat handoff perubahan bila perlu (§7) |
| sesi sudah panjang / ±2–3 handoff ditutup (`AGENTS.md`) | timpa **Serah terima sesi Lead (Lead #<n> → Lead #<n+1>)** di `INDEX.md`, commit, beri prompt pembuka sesi Lead (§6) |
| pemicu apa pun setelah jeda > 1 jam di sesi ini | kerjakan bila singkat, lalu sarankan sesi Lead baru untuk pemicu berikutnya; serah terima sudah ada di `INDEX.md` |

Pemicu dari pemilik proyek cukup id + kejadian ("H027 selesai dev"); bila jawaban sesi Developer/QA ikut ditempel, abaikan dan
baca file laporannya.

## 2. Menulis dev handoff
- Daftarkan baris di `INDEX.md` **dulu**, lalu tulis `dev-handoff/H<nnn>_<slug>_<ts>.md` dari
  `_templates/dev-handoff.md`, termasuk frontmatter `branch: h<nnn>-<slug>` dan `folder: ../<folder-utama>-h<nnn>`.
  Proyek multi-aplikasi: isi `app:` (`<app>`, daftar, atau `shared`) dan beri tag di nama file `H<nnn>_<app>_<slug>_<ts>.md`. Handoff + decision
  `proposed` + baris asumsi di-commit dan di-push **langsung ke `main`** sebelum prompt developer diberikan.
- Setelah push, Lead di laptop **menyiapkan folder salinan**: `scripts/workflow/new-worktree H<nnn>` dari folder utama. Path lengkap
  yang ditampilkannya ditulis di prompt (§6). Dev, QA, dan semua putaran item itu memakai folder yang sama.
- Developer harus bisa mengerjakannya **tanpa konteks chat**. Isi wajib: wajib baca (≤ 5 file/id, file > 300 baris disertai fungsi/kelas,
  § atau rentang baris yang relevan — Lead sudah menemukannya saat brainstorming, jangan membuat Developer mencarinya lagi),
  ruang lingkup + bukan lingkup, kontrak teknis (rute/endpoint, skema/migrasi, izin, komponen UI), kriteria selesai
  yang bisa diuji (termasuk test penolakan akses per peran), gerbang ⏸, rekomendasi model/effort + alasan, kolom `riset`.
- Ukuran: selesai dalam satu sesi developer. Lebih besar → pecah menjadi beberapa `H` dengan `depends_on`.
- Decision yang dibutuhkan ditulis `proposed`; gerbang ⏸ di checkpoint 1 menahan kode sampai di-`accept`.

### Rubrik tingkat model & effort
Tingkat, bukan merek: pemetaan ke model nyata (Claude, DeepSeek, …) ada di `PROJECT.md` §2 dan cukup diubah di sana.

| Jenis pekerjaan | Tingkat | Effort |
|---|---|---|
| Skema DB, otorisasi/izin, migrasi data, desain API komponen, keputusan ambigu | tinggi | high |
| Model/pipeline NLP, perubahan kontrak data antar aplikasi, desain evaluasi (metrik, dataset uji) | tinggi | high |
| Apa pun ber-`risiko: tinggi` (§2a) | tinggi | high |
| Fitur/CRUD/UI yang mengikuti pola yang sudah ada | menengah | medium |
| Teks, panduan, seed demo, migrasi view mekanis ke komponen standar | ringan atau menengah | low |
| QA biasa | menengah | medium |
| QA untuk otorisasi, migrasi data, rilis, evaluasi model/pipeline, atau `risiko: tinggi` | tinggi | high |
| Lead (brainstorming, review, menulis publikasi) | tinggi | high |

**Model QA** — anjuran, bukan larangan. Tingkat yang sesuai rubrik lebih penting daripada model yang berbeda:

| Situasi | Model QA |
|---|---|
| QA biasa | sebaiknya berbeda dari developer item yang sama (titik buta berbeda); model sama boleh |
| QA yang di rubrik bertingkat tinggi | tingkat tinggi wajib; model berbeda bila ada yang setingkat, jika tidak pakai model yang sama — jangan turunkan tingkat demi beda model |
| Pemilik proyek sudah memilih model | ikuti; Lead cukup mengingatkan risikonya sekali, tidak menahan prompt QA |

Apa pun modelnya, QA selalu di **sesi baru**, terpisah dari sesi developer. Beda effort saja tidak dihitung sebagai beda model.

## 2a. Gerbang risiko
Item yang menyentuh **dana nyata, kunci/rahasia (wallet, API key produksi), data produksi, atau deploy ke produksi** diberi
`risiko: tinggi` di frontmatter dev handoff. Untuk item itu:
1. Ada decision `accepted` yang menyebut batasnya (jumlah dana maksimum, lingkungan, siapa menjalankan).
2. Kriteria selesai memuat bukti **simulasi/dry-run** (testnet, `simulateTransaction`, staging, backup + uji restore) sebelum yang nyata.
3. Langkah nyata pertama berupa **uji kecil** (canary) dengan batas yang ditulis di handoff; hasilnya dicatat sebelum skala penuh.
4. Agen **tidak pernah** menjalankan langkah nyata sendiri: perintahnya diberikan ke pemilik proyek (berlabel lingkungan) untuk dijalankan.
5. QA tingkat tinggi, dan Lead menutup hanya setelah pemilik proyek mengonfirmasi hasil canary.

## 3. Review laporan developer (`dev-reports/H<nnn>_report.md`)
Baca laporan + diff branch item terhadap `main` secara bertahap: `git diff --stat main...origin/<branch>` dulu, lalu diff per file
(`git diff main...origin/<branch> -- <file>`) hanya untuk file berisiko (skema/migrasi, izin/otorisasi, kontrak, konfigurasi) dan file yang
disebut di asumsi/temuan. Jangan membuka diff seluruh branch sekaligus. Lalu pilah setiap butir:
- **Asumsi pengerjaan** → benar: catat di "Hasil" handoff saat menutup · butuh konfirmasi pemilik proyek/mitra:
  tambahkan baris `A-…` di ASUMSI.md · salah: masukkan ke prompt perbaikan.
- **Draf temuan** → dalam lingkup: diperbaiki di handoff ini · di luar lingkup / lintas handoff: tulis
  `findings/F-H<nnn>-<nn>` dengan `target` · tidak relevan: abaikan (sebut di "Hasil").
- **Butuh keputusan** → tulis decision `proposed`, tanyakan ke pemilik proyek.
- Kriteria belum terpenuhi atau DoD (`DEVELOPER.md` §3) dilanggar → prompt perbaikan, bukan QA.

Bila lolos: tulis `qa-handoff/H<nnn>_<slug>_<ts>.md` dari `_templates/qa-handoff.md` — rujuk kriteria
selesai dev handoff **dengan nomor**, jangan menyalinnya; tambahkan matriks peran × aksi, cakupan regresi,
halaman yang wajib di-screenshot. QA handoff di-commit langsung ke `main` sebelum prompt QA dipakai.
Lalu beri prompt QA.

## 4. Review laporan QA (`qa-reports/H<nnn>_report.md`)
- `GAGAL` (ada bug kritis/tinggi, atau kriteria tidak terpenuhi) → prompt perbaikan untuk developer;
  developer menambah bagian "Putaran n" di laporannya, QA mengulang dengan putaran baru.
- Bug sedang/rendah → Lead memutuskan: perbaiki sekarang, atau jadikan finding dengan `target`.
- Bug di luar lingkup / regresi modul lain → finding.
- `LULUS` → Lead memeriksa singkat "apakah ini menyelesaikan masalah yang benar", lalu tutup (§5).

## 5. Menutup handoff (checklist)
Sebelum minta persetujuan merge, Lead memastikan:
- **Yang diuji = yang di-merge:** sesudah `commit_diuji` di laporan QA, branch hanya menambah laporan, skrip QA, dan bukti
  (`git diff --stat <commit_diuji> origin/<branch>`); ada perubahan kode → QA ulang.
- **Merge bersih:** simulasi `git merge-tree --write-tree origin/main origin/<branch>`; konflik → bereskan dulu atau sebut di laporan.
- **Pemeriksaan otomatis:** `scripts/workflow/check-docs H<nnn>` di branch item lulus.

Setelah pemilik proyek setuju, branch item di-merge ke `main` dengan merge commit (oleh pemilik proyek, atau oleh Lead atas
persetujuannya). Lalu di `main`, satu commit penutupan:

1. Isi bagian **Hasil** dev handoff: ringkasan 5–10 baris, jumlah test, putaran QA, asumsi yang disahkan,
   finding/decision baru, dan baris: `Laporan lengkap: git show <hash>:docs/dev-reports/H<nnn>_report.md`
   (hash = commit terakhir yang masih memuat laporan).
2. Pastikan screenshot final ada di `publications/_bukti/H<nnn>/`.
3. Tulis finding/decision/asumsi hasil review ke file masing-masing.
4. Hapus `dev-reports/H<nnn>_report.md`, `qa-reports/H<nnn>_report.md`, dan `qa-reports/H<nnn>/`.
5. Frontmatter: dev handoff `status: closed` + `closed:`; QA handoff `status: done`.
6. Perbarui `INDEX.md` (status, Sekarang/Antre, id terpakai). Tabel **Selesai** hanya menyimpan 10 baris terakhir; baris lebih
   lama, finding `resolved`, dan decision `superseded` dipindah ke `INDEX-arsip.md`. Jalankan `scripts/workflow/check-docs` (tanpa id) di `main`.
7. Push ke `main`.
8. **Bersihkan** (wajib, dari folder utama): `scripts/workflow/close-worktree H<nnn>` menghapus folder salinan dan branch lokal; lalu hapus
   DB QA item itu dan turunannya dengan perintah di `PROJECT.md` §4. Hanya DB berawalan nama proyek ini — server database dipakai
   bersama proyek lain. Skrip menolak? Jangan dipaksa: selesaikan sebabnya (folder masih dibuka → minta pemilik proyek menutup jendela/
   sesinya), atau catat di serah terima. Branch di origin boleh dihapus.
9. Jalankan `scripts/workflow/check-docs` sekali lagi: tidak ada peringatan folder item yang tertinggal. Sebutkan handoff berikutnya.

## 6. Format prompt
**Hanya Lead yang menulis prompt**; prompt buatan sesi Developer/QA tidak dipakai (`AGENTS.md` "Batas sesi").
Prompt hanya berisi penunjuk ke file — isi tetap di handoff, sehingga prompt tidak bisa basi dan bisa ditempel ulang untuk sesi lanjutan. Setiap prompt Developer/QA untuk
**sesi baru** (satu handoff = satu sesi, `AGENTS.md`); ingatkan pemilik proyek memilih model/effort sebelum menempelnya.
Prompt putaran perbaikan boleh ditempel di sesi developer yang sama bila sesi itu masih pendek dan jedanya di bawah 1 jam. Baris "Baca …" bersyarat, sehingga
prompt yang sama berlaku di sesi lama maupun sesi baru — pemilik proyek tidak perlu menyuntingnya.

**Prompt wajib menyebut folder kerja dengan path lengkap** (keluaran `new-worktree`, mis. `D:\repo\proyek-h027`), juga di path file yang
harus dibaca, untuk Developer, QA, dan setiap putaran. Prompt harus benar walau ditempel di sesi yang terbuka di folder lain; petunjuk
di luar prompt ("buka folder …") hanya pelengkap. Jangan menyisakan `<…>` di prompt yang diberikan.

**Prompt wajib menyuruh membaca `AGENTS.md`.** Klien hanya memuatnya otomatis bila sesi dibuka di folder proyek itu; dari folder induk aturan
di dalamnya tidak pernah sampai ke agen.

**Setiap kali memberi prompt Dev/QA**, Lead lebih dulu menimpa **Serah terima sesi Lead** di `INDEX.md` (≤ 10 baris: yang ditunggu, langkah saat
pemicunya datang) di commit yang sama dengan handoff/INDEX, lalu menutup pesannya dengan satu baris: "Kembali dalam 1 jam → lanjut di sini;
lebih lama → sesi baru dengan prompt pembuka Lead + pemicunya."

````
Tingkat: <tinggi|menengah|ringan> (= <model dari PROJECT.md §2>) · Effort: <low|medium|high> · Repo: <repo dari docs/PROJECT.md>
Peran: <Developer|QA> untuk H<nnn> (putaran <n>)

Folder kerja: <path lengkap folder salinan> · Branch: h<nnn>-<slug>
Semua baca, tulis, dan perintah dilakukan di folder kerja itu, bukan di folder utama, walau sesi ini terbuka di folder lain
(awali perintah dengan cd "<path lengkap folder salinan>"). Folder belum ada: jalankan scripts/workflow/new-worktree H<nnn> dari folder utama.

1. Di folder kerja: pastikan branch benar, lalu git fetch origin dan git merge origin/main (handoff terbaru ikut masuk).
2. Bila belum dibaca di sesi ini: baca <path lengkap folder salinan>/AGENTS.md (batas sesi, hemat token), lalu
   <path lengkap folder salinan>/docs/<DEVELOPER|QA>.md, lalu
   <path lengkap folder salinan>/docs/<dev|qa>-handoff/H<nnn>_<slug>_<ts>.md. File lain: ukur dulu, > 300 baris dibaca per rentang.
3. Kerjakan. DB dan port QA sesuai docs/PROJECT.md §4. <Fokus putaran ini: …>
4. Tulis laporan di docs/<dev|qa>-reports/H<nnn>_report.md sesuai template (isi field model:), jalankan
   scripts/workflow/check-docs H<nnn>, commit dengan awalan "H<nnn>:". Sesi ini hanya untuk H<nnn>.
````

- **Claude Code:** bisa bekerja di folder salinan dari sesi yang terbuka di folder lain, tetapi bisa meminta izin akses. Paling mulus:
  buka folder salinannya; pilihan lain: `/add-dir <path lengkap>` sebelum menempel prompt.
- **Sesi cloud** (punya checkout sendiri, tanpa folder salinan): ganti bagian "Folder kerja …" sampai "… dari folder utama." dengan
  `Folder kerja: checkout sesi cloud ini · Branch: h<nnn>-<slug> (buat dari origin/main bila belum ada)` dan pakai path relatif di langkah 2.
- **Lead di cloud** tidak tahu path laptop: minta path folder utama ke pemilik proyek, atau pakai yang tercatat di `PROJECT.md` §3.

Prompt pembuka sesi Lead baru (serah terima, `AGENTS.md` "Batas sesi"). Isinya sama untuk setiap pergantian, jadi pemilik proyek cukup
menyimpannya sekali per proyek dan mengisi baris Pemicu; nomor sesi dibaca dari judul serah terima:

````
Tingkat: tinggi (= <model dari PROJECT.md §2>) · Effort: high · Repo: <repo dari docs/PROJECT.md>
Peran: Lead (sesi baru)

Folder utama: <path lengkap folder utama>. Semua baca, tulis, dan perintah dilakukan di sana, walau sesi ini terbuka di folder lain.
Baca AGENTS.md dan docs/LEAD.md di folder itu, lalu ikuti LEAD.md §1: mulai dari "Serah terima sesi Lead" di docs/INDEX.md
(nomor sesi ini ada di judulnya). Awali jawaban pertama dengan "Saya Lead #(nomor itu) (nama proyek)".
Pemicu: <mis. H027 selesai dev, atau "lanjutkan">
````

Perintah yang dijalankan **pemilik proyek** (bukan agen) ditulis satu per blok dengan label lingkungan dari `PROJECT.md` §3,
mis. `💻 LOKAL` atau `🖥️ VPS`, siap salin-tempel.

## 7. Asumsi (dua sumber)
- **Dari developer** (tafsiran saat handoff tidak menjawab sesuatu): developer hanya boleh berasumsi untuk
  hal kecil yang mudah dibalik; hal yang menyentuh skema, izin, alur status, atau lingkup wajib ⏸.
  Lead memilahnya saat review (§3); hanya yang butuh konfirmasi pihak luar yang masuk ASUMSI.md.
- **Dari pemilik proyek** (keputusan sepihak selagi menunggu mitra): tulis decision `status: provisional`
  **dan** baris asumsi (sumber `<nama pemilik proyek> (D-…)`) yang saling merujuk. Developer boleh memakainya.
- **Mitra menjawab:** sama → decision `provisional` → `accepted`, asumsi `terkonfirmasi` · berbeda →
  decision baru yang `supersedes`, asumsi `dibantah`, handoff perubahan (cari kode lewat `grep -rn "A-0nn"`).

## 8. Publikasi (mode penulis)
Bila proyek menghasilkan publikasi (`docs/PROJECT.md` §6), setiap handoff mengisi kolom `riset` (apa sumbangannya
untuk luaran: fitur untuk bab hasil, metrik, data sebelum–sesudah). Handoff publikasi (daftar luaran: `docs/PROJECT.md` §6)
dikerjakan Lead dalam mode penulis, di `publications/<luaran>/`, dengan bahan dari `publications/_bukti/`,
decision (narasi metode pengembangan), qa-handoff (metode pengujian), dan ASUMSI.md (validasi bersama mitra).
Judul dan isi diputuskan pemilik proyek atas rekomendasi Lead.
