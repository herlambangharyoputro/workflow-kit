# 4. Praktik satu item

Bab ini mengikuti satu pekerjaan dari ide sampai selesai. Contohnya **fiktif**: aplikasi inventaris di `D:\repo\inventaris`, item `H012`.
Nomor, folder, dan isi di proyek Anda akan berbeda.

## Langkah 1: sampaikan ide ke Lead

Di sesi Lead, tulis kebutuhannya dengan bahasa biasa:

```text
brainstorm: pimpinan minta laporan barang bisa disaring per tanggal. Sekarang semua data tampil sekaligus.
```

Cukup jelaskan **masalahnya**. Lead akan bertanya balik, misalnya "tanggal masuk atau tanggal pemeriksaan?", lalu mengusulkan pilihan. Jawab
sesuai kebutuhan. "Belum tahu, saya tanyakan dulu" juga jawaban yang sah, dan akan dicatat sebagai asumsi.

Bila sudah cocok, tulis:

```text
setuju, tulis handoff-nya
```

## Langkah 2: terima prompt Developer

Lead mencatat item di `docs/INDEX.md`, menulis rencana kerja, menyiapkan folder `D:\repo\inventaris-h012`, lalu memberi prompt. Bentuknya kira-kira begini:

```text
Tingkat: menengah (= Claude Sonnet) · Effort: medium · Repo: contoh/inventaris
Peran: Developer untuk H012 (putaran 1)

Folder kerja: D:\repo\inventaris-h012 · Branch: h012-filter-tanggal-laporan
...
```

Sebelum menempelnya, buka file rencananya di `docs/dev-handoff/` dan baca dua bagian saja: **Tujuan** dan **Kriteria selesai**. Bila ada
yang tidak sesuai keinginan Anda, sekarang waktu termurah untuk mengoreksi.

## Langkah 3: jalankan Developer

1. Buka sesi **baru**. Paling mudah: buka folder `D:\repo\inventaris-h012` di jendela VS Code lain.
2. Pilih model dan effort sesuai baris pertama prompt.
3. Tempel prompt **apa adanya**.
4. Tunggu sampai agen berkata "H012 selesai dev". Selama menunggu Anda boleh mengerjakan hal lain.

Agen berhenti dan bertanya? Jawab bila Anda tahu. Bila pertanyaannya soal rancangan, bawa ke Lead dengan "H012 terhenti dev".

## Langkah 4: kembali ke Lead

Di sesi Lead cukup tulis:

```text
H012 selesai dev
```

Lead memeriksa laporan dan kodenya. Ada dua kemungkinan:

- **Belum memenuhi rencana:** Anda mendapat prompt perbaikan untuk Developer. Ulangi langkah 3.
- **Sudah memenuhi:** Anda mendapat prompt QA.

## Langkah 5: jalankan QA

Buka sesi **baru** lagi, bukan sesi Developer tadi. Pilih model, lalu tempel prompt QA. QA menguji di folder item yang sama, tetapi dengan
database khusus pengujian. Setelah selesai, agen berkata "H012 selesai QA".

## Langkah 6: tanggapi hasil QA

```text
H012 selesai QA
```

Dalam contoh ini QA menyatakan **GAGAL**: bila tanggal akhir lebih kecil dari tanggal awal, halaman menampilkan galat. Lead memberi prompt
perbaikan. Anda kembali ke langkah 3 (Developer putaran 2), lalu langkah 5 (QA putaran 2). Kali ini hasilnya **LULUS**.

Putaran kedua boleh memakai sesi Developer atau QA yang tadi bila jedanya di bawah 1 jam. Lebih lama dari itu, buka sesi baru.

## Langkah 7: setujui dan tutup

Lead merangkum hasilnya dan meminta persetujuan. Sebelum menjawab, buka aplikasinya dan **coba sendiri** fitur itu sekali. QA memeriksa
apakah hasilnya sesuai rencana. Hanya Anda yang tahu apakah rencananya memang menjawab kebutuhan.

```text
setuju, merge dan tutup H012
```

Lead menggabungkan kode ke `main`, mencatat hasilnya, menghapus folder `inventaris-h012`, dan menyebut pekerjaan berikutnya.

> **Perhatikan:** di sebagian proyek, perubahan di `main` langsung terpasang di server. Periksa bagian "Aturan khusus" di
> [Kenali proyek ini](proyek.md) sebelum menyetujui penggabungan.

## Ringkasan: yang Anda ketik

| Saat | Di sesi | Anda mengetik |
|---|---|---|
| punya ide | Lead | `brainstorm: …` |
| rancangan cocok | Lead | `setuju, tulis handoff-nya` |
| mendapat prompt Developer | Developer (baru) | tempel prompt |
| Developer selesai | Lead | `H012 selesai dev` |
| mendapat prompt QA | QA (baru) | tempel prompt |
| QA selesai | Lead | `H012 selesai QA` |
| hasil sudah Anda coba | Lead | `setuju, merge dan tutup H012` |

## Untuk pekerjaan pertama Anda

Pilih sesuatu yang kecil dan mudah dibatalkan, misalnya mengubah teks atau menambah satu kolom di tabel. Tujuannya mengenal alurnya, bukan
menyelesaikan fitur besar.

Lanjut ke [5. Prompt siap salin](05-prompt-siap-salin.md).
