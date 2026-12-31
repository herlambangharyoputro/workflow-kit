# 6. Hemat token dan batas sesi

**Token** adalah satuan teks yang diproses agen, dan jatah langganan Anda dihitung dari situ. Kebiasaan membuka dan menutup sesi sangat
memengaruhi seberapa cepat jatah itu habis.

## Yang perlu dipahami

Setiap kali Anda mengirim pesan, agen memproses ulang **seluruh isi percakapan**, termasuk semua file yang pernah dibacanya. Percakapan panjang
membuat pesan pendek pun mahal.

Selama Anda aktif, isi percakapan tersimpan sementara di *cache* sehingga pemrosesan ulangnya murah. Cache ini hilang setelah sekitar
**1 jam** tanpa pesan. Pesan berikutnya memproses semuanya dari awal dengan harga penuh.

## Lanjut atau buka sesi baru?

Hitung 1 jam sejak **balasan terakhir** agen, bukan sejak sesi dibuka.

| Keadaan | Sebaiknya |
|---|---|
| Kurang dari 1 jam, item masih sama | lanjutkan sesi itu |
| Lebih dari 1 jam | buka sesi baru |
| Item sudah selesai, mau mulai item lain | buka sesi baru |
| Lead sudah menutup 2–3 item | buka sesi Lead baru |
| Jatah langganan habis dan memakai kredit tambahan | buka sesi baru, karena cache bisa hanya bertahan beberapa menit |

Menutup sesi tidak menghilangkan pekerjaan. Lead menulis serah terima di `docs/INDEX.md` setiap kali memberi prompt, jadi sesi baru tahu harus
mulai dari mana.

## Kebiasaan yang menghemat

1. **Satu sesi, satu item** untuk Developer dan QA.
2. **Pilih model sebelum pesan pertama.** Mengganti model di tengah sesi membuat semuanya diproses ulang.
3. **Cukup tulis pemicunya.** "H012 selesai dev" sudah cukup. Menempel laporan hanya menggandakan isinya.
4. **Kirim beberapa pertanyaan sekaligus** dalam satu pesan.
5. **Ikuti saran model dari Lead.** Pekerjaan sederhana tidak memerlukan model termahal.
6. **Matikan skill dan konektor yang tidak dipakai** di pengaturan Claude, karena daftarnya ikut terkirim di setiap sesi.

## Bekerja di beberapa proyek sekaligus

Boleh. Ini tidak membuat tiap pekerjaan lebih mahal, hanya membuat jatah lebih cepat habis. Yang boros adalah sesi yang ditinggal lebih dari
1 jam lalu dilanjutkan. Kerjakan sebanyak yang sempat Anda tanggapi.

## Jangan berhemat di sini

- Jangan melewati QA. Bug yang lolos jauh lebih mahal diperbaiki belakangan.
- Jangan menurunkan tingkat model untuk pekerjaan yang menyangkut hak akses, perubahan database, atau rilis.

Lanjut ke [7. Masalah umum](07-masalah-umum.md).
