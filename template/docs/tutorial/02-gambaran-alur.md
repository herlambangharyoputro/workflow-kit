# 2. Gambaran alur

Satu pekerjaan, misalnya "tambah filter tanggal di laporan", disebut **item**. Setiap item punya nomor tetap seperti `H012` dan melewati
tahap yang sama.

## Perjalanan satu item

| Tahap | Siapa | Yang terjadi | Hasilnya |
|---|---|---|---|
| 1. Ide | Anda + Lead | Anda menjelaskan kebutuhan. Lead bertanya dan mengusulkan pilihan | kesepakatan |
| 2. Rancangan | Lead | Menulis rencana kerja dan kriteria selesai | dev handoff dan prompt Developer |
| 3. Pengerjaan | Developer | Menulis kode dan test di folder terpisah | kode dan laporan |
| 4. Pemeriksaan | Lead | Membaca laporan dan bagian kode yang berisiko | rencana uji dan prompt QA |
| 5. Pengujian | QA | Menguji sendiri, tidak percaya begitu saja pada laporan Developer | verdict LULUS atau GAGAL |
| 6. Penutupan | Anda + Lead | Anda menyetujui, Lead menggabungkan kode dan merapikan catatan | item selesai |

Bila QA menyatakan GAGAL, item kembali ke tahap 3. Putaran ini boleh terjadi lebih dari sekali dan itu wajar.

## Anda yang menghubungkan setiap tahap

Agen tidak saling mengirim pesan. Setiap peran berjalan di **sesi** (percakapan) sendiri, dan Anda yang memindahkan pekerjaan di antaranya:

1. Lead memberi Anda sebuah prompt.
2. Anda menempelnya di sesi baru.
3. Agen di sesi itu selesai dan berkata, misalnya, "H012 selesai dev".
4. Anda mengetik kalimat pendek itu ke Lead. Tidak perlu menyalin laporannya, karena Lead membacanya sendiri dari file.

## Mengapa dibagi begini

- **Penguji berbeda dari pembuat.** Agen yang menulis kode cenderung menganggap kodenya benar. QA mulai dari nol di sesi lain.
- **Catatan di file, bukan di percakapan.** Sesi boleh ditutup kapan saja, dan orang lain bisa melanjutkan.
- **Satu item, satu folder, satu branch.** Pekerjaan yang belum selesai tidak mengganggu versi utama.

## Istilah

| Istilah | Artinya |
|---|---|
| Sesi | satu percakapan dengan agen |
| Prompt | teks yang Anda tempel untuk memulai atau mengarahkan sesi |
| Pemicu | kalimat pendek untuk Lead, seperti "H012 selesai QA" |
| Item, `H012` | satu pekerjaan dan nomornya |
| Handoff | rencana kerja (dev handoff) atau rencana uji (QA handoff) yang ditulis Lead |
| Laporan | catatan hasil dari Developer atau QA |
| Decision, `D-H012-01` | keputusan yang tercatat. Hanya Anda yang menyetujuinya |
| Finding, `F-H012-01` | temuan, misalnya bug di luar pekerjaan yang sedang berjalan |
| Asumsi, `A-005` | hal yang belum pasti dan menunggu jawaban pihak lain |
| Repo | folder proyek beserta seluruh riwayat perubahannya |
| Commit | satu titik simpan di riwayat |
| Branch | jalur perubahan yang terpisah dari versi utama (`main`) |
| Merge | menggabungkan branch ke `main` |
| Push | mengirim commit ke GitHub |
| Folder utama | folder proyek yang selalu berisi `main` |
| Folder salinan (worktree) | folder kerja khusus satu item, misalnya `inventaris-h012` |
| Putaran | satu kali bolak-balik antara Developer dan QA |

## Catatan disimpan di mana

| Ingin tahu | Buka |
|---|---|
| Apa yang sedang dikerjakan | `docs/INDEX.md` |
| Rencana sebuah pekerjaan | `docs/dev-handoff/` |
| Mengapa sesuatu dibuat begitu | `docs/decisions/` |
| Masalah yang sudah diketahui | `docs/findings/` |
| Hal yang belum pasti | `docs/requirements/ASUMSI.md` |
| Cara menjalankan dan menguji aplikasi | `docs/PROJECT.md` |

Lanjut ke [3. Peran](03-peran.md).
