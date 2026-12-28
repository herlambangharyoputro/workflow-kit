<#
  Hapus folder salinan (git worktree) dan branch lokal satu item yang sudah ditutup. Dijalankan Lead dari folder utama.

    .\scripts\workflow\close-worktree.ps1 H027 [-Cek] [-BuangData]

  Hanya menghapus bila SEMUA terpenuhi: dev handoff `closed` di main, commit folder sudah ada di main, dan tidak ada perubahan
  yang belum di-commit. -Cek: periksa saja, tidak menghapus. -BuangData: berkas ter-ignore >= 1 MB yang hanya ada di folder
  itu (mis. hasil pipeline) boleh ikut hilang; tanpa opsi ini skrip berhenti dan menampilkan daftarnya.
  Database QA dan branch di origin tidak disentuh.
#>
param(
  [Parameter(Mandatory, Position = 0)][string]$Id,
  [switch]$Cek,
  [switch]$BuangData
)
$ErrorActionPreference = 'Continue'
function Gagal([string]$m) { Write-Host "GAGAL: $m" -ForegroundColor Red; exit 1 }
$Id = $Id.ToUpper()
if ($Id -notmatch '^H?(\d{3})$') { Gagal "id tidak valid: $Id (contoh: H027)" }
$Nnn = $Matches[1]; $Id = "H$Nnn"
$Sini = git rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) { Gagal 'jalankan dari dalam repo proyek.' }
$Common = (git rev-parse --path-format=absolute --git-common-dir).Trim()
$Utama = (Split-Path -Parent $Common).Replace('/', '\')
$Wt = Join-Path (Split-Path -Parent $Utama) ((Split-Path -Leaf $Utama) + "-h$Nnn")
function DiMain([string]$c) {
  foreach ($r in 'main', 'origin/main') { git -C $Utama merge-base --is-ancestor $c $r 2>$null; if ($LASTEXITCODE -eq 0) { return $true } }
  return $false
}
if ((Split-Path -Leaf $Sini) -like "*-h$Nnn") { Gagal "jalankan dari folder utama $Utama, bukan dari folder yang akan dihapus." }
git -C $Utama fetch -q origin 2>$null
if ($LASTEXITCODE -ne 0) { Write-Host 'PERINGATAN: git fetch gagal; memakai data origin terakhir.' }

# 1. Handoff closed di main (bukan di checkout sekarang, yang bisa sedang di branch lain).
$status = ''; $Branch = ''
foreach ($ref in 'main', 'origin/main') {
  $p = @(git -C $Utama ls-tree --name-only $ref docs/dev-handoff/ 2>$null) | Where-Object { $_ -like "*/${Id}_*" } | Select-Object -First 1
  if (-not $p) { continue }
  $isi = @(git -C $Utama show "${ref}:$p")
  $s = $isi | Where-Object { $_ -match '^status:' } | Select-Object -First 1
  $b = $isi | Where-Object { $_ -match '^branch:' } | Select-Object -First 1
  $status = [regex]::Match([string]$s, '^status:\s*([a-z-]*)').Groups[1].Value
  $Branch = [regex]::Match([string]$b, '^branch:\s*([^\s#]*)').Groups[1].Value
  if ($status -eq 'closed') { break }
}
if (-not $status) { Gagal "dev handoff $Id tidak ditemukan di main." }
if ($status -ne 'closed') { Gagal "$Id berstatus '$status' di main, belum closed." }

# 2. Folder
$ada = Test-Path $Wt
if ($ada) {
  $cw = if (Test-Path (Join-Path $Wt '.git')) { git -C $Wt rev-parse --path-format=absolute --git-common-dir 2>$null } else { '' }
  if ($cw -ne $Common) { Gagal "$Wt bukan worktree yang terdaftar (sisa penghapusan lama?). Periksa isinya, lalu hapus foldernya secara manual." }
  if (-not (DiMain (git -C $Wt rev-parse HEAD))) { Gagal "commit terakhir di $Wt belum ada di main." }
  $kotor = @(git -C $Wt status --porcelain)
  if ($LASTEXITCODE -ne 0) { Gagal "git status gagal di $Wt." }
  if ($kotor.Count -gt 0) { $kotor | Select-Object -First 20 | ForEach-Object { Write-Host $_ }; Gagal "ada perubahan yang belum di-commit di $Wt." }
  $lewati = @('vendor', 'node_modules', '.venv', 'venv', '__pycache__', '.pytest_cache', '.ruff_cache', '.mypy_cache', '.next', 'dist', 'build')
  $salinan = @()
  $wc = Join-Path $Utama '.worktree-copy'
  if (Test-Path $wc) { $salinan = @(Get-Content $wc | ForEach-Object { $_.Trim().Replace('\', '/').TrimEnd('/') }) }
  $besar = @()
  foreach ($q in @(git -C $Wt -c core.quotepath=off ls-files --others --ignored --exclude-standard --directory)) {
    $r = $q.TrimEnd('/'); $n = ($r -split '/')[-1]
    if (-not $r -or $lewati -contains $n -or $n -like 'qa_*' -or $n -like '*.log' -or $salinan -contains $r) { continue }
    $jml = (Get-ChildItem -LiteralPath (Join-Path $Wt $r) -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
    if ($jml -ge 1MB) { $besar += "  $r ($([math]::Floor($jml / 1MB)) MB)" }
  }
  if ($besar.Count -gt 0) {
    Write-Host 'Berkas ter-ignore yang hanya ada di folder ini:'; $besar | ForEach-Object { Write-Host $_ }
    if (-not $BuangData) { Gagal 'pindahkan yang masih perlu ke folder utama, lalu ulangi dengan -BuangData.' }
  }
}

# 3. Branch lokal
$hapusBranch = $false
if ($Branch -and $Branch -ne 'main') {
  git -C $Utama show-ref -q --verify "refs/heads/$Branch"
  if ($LASTEXITCODE -eq 0) {
    if (-not (DiMain "refs/heads/$Branch")) { Gagal "branch lokal $Branch punya commit yang belum ada di main." }
    if ((git -C $Utama branch --show-current) -eq $Branch) { Write-Host "PERINGATAN: folder utama masih di branch $Branch; branch tidak dihapus (git switch main dulu)." }
    else { $hapusBranch = $true }
  }
}
if ($Cek) {
  if ($ada) { Write-Host "${Id}: aman dihapus: $Wt" } else { Write-Host "${Id}: folder sudah tidak ada." }
  if ($hapusBranch) { Write-Host "${Id}: branch lokal $Branch akan ikut dihapus." }
  exit 0
}

if ($ada) {
  # Uji kunci: ganti nama gagal selama ada proses yang memakai folder, sehingga tidak ada penghapusan setengah jalan.
  try { [System.IO.Directory]::Move($Wt, "$Wt.tutup") }
  catch {
    Write-Host "Proses yang menyebut folder ini:"
    Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
      Where-Object { $_.ProcessId -ne $PID -and $_.CommandLine -and $_.CommandLine -like "*$(Split-Path -Leaf $Wt)*" } |
      ForEach-Object { Write-Host "  PID $($_.ProcessId) $($_.Name)" }
    Gagal "$Wt sedang dipakai (jendela editor, sesi agen, terminal, atau server QA). Tutup dulu, lalu ulangi."
  }
  [System.IO.Directory]::Move("$Wt.tutup", $Wt)
  # Lepas symlink/junction dulu supaya isi targetnya (di luar folder ini) tidak ikut terhapus.
  $tumpuk = New-Object System.Collections.Stack; $tumpuk.Push($Wt)
  while ($tumpuk.Count -gt 0) {
    $d = $tumpuk.Pop()
    try { $anak = [System.IO.Directory]::GetDirectories($d) } catch { continue }
    foreach ($x in $anak) {
      if ([System.IO.File]::GetAttributes($x) -band [System.IO.FileAttributes]::ReparsePoint) { [System.IO.Directory]::Delete($x, $false) }
      else { $tumpuk.Push($x) }
    }
  }
  git -C $Utama worktree remove --force $Wt
  if (Test-Path $Wt) { Gagal "sebagian isi $Wt tidak bisa dihapus; tutup proses yang memakainya lalu hapus sisanya." }
  Write-Host "Folder dihapus: $Wt"
}
git -C $Utama worktree prune
if ($hapusBranch) { git -C $Utama branch -q -D $Branch; Write-Host "Branch lokal dihapus: $Branch" }

$awalan = ''
$pj = Join-Path $Utama 'docs\PROJECT.md'
if (Test-Path $pj) {
  $m = Select-String -Path $pj -Pattern '(qa_[a-z0-9_]+_)h<nnn>' -CaseSensitive | Select-Object -First 1
  if ($m) { $awalan = $m.Matches[0].Groups[1].Value }
}
if (-not $awalan) { $awalan = 'qa_' + [regex]::Replace((Split-Path -Leaf $Utama).ToLower(), '[^a-z0-9]+', '_') + '_' }
Write-Host "Berikutnya: hapus DB QA ${awalan}h$Nnn dan turunannya dengan perintah di docs\PROJECT.md bagian 4 (hanya milik proyek ini)."
exit 0
