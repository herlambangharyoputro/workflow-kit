# 3. Peran

Ada empat peran agen dan satu peran manusia. Peran ditentukan oleh prompt pertama di sebuah sesi, dan tidak berganti di tengah jalan.

## Ringkasan

| Peran | Tugas utama | Tidak boleh |
|---|---|---|
| **Pemilik proyek** (Anda) | menentukan kebutuhan, memutuskan, menyetujui | — |
| **Lead** | merancang, memeriksa, mencatat, menutup item | menulis kode aplikasi, menyetujui keputusan |
| **Developer** | menulis kode dan test untuk satu item | mengerjakan hal di luar rencana, mengubah catatan milik Lead |
| **QA** | menguji satu item secara mandiri | memperbaiki kode yang diujinya |
| **Arsitek** | memperbaiki cara kerja ini sendiri | menjalankan tugas Lead |

## Pemilik proyek: Anda

Sebagai penerus, inilah peran Anda. Yang hanya bisa Anda lakukan:

- **Memutuskan** apa yang dikerjakan dan mana yang didahulukan.
- **Menyetujui decision.** Lead mengusulkan beberapa pilihan beserta sarannya. Pekerjaan yang bergantung padanya menunggu jawaban Anda.
- **Memilih model** sebelum menempel prompt. Lead memberi saran, pilihan tetap di tangan Anda.
- **Menyetujui penggabungan** ke `main` setelah QA menyatakan LULUS.
- **Menjalankan langkah nyata** yang berisiko: data produksi, dana, kunci rahasia, rilis. Agen menuliskan perintahnya, Anda yang menjalankan.
- **Bertanya ke pihak luar** (mitra, pengguna) dan meneruskan jawabannya ke Lead.

Anda boleh selalu bertanya "mengapa" atau meminta penjelasan yang lebih sederhana sebelum menyetujui apa pun.

## Lead

Lead adalah teman diskusi sekaligus pencatat. Semua pekerjaan dimulai dan berakhir di sini.

- **Menerima dari Anda:** ide, pertanyaan, dan pemicu seperti "H012 selesai dev".
- **Menghasilkan:** handoff, prompt untuk Developer dan QA, usulan decision, dan `docs/INDEX.md` yang selalu mutakhir.
- **Aturan penting:** hanya **satu** sesi Lead yang aktif pada satu waktu. Dua Lead sekaligus akan menimpa catatan satu sama lain.

Bekerja dalam tim? Sepakati siapa yang memegang sesi Lead hari itu.

## Developer

- **Menerima:** satu prompt dari Lead yang menunjuk ke satu dev handoff.
- **Menghasilkan:** kode, test, dan laporan di folder salinan item itu.
- **Berhenti dan bertanya** bila rencana tidak menjawab hal penting, misalnya bentuk database, hak akses, atau data nyata.
- **Selesai dengan kalimat** "H012 selesai dev". Satu sesi Developer hanya untuk satu item.

## QA

- **Menerima:** satu prompt dari Lead yang menunjuk ke satu QA handoff.
- **Menghasilkan:** verdict **LULUS** atau **GAGAL** beserta buktinya, misalnya tangkapan layar.
- **Selalu di sesi baru**, terpisah dari sesi Developer. Sebaiknya memakai model yang berbeda, supaya kekurangan yang luput dari satu model
  tertangkap oleh yang lain.
- **Tingkat bug:** kritis, tinggi, sedang, rendah. Item tidak bisa LULUS bila masih ada bug kritis atau tinggi.

## Arsitek

Dipanggil hanya bila **cara kerjanya** yang bermasalah, bukan aplikasinya. Contohnya aturan yang sering dilanggar, atau memperbarui alur kerja
ke versi baru. Sehari-hari Anda tidak membutuhkannya.

## Siapa yang saya hubungi?

| Saya ingin… | Buka sesi |
|---|---|
| membahas ide atau meminta fitur | Lead |
| melaporkan bug | Lead |
| tahu keadaan proyek | Lead, dengan pemicu `status` |
| mulai mengerjakan item yang sudah dirancang | Developer, dengan prompt dari Lead |
| menguji hasil kerja | QA, dengan prompt dari Lead |
| mengubah aturan alur kerja | Arsitek |

Aturan lengkap tiap peran, yang dibaca agen, ada di `docs/LEAD.md`, `docs/DEVELOPER.md`, `docs/QA.md`, dan `docs/ARSITEK.md`.

Lanjut ke [4. Praktik satu item](04-praktik-satu-item.md).
