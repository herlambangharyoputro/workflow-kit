#!/usr/bin/env bash
# Hapus folder salinan (git worktree) dan branch lokal satu item yang sudah ditutup. Dijalankan Lead dari folder utama.
#
#   scripts/workflow/close-worktree.sh H027 [--cek] [--buang-data]
#
# Hanya menghapus bila SEMUA terpenuhi: dev handoff `closed` di main, commit folder sudah ada di main, dan tidak ada perubahan
# yang belum di-commit. --cek: periksa saja, tidak menghapus. --buang-data: berkas ter-ignore >= 1 MB yang hanya ada di folder
# itu (mis. hasil pipeline) boleh ikut hilang; tanpa opsi ini skrip berhenti dan menampilkan daftarnya.
# Database QA dan branch di origin tidak disentuh.
set -euo pipefail

ID="$(echo "${1:-}" | tr '[:lower:]' '[:upper:]')"; [ $# -eq 0 ] || shift
[[ "$ID" =~ ^H?[0-9]{3}$ ]] || { sed -n '2,9p' "$0" >&2; exit 1; }
ID="H${ID#H}"; NNN="${ID#H}"; CEK=0; BUANG=0
while [ $# -gt 0 ]; do
  case "$1" in --cek) CEK=1 ;; --buang-data) BUANG=1 ;; *) echo "Argumen tidak dikenal: $1" >&2; exit 1 ;; esac; shift
done
gagal() { echo "GAGAL: $*" >&2; exit 1; }
COMMON="$(git rev-parse --path-format=absolute --git-common-dir)"; UTAMA="$(dirname "$COMMON")"
WT="$(dirname "$UTAMA")/$(basename "$UTAMA")-h$NNN"
SINI="$(git rev-parse --show-toplevel)"
tampil() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }
g() { git -C "$UTAMA" "$@"; }
di_main() { g merge-base --is-ancestor "$1" main 2>/dev/null || g merge-base --is-ancestor "$1" origin/main 2>/dev/null; }

case "$(basename "$SINI")" in *-h"$NNN") gagal "jalankan dari folder utama $(tampil "$UTAMA"), bukan dari folder yang akan dihapus." ;; esac
g fetch -q origin 2>/dev/null || echo "PERINGATAN: git fetch gagal; memakai data origin terakhir."

# 1. Handoff closed di main (bukan di checkout sekarang, yang bisa sedang di branch lain).
STATUS=""; BRANCH=""
for ref in main origin/main; do
  p="$(g ls-tree --name-only "$ref" docs/dev-handoff/ 2>/dev/null | grep "/${ID}_" | head -1 || true)"
  [ -n "$p" ] || continue
  isi="$(g show "$ref:$p")"
  STATUS="$(sed -n 's/^status:[[:space:]]*\([a-z-]*\).*/\1/p' <<< "$isi" | head -1)"
  BRANCH="$(sed -n 's/^branch:[[:space:]]*\([^[:space:]#]*\).*/\1/p' <<< "$isi" | head -1)"
  [ "$STATUS" != closed ] || break
done
[ -n "$STATUS" ] || gagal "dev handoff $ID tidak ditemukan di main."
[ "$STATUS" = closed ] || gagal "$ID berstatus '$STATUS' di main, belum closed."

