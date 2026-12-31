# 5. Prompt siap salin

Ganti `D:\repo\inventaris` dengan folder utama Anda dan `H012` dengan nomor item yang sebenarnya.

## Membuka sesi Lead

Dipakai setiap kali memulai sesi Lead baru. Isinya selalu sama, yang berubah hanya baris **Pemicu**.

```text
Peran: Lead (sesi baru)

Folder utama: D:\repo\inventaris. Semua baca, tulis, dan perintah dilakukan di sana, walau sesi ini terbuka di folder lain.
Baca AGENTS.md dan docs/LEAD.md di folder itu, lalu ikuti LEAD.md §1: mulai dari "Serah terima sesi Lead" di docs/INDEX.md
(nomor sesi ini ada di judulnya). Awali jawaban pertama dengan "Saya Lead #(nomor itu) (nama proyek)".
Pemicu: lanjutkan
```

Isi baris Pemicu dengan salah satu:

| Pemicu | Kapan |
|---|---|
| `lanjutkan` | meneruskan pekerjaan terakhir |
| `status` | hanya ingin tahu keadaan proyek |
| `H012 selesai dev` | Developer baru selesai |
| `H012 selesai QA` | QA baru selesai |
| `brainstorm: <ide Anda>` | punya ide baru |

Setiap sesi Lead punya nomor urut. Anda tidak perlu menuliskannya: Lead membacanya dari catatan dan menyebutnya di jawaban pertama. Nomor itu
memudahkan Anda mencari sesi yang benar di daftar percakapan.

Simpan prompt ini di file teks di laptop Anda dengan alamat folder yang sudah benar, supaya tinggal salin.

## Di sesi Lead yang sudah terbuka

Tidak perlu prompt panjang. Ketik saja:

| Keperluan | Ketik |
|---|---|
| Ide baru | `brainstorm: <masalah yang ingin diselesaikan>` |
| Melaporkan bug | `ada bug: <apa yang dilakukan, apa yang terjadi, apa yang seharusnya>` |
| Developer selesai | `H012 selesai dev` |
| Developer berhenti karena butuh keputusan | `H012 terhenti dev` |
| QA selesai | `H012 selesai QA` |
| Menyetujui usulan keputusan | `setuju D-H012-01` |
| Menyetujui penggabungan | `setuju, merge dan tutup H012` |
| Pihak luar sudah menjawab | `mitra menjawab A-005: <jawabannya>` |
| Meminta penjelasan | `jelaskan dengan bahasa sederhana, saya belum paham bagian <…>` |

Laporan bug yang baik memuat tiga hal: langkah yang dilakukan, yang terjadi, dan yang seharusnya. Tangkapan layar sangat membantu, asal tidak
memuat data pribadi atau password.

## Sesi Developer dan QA

**Jangan menulis prompt ini sendiri.** Prompt Developer dan QA selalu dibuat Lead, karena memuat folder, branch, dan rencana yang tepat.

- Tempel apa adanya, tanpa disunting.
- Selalu di sesi baru untuk item baru.
- Prompt yang sama boleh ditempel ulang bila sesinya terputus. Agen melanjutkan dari catatan terakhir.

Prompt hilang? Minta ke Lead:

```text
tulis ulang prompt terakhir untuk H012
```

## Sesi Arsitek

Hanya untuk mengubah cara kerja, bukan aplikasinya:

```text
Kamu Arsitek. Folder utama: D:\repo\inventaris. Baca AGENTS.md dan docs/ARSITEK.md di folder itu.
Masalah yang ingin diperbaiki: <jelaskan kejadian nyatanya>
```

Lanjut ke [6. Hemat token dan batas sesi](06-hemat-token-dan-batas-sesi.md).
