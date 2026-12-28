<#
  Siapkan folder salinan (git worktree) untuk satu item kerja. Dev, QA, dan semua putaran item itu memakai folder yang sama.

    .\scripts\workflow\new-worktree.ps1 H027 [-Branch h027-layout-360]

  Branch diambil dari frontmatter `branch:` dev handoff H027 (checkout ini, main, atau origin/main) bila tidak diberikan.
  Folder: ..\<nama-folder-utama>-h027, juga bila dijalankan dari worktree lain. Berkas di .worktree-copy disalin dari folder utama.
  Folder sudah ada? Tidak dibuat ulang; skrip hanya menampilkan keterangannya.
#>
param(
  [Parameter(Mandatory, Position = 0)][string]$Id,
  [Parameter(Position = 1)][string]$Branch = ''
)
$ErrorActionPreference = 'Continue'
function Gagal([string]$m) { Write-Host "GAGAL: $m" -ForegroundColor Red; exit 1 }
$Id = $Id.ToUpper()
if ($Id -notmatch '^H?(\d{3})$') { Gagal "id tidak valid: $Id (contoh: H027)" }
$Nnn = $Matches[1]; $Id = "H$Nnn"
$Root = git rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) { Gagal 'jalankan dari dalam repo proyek.' }
$Common = (git rev-parse --path-format=absolute --git-common-dir).Trim()
$Utama = (Split-Path -Parent $Common).Replace('/', '\')
$Wt = Join-Path (Split-Path -Parent $Utama) ((Split-Path -Leaf $Utama) + "-h$Nnn")

# Awalan DB QA: dari docs\PROJECT.md (qa_<proyek>_h<nnn>); bila belum ada, dari nama folder utama.
function AwalanDb {
  $pj = Join-Path $Utama 'docs\PROJECT.md'
  if (Test-Path $pj) {
    $m = Select-String -Path $pj -Pattern '(qa_[a-z0-9_]+_)h<nnn>' -CaseSensitive | Select-Object -First 1
    if ($m) { return $m.Matches[0].Groups[1].Value }
  }
  return 'qa_' + [regex]::Replace((Split-Path -Leaf $Utama).ToLower(), '[^a-z0-9]+', '_') + '_'
}
function Info {
  Write-Host ''
  Write-Host "Folder kerja : $Wt"
  Write-Host "Branch       : $(git -C $Wt branch --show-current)"
  Write-Host "DB QA        : $(AwalanDb)h$Nnn   (port 8$Nnn; sudah dipakai proses lain -> +100). Yang berlaku: docs\PROJECT.md bagian 4."
  Write-Host 'Tulis path folder kerja di atas apa adanya di prompt Developer/QA (docs\LEAD.md bagian 6).'
  Write-Host "Setelah item ditutup, dari folder utama: scripts\workflow\close-worktree.ps1 $Id"
}

git -C $Utama fetch -q origin
if ($LASTEXITCODE -ne 0) { Gagal 'git fetch origin gagal.' }
if (-not $Branch) {
  $isi = $null
  $handoff = Get-ChildItem (Join-Path $Root 'docs\dev-handoff') -Filter "${Id}_*.md" -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($handoff) { $isi = [System.IO.File]::ReadAllLines($handoff.FullName) } else {
    foreach ($ref in 'main', 'origin/main') {
      $p = @(git -C $Utama ls-tree --name-only $ref docs/dev-handoff/ 2>$null) | Where-Object { $_ -like "*/${Id}_*" } | Select-Object -First 1
      if ($p) { $isi = @(git -C $Utama show "${ref}:$p"); break }
    }
  }
  if (-not $isi) { Gagal "dev handoff $Id tidak ditemukan; sebutkan -Branch." }
  $baris = $isi | Where-Object { $_ -match '^branch:\s*[^\s#<]' } | Select-Object -First 1
  if (-not $baris) { Gagal "frontmatter branch: di dev handoff $Id kosong; sebutkan -Branch." }
  $Branch = [regex]::Match($baris, '^branch:\s*([^\s#]+)').Groups[1].Value
}

if (Test-Path $Wt) {
  $cw = if (Test-Path (Join-Path $Wt '.git')) { git -C $Wt rev-parse --path-format=absolute --git-common-dir } else { '' }
  if ($cw -ne $Common) { Gagal "folder $Wt sudah ada tetapi bukan worktree repo ini; periksa isinya lalu pindahkan/hapus." }
  $cur = git -C $Wt branch --show-current
  if ($cur -ne $Branch) { Gagal "folder $Wt sudah ada di branch '$cur', bukan '$Branch'." }
  Write-Host 'Folder sudah ada; tidak dibuat ulang.'; Info; exit 0
}
if ((git -C $Utama branch --show-current) -eq $Branch) {
  Gagal "branch $Branch sedang dipakai folder utama $Utama. Commit pekerjaan di sana, kembalikan ke main (git switch main), lalu ulangi."
}

git -C $Utama worktree prune
git -C $Utama show-ref -q --verify "refs/heads/$Branch"; $adaLokal = $LASTEXITCODE -eq 0
git -C $Utama show-ref -q --verify "refs/remotes/origin/$Branch"; $adaOrigin = $LASTEXITCODE -eq 0
if ($adaLokal) {
  # Branch lokal dipakai apa adanya (commit yang belum di-push tidak ditimpa), lalu dimajukan bila hanya tertinggal.
  git -C $Utama worktree add $Wt $Branch
} elseif ($adaOrigin) {
  git -C $Utama worktree add -b $Branch $Wt "origin/$Branch"
} else {
  Write-Host "Branch $Branch belum ada di origin; dibuat dari origin/main."
  git -C $Utama worktree add --no-track -b $Branch $Wt origin/main
}
if ($LASTEXITCODE -ne 0) { Gagal 'git worktree add gagal.' }
if ($adaLokal -and $adaOrigin) {
  git -C $Wt merge -q --ff-only "origin/$Branch"
  if ($LASTEXITCODE -ne 0) { Write-Host "PERINGATAN: branch lokal $Branch dan origin/$Branch berbeda arah; gabungkan sebelum bekerja." }
}

$daftar = Join-Path $Utama '.worktree-copy'
if (Test-Path $daftar) {
  foreach ($brs in Get-Content $daftar) {
    $p = $brs.Trim(); if (-not $p -or $p.StartsWith('#')) { continue }
    $src = Join-Path $Utama $p; $dst = Join-Path $Wt $p
    if ((Test-Path $src) -and -not (Test-Path $dst)) {
      if ((Get-Item $src -Force).PSIsContainer) {
        robocopy $src $dst /E /SJ /SL /R:1 /W:1 /NFL /NDL /NJH /NJS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { Gagal "robocopy gagal menyalin $p" }
      } else {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
        Copy-Item $src $dst -ErrorAction Stop
      }
      Write-Host "  salin: $p"
    }
  }
}
Info
Write-Host "Push pertama : git push -u origin $Branch"
exit 0