# 2. Folder
if [ -e "$WT" ]; then
  { [ -e "$WT/.git" ] && [ "$(git -C "$WT" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)" = "$COMMON" ]; } \
    || gagal "$(tampil "$WT") bukan worktree yang terdaftar (sisa penghapusan lama?). Periksa isinya, lalu hapus foldernya secara manual."
  di_main "$(git -C "$WT" rev-parse HEAD)" || gagal "commit terakhir di $(tampil "$WT") belum ada di main."
  kotor="$(git -C "$WT" status --porcelain)"
  [ -z "$kotor" ] || { echo "$kotor" | head -20 >&2; gagal "ada perubahan yang belum di-commit di $(tampil "$WT")."; }
  besar=""
  while IFS= read -r p; do
    p="${p%/}"; [ -n "$p" ] || continue
    case "$(basename "$p")" in vendor|node_modules|.venv|venv|__pycache__|.pytest_cache|.ruff_cache|.mypy_cache|.next|dist|build|qa_*|*.log) continue ;; esac
    if [ -f "$UTAMA/.worktree-copy" ] && tr -d '\r' < "$UTAMA/.worktree-copy" | sed 's#/$##' | grep -qxF -- "$p"; then continue; fi
    kb="$(du -sk "$WT/$p" 2>/dev/null | cut -f1)"
    [ "${kb:-0}" -lt 1024 ] || besar+="  $p ($((kb/1024)) MB)"$'\n'
  done < <(git -C "$WT" -c core.quotepath=off ls-files --others --ignored --exclude-standard --directory)
  if [ -n "$besar" ]; then
    echo "Berkas ter-ignore yang hanya ada di folder ini:"; printf '%s' "$besar"
    [ "$BUANG" = 1 ] || gagal "pindahkan yang masih perlu ke folder utama, lalu ulangi dengan --buang-data."
  fi
fi

# 3. Branch lokal
HAPUS_BRANCH=0
if [ -n "$BRANCH" ] && [ "$BRANCH" != main ] && g show-ref -q --verify "refs/heads/$BRANCH"; then
  di_main "refs/heads/$BRANCH" || gagal "branch lokal $BRANCH punya commit yang belum ada di main."
  if [ "$(g branch --show-current)" = "$BRANCH" ]; then echo "PERINGATAN: folder utama masih di branch $BRANCH; branch tidak dihapus (git switch main dulu)."
  else HAPUS_BRANCH=1; fi
fi
if [ "$CEK" = 1 ]; then
  [ -e "$WT" ] && echo "$ID: aman dihapus: $(tampil "$WT")" || echo "$ID: folder sudah tidak ada."
  [ "$HAPUS_BRANCH" = 0 ] || echo "$ID: branch lokal $BRANCH akan ikut dihapus."
  exit 0
fi

if [ -e "$WT" ]; then
  # Uji kunci: di Windows ganti nama gagal selama ada proses yang memakai folder, sehingga tidak ada penghapusan setengah jalan.
  if ! mv "$WT" "$WT.tutup" 2>/dev/null; then
    gagal "$(tampil "$WT") sedang dipakai (jendela editor, sesi agen, terminal, atau server QA). Tutup dulu, lalu ulangi. Daftar proses: close-worktree.ps1."
  fi
  mv "$WT.tutup" "$WT"
  # Lepas symlink/junction dulu supaya isi targetnya (di luar folder ini) tidak ikut terhapus.
  while IFS= read -r -d '' t; do rm -f "$t" 2>/dev/null || rmdir "$t"; done < <(find "$WT" -type l -print0)
  g worktree remove --force "$WT" || true
  [ ! -e "$WT" ] || gagal "sebagian isi $(tampil "$WT") tidak bisa dihapus; tutup proses yang memakainya lalu hapus sisanya."
  echo "Folder dihapus: $(tampil "$WT")"
fi
g worktree prune
if [ "$HAPUS_BRANCH" = 1 ]; then g branch -q -D "$BRANCH"; echo "Branch lokal dihapus: $BRANCH"; fi

AWALAN="$(grep -ohE 'qa_[a-z0-9_]+_h<nnn>' "$UTAMA/docs/PROJECT.md" 2>/dev/null | head -1 | sed 's/h<nnn>$//' || true)"
[ -n "$AWALAN" ] || AWALAN="qa_$(basename "$UTAMA" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9][^a-z0-9]*/_/g')_"
echo "Berikutnya: hapus DB QA ${AWALAN}h$NNN dan turunannya dengan perintah di docs/PROJECT.md bagian 4 (hanya milik proyek ini)."
