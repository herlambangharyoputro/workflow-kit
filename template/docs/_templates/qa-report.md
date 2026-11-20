---
handoff: H000
peran: qa
model: <model yang benar-benar mengerjakan, mis. claude-sonnet / deepseek-…>
putaran: 1
status: selesai           # selesai | sebagian
verdict: GAGAL            # LULUS | GAGAL
branch: <branch>
commit_diuji: <hash>
tests: "<n> lulus / <n> gagal (<database>)"
---

# H000 — Laporan QA

## Putaran 1 — YYYY-MM-DD (commit <hash>)

### Ringkasan
<!-- ≤ 5 baris: verdict dan alasan utamanya. -->

### Kriteria
| Kriteria | Hasil | Bukti |
|---|---|---|
| K1 | LULUS / GAGAL | |

### Matriks peran × aksi
<!-- Kolom = peran aplikasi di docs/PROJECT.md §5, dengan urutan yang sama. -->
| Aksi | <peran 1> | <peran 2> | <peran 3> | … |
|---|---|---|---|---|
| | | | | |

### Data & metrik
<!-- Aplikasi data: validasi skema (lulus/gagal, jumlah baris), metrik vs baseline, sampel manual, uji ulang. Hapus bila tidak relevan. -->
| Metrik | Baseline | Sekarang | Selisih | Status |
|---|---|---|---|---|
| | | | | |

### Responsif
| Halaman | 360 | 768 | 1280 | Catatan |
|---|---|---|---|---|
| | ✅ | ✅ | ✅ | |

### Bug
| # | Severity | Judul | Langkah reproduksi | Diharapkan vs terjadi | Peran / lebar | Lampiran |
|---|---|---|---|---|---|---|
| B1 | kritis / tinggi / sedang / rendah | | | | | `qa-reports/H000/…` |

### Regresi
-

### Di luar lingkup
-

### Bukti yang disimpan
<!-- Bila LULUS: daftar file di publications/_bukti/H000/. -->
-

### Lanjutan untuk sesi berikutnya
<!-- Hanya bila status: sebagian — apa yang sudah diuji, yang belum, langkah pertama sesi baru. -->

<!-- Putaran ulang: tambahkan "## Putaran 2 — …" dengan judul bagian yang sama. -->
