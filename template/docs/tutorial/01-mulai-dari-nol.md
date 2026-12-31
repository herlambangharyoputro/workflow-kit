# 1. Mulai dari nol

Di akhir bab ini Anda punya alat yang siap dipakai dan sudah membuka satu sesi Lead yang melaporkan keadaan proyek.

## Yang perlu disiapkan

| Kebutuhan | Kegunaan |
|---|---|
| Akun GitHub yang diberi akses ke repo ini | mengambil dan mengirim kode |
| Akun Claude berbayar (langganan, atau akun Claude Console) | menjalankan agen |
| Git | menyimpan riwayat perubahan |
| VS Code | tempat membuka folder proyek dan sesi agen |
| Alat khusus aplikasi ini (bahasa, database) | ada di [Kenali proyek ini](proyek.md) |

Akses repo diberikan oleh pemilik repo. Jangan memakai akun GitHub atau akun Claude milik orang lain.

## Langkah 1: pasang alat

1. Pasang **Git** dari <https://git-scm.com/downloads>. Di Windows, Git for Windows juga menyediakan Git Bash, yang dipakai agen untuk
   menjalankan perintah.
2. Pasang **VS Code** dari <https://code.visualstudio.com>.
3. Di VS Code, buka panel Extensions, cari **Claude Code** buatan Anthropic, lalu klik Install.
4. Buka panel Claude Code di VS Code dan masuk dengan akun Claude Anda.

Lebih suka terminal? Panduan resminya ada di <https://code.claude.com/docs/en/setup>. Alur kerja di panduan ini sama saja.

Bila Git baru pertama kali dipakai di komputer ini, isi identitas Anda. Nama dan email ini tercatat di setiap perubahan:

```powershell
git config --global user.name "Nama Anda"
git config --global user.email "email-anda@contoh.com"
```

## Langkah 2: ambil kode

Pilih satu folder untuk menyimpan proyek, misalnya `D:\repo`. Alamat repo ada di [Kenali proyek ini](proyek.md).

```powershell
cd D:\repo
git clone <alamat repo>
```

Hasilnya satu folder baru, misalnya `D:\repo\inventaris`. Folder ini disebut **folder utama**. Beri ruang di sebelahnya, karena nanti
muncul folder lain seperti `D:\repo\inventaris-h012` untuk tiap pekerjaan.

## Langkah 3: jalankan aplikasinya

Ikuti bagian "Menjalankan di laptop" di [Kenali proyek ini](proyek.md). Pastikan aplikasi terbuka di laptop Anda sebelum mulai mengubah
apa pun. Bila macet di sini, Anda tahu masalahnya ada di pemasangan, bukan di pekerjaan baru.

## Langkah 4: buka sesi pertama

1. Di VS Code, pilih **File → Open Folder**, lalu buka folder utama.
2. Buka percakapan baru di panel Claude Code.
3. Pilih model tingkat tinggi. Pilihan untuk proyek ini tertulis di `docs/PROJECT.md` bagian 2.
4. Tempel prompt ini. Ganti alamat foldernya dengan folder utama Anda:

```text
Peran: Lead (sesi baru)

Folder utama: D:\repo\inventaris. Semua baca, tulis, dan perintah dilakukan di sana, walau sesi ini terbuka di folder lain.
Baca AGENTS.md dan docs/LEAD.md di folder itu, lalu ikuti LEAD.md §1: mulai dari "Serah terima sesi Lead" di docs/INDEX.md
(nomor sesi ini ada di judulnya). Awali jawaban pertama dengan "Saya Lead #(nomor itu) (nama proyek)".
Pemicu: status
```

Pemicu `status` aman untuk latihan: Lead hanya membaca catatan lalu merangkum apa yang sedang dikerjakan, apa yang tertahan, dan keputusan
apa yang ditunggu dari Anda. Jawabannya diawali nomor sesi, misalnya "Saya Lead #4 Inventaris".

Agen bisa meminta izin sebelum menjalankan perintah. Baca perintahnya dulu. Bila tidak paham, tanyakan artinya sebelum mengizinkan.

## Sudah siap bila

- [ ] Aplikasi berjalan di laptop Anda.
- [ ] Lead menjawab dengan ringkasan keadaan proyek.
- [ ] Anda tahu folder utama Anda ada di mana.

Lanjut ke [2. Gambaran alur](02-gambaran-alur.md).
