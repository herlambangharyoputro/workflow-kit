#!/usr/bin/env bash
# Siapkan folder salinan (git worktree) untuk satu item kerja. Dev, QA, dan semua putaran item itu memakai folder yang sama.
#
#   scripts/workflow/new-worktree.sh H027 [branch]
#
# Branch diambil dari frontmatter `branch:` dev handoff H027 (checkout ini, main, atau origin/main) bila tidak diberikan.
# Folder: ../<nama-folder-utama>-h027, juga bila dijalankan dari worktree lain. Berkas di .worktree-copy disalin dari folder utama.
# Folder sudah ada? Tidak dibuat ulang; skrip hanya menampilkan keterangannya.
set -euo pipefail

ID="$(echo "${1:-}" | tr '[:lower:]' '[:upper:]')"; BRANCH="${2:-}"
[[ "$ID" =~ ^H?[0-9]{3}$ ]] || { sed -n '2,8p' "$0" >&2; exit 1; }
ID="H${ID#H}"; NNN="${ID#H}"
gagal() { echo "GAGAL: $*" >&2; exit 1; }
ROOT="$(git rev-parse --show-toplevel)"
UTAMA="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
WT="$(dirname "$UTAMA")/$(basename "$UTAMA")-h$NNN"
tampil() { if command -v cygpath >/dev/null 2>&1; then cygpath -w "$1"; else echo "$1"; fi; }

# Awalan DB QA: dari docs/PROJECT.md (qa_<proyek>_h<nnn>); bila belum ada, dari nama folder utama.
awalan_db() {
  local a; a="$(grep -ohE 'qa_[a-z0-9_]+_h<nnn>' "$UTAMA/docs/PROJECT.md" 2>/dev/null | head -1 | sed 's/h<nnn>$//' || true)"
  [ -n "$a" ] || a="qa_$(basename "$UTAMA" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9][^a-z0-9]*/_/g')_"
  echo "$a"
}
info() {
  echo
  echo "Folder kerja : $(tampil "$WT")"
  echo "Branch       : $(git -C "$WT" branch --show-current)"
  echo "DB QA        : $(awalan_db)h$NNN   (port 8$NNN; sudah dipakai proses lain -> +100). Yang berlaku: docs/PROJECT.md bagian 4."
  echo "Tulis path folder kerja di atas apa adanya di prompt Developer/QA (docs/LEAD.md bagian 6)."
  echo "Setelah item ditutup, dari folder utama: scripts/workflow/close-worktree.sh $ID"
}

git -C "$UTAMA" fetch -q origin
if [ -z "$BRANCH" ]; then
  HANDOFF="$(ls "$ROOT"/docs/dev-handoff/${ID}_*.md 2>/dev/null | head -1 || true)"; ISI=""
  if [ -n "$HANDOFF" ]; then ISI="$(cat "$HANDOFF")"; else
    for ref in main origin/main; do
      p="$(git -C "$UTAMA" ls-tree --name-only "$ref" docs/dev-handoff/ 2>/dev/null | grep "/${ID}_" | head -1 || true)"
      if [ -n "$p" ]; then ISI="$(git -C "$UTAMA" show "$ref:$p")"; break; fi
    done
  fi
  [ -n "$ISI" ] || gagal "dev handoff $ID tidak ditemukan; sebutkan branch: $0 $ID <branch>"
  BRANCH="$(sed -n 's/^branch:[[:space:]]*\([^[:space:]#]*\).*/\1/p' <<< "$ISI" | head -1)"
  { [ -n "$BRANCH" ] && [ "${BRANCH#<}" = "$BRANCH" ]; } || gagal "frontmatter branch: di dev handoff $ID kosong; sebutkan branch secara eksplisit."
fi

if [ -e "$WT" ]; then
  # Folder biasa di dalam repo lain pun punya toplevel, jadi bandingkan git-common-dir dan keberadaan .git.
  { [ -e "$WT/.git" ] && [ "$(git -C "$WT" rev-parse --path-format=absolute --git-common-dir)" = "$(git -C "$UTAMA" rev-parse --path-format=absolute --git-common-dir)" ]; } \
    || gagal "folder $(tampil "$WT") sudah ada tetapi bukan worktree repo ini; periksa isinya lalu pindahkan/hapus."
  cur="$(git -C "$WT" branch --show-current)"
  [ "$cur" = "$BRANCH" ] || gagal "folder $(tampil "$WT") sudah ada di branch '$cur', bukan '$BRANCH'."
  echo "Folder sudah ada; tidak dibuat ulang."; info; exit 0
fi
[ "$(git -C "$UTAMA" branch --show-current)" != "$BRANCH" ] \
  || gagal "branch $BRANCH sedang dipakai folder utama $(tampil "$UTAMA"). Commit pekerjaan di sana, kembalikan ke main (git switch main), lalu ulangi."

git -C "$UTAMA" worktree prune
if git -C "$UTAMA" show-ref -q --verify "refs/heads/$BRANCH"; then
  # Branch lokal dipakai apa adanya (commit yang belum di-push tidak ditimpa), lalu dimajukan bila hanya tertinggal.
  git -C "$UTAMA" worktree add "$WT" "$BRANCH"
  if git -C "$UTAMA" show-ref -q --verify "refs/remotes/origin/$BRANCH"; then
    git -C "$WT" merge -q --ff-only "origin/$BRANCH" || echo "PERINGATAN: branch lokal $BRANCH dan origin/$BRANCH berbeda arah; gabungkan sebelum bekerja."
  fi
elif git -C "$UTAMA" show-ref -q --verify "refs/remotes/origin/$BRANCH"; then
  git -C "$UTAMA" worktree add -b "$BRANCH" "$WT" "origin/$BRANCH"
else
  echo "Branch $BRANCH belum ada di origin; dibuat dari origin/main."
  git -C "$UTAMA" worktree add --no-track -b "$BRANCH" "$WT" origin/main
fi

if [ -f "$UTAMA/.worktree-copy" ]; then
  while IFS= read -r p; do
    p="${p%$'\r'}"
    if [ -e "$UTAMA/$p" ] && [ ! -e "$WT/$p" ]; then
      mkdir -p "$(dirname "$WT/$p")"; cp -a "$UTAMA/$p" "$WT/$p"; echo "  salin: $p"
    fi
  done < <(grep -v '^[[:space:]]*\(#\|$\)' "$UTAMA/.worktree-copy" || true)
fi
info
echo "Push pertama : git push -u origin $BRANCH"
