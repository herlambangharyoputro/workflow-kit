# 7. Masalah umum

Aturan pertama: **pekerjaan yang sudah di-commit tidak hilang** walau sesi tertutup. Jangan buru-buru menghapus folder atau mengulang dari awal.

## Sesi

| Masalah | Yang dilakukan |
|---|---|
| Sesi Developer atau QA terputus di tengah jalan | Buka sesi baru, tempel ulang prompt yang sama. Agen melanjutkan dari catatan terakhir |
| Agen berkata "H012 sebagian dev, sesi sudah panjang" | Sama: sesi baru, prompt yang sama. Tidak perlu lapor ke Lead |
| Sesi Lead terputus | Buka sesi Lead baru dengan prompt pembuka dari [bab 5](05-prompt-siap-salin.md) |
| Jatah langganan habis | Tunggu sampai jatah pulih, lalu lanjutkan di sesi baru |
| Agen tampak lupa keputusan sebelumnya | Tanda sesi terlalu panjang. Minta "tulis serah terima", lalu buka sesi baru |
| Prompt hilang | Minta Lead: "tulis ulang prompt terakhir untuk H012" |

## Hasil kerja

| Masalah | Yang dilakukan |
|---|---|
| Developer berhenti karena butuh keputusan | Ketik ke Lead: "H012 terhenti dev" |
| QA menyatakan GAGAL | Wajar. Ketik ke Lead: "H012 selesai QA", lalu ikuti prompt perbaikannya |
| Sudah beberapa putaran dan masih GAGAL | Tanyakan ke Lead apakah rencananya perlu diubah atau item dipecah |
| QA menemukan bug yang tidak terkait item ini | Dicatat Lead sebagai finding dan dijadwalkan terpisah |
| LULUS, tetapi bukan yang saya maksud | Jangan setujui dulu. Jelaskan ke Lead apa yang berbeda dari harapan |
| Berubah pikiran setelah item ditutup | Buat item baru. Catatan item lama tidak diubah |

## Folder dan Git

| Masalah | Yang dilakukan |
|---|---|
| Muncul folder berakhiran `-h012` | Memang begitu. Itu folder kerja item H012, dan dihapus Lead saat item ditutup |
| Folder itu tidak bisa dihapus | Biasanya masih dibuka. Tutup jendela VS Code dan sesi yang memakainya, lalu minta Lead mengulang |
| Kode baru tidak terlihat di folder utama | Item belum digabung ke `main`, atau folder utama belum diperbarui. Tanyakan ke Lead |
| Agen melaporkan konflik saat menggabungkan | Serahkan ke Lead. Jangan memilih sendiri bila tidak yakin |
| Port sudah terpakai saat menjalankan aplikasi | Proyek lain mungkin sedang berjalan. Jangan matikan program yang tidak Anda kenal; minta agen memakai port lain |

## Berhenti dulu dan tanyakan

Jangan mengizinkan agen melanjutkan sebelum Anda paham, bila perintahnya:

- menghapus atau mengosongkan database, misalnya memuat kata `drop`, `wipe`, atau `migrate:fresh`;
- menghapus folder atau file yang tidak Anda kenal;
- memakai `--force`, terutama `git push --force`;
- menyentuh server produksi, dana, atau kunci rahasia;
- meminta Anda menempel password atau token di percakapan.

Kalimat yang aman dipakai kapan saja:

```text
tunggu, jangan dijalankan dulu. Jelaskan apa yang berubah, apakah bisa dibatalkan, dan pilihan yang lebih aman.
```

## Password atau token terlanjur terkirim

Bila rahasia sudah masuk ke percakapan, commit, atau tangkapan layar, **ganti rahasianya** di layanan asalnya. Menghapus pesannya saja tidak cukup,
karena commit lama tetap menyimpannya. Setelah itu beri tahu Lead supaya dicatat.

## Masih buntu?

Ketik ke Lead: "saya bingung, jelaskan keadaan sekarang dan satu langkah berikutnya". Bila Lead pun tidak bisa menjawab, hubungi kontak di
[Kenali proyek ini](proyek.md).
