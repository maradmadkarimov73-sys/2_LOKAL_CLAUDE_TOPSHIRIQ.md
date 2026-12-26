# FreeLLMAPI va OpenCode ma'lumotlarini bitta ZIP qilib bulut papkasiga (OneDrive / Google Drive) nusxalaydi.
# Kompyuterdan HECH NARSANI o'chirmaydi. ZIP ichida API kalitlaringiz bor: uni hech kimga yubormang.
param([string]$Dest, [switch]$NoPause)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
function Say($t, $c = "Gray") { Write-Host $t -ForegroundColor $c }
function Finish([int]$code) { if (-not $NoPause) { Read-Host "Yopish uchun Enter bosing" | Out-Null }; exit $code }

# 1. Dasturlar yopiq bo'lsin: ochiq bazaning nusxasi buzuq chiqishi mumkin
$run = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match '^(FreeLLMAPI|opencode)' } | Select-Object -ExpandProperty ProcessName -Unique)
if ($run.Count) {
  Say "Avval yoping: $($run -join ', '). FreeLLMAPI: soat yonidagi belgisi -> Quit. Keyin qayta yurgizing." Red
  Finish 1
}

# 2. Ma'lumot papkalari
$p = $env:USERPROFILE; $src = @()
function Add-Src($name, $path) { if ($path -and (Test-Path -LiteralPath $path -PathType Container)) { $script:src += [pscustomobject]@{ Name = $name; Path = (Get-Item -LiteralPath $path -Force).FullName } } }
Add-Src "FreeLLMAPI" (Join-Path $env:APPDATA "FreeLLMAPI")
$pk = Join-Path $env:LOCALAPPDATA "Packages"
if (Test-Path $pk) { Get-ChildItem $pk -Directory -Filter "*FreeLLMAPI*" | ForEach-Object { Add-Src "FreeLLMAPI-Store" (Join-Path $_.FullName "LocalCache/Roaming/FreeLLMAPI") } }
Add-Src "opencode-config" (Join-Path $p ".config/opencode")
Add-Src "opencode-data" (Join-Path $p ".local/share/opencode")
Add-Src "opencode-state" (Join-Path $p ".local/state/opencode")
Get-ChildItem $env:APPDATA -Directory -Filter "*opencode*" -ErrorAction SilentlyContinue | ForEach-Object { Add-Src ("opencode-app-" + $_.Name) $_.FullName }
if (-not $src.Count) { Say "FreeLLMAPI yoki OpenCode ma'lumoti topilmadi." Red; Finish 1 }

# 3. Bulut papkasi
if (-not $Dest) {
  foreach ($d in $env:OneDrive, $env:OneDriveConsumer) { if (-not $Dest -and $d -and (Test-Path $d)) { $Dest = $d } }
  if (-not $Dest) {
    foreach ($r in (Get-PSDrive -PSProvider FileSystem).Root) { foreach ($n in "My Drive", "Mening diskim") { $d = Join-Path $r $n; if (-not $Dest -and (Test-Path $d)) { $Dest = $d } } }
  }
}
$cloud = [bool]$Dest
if (-not $cloud) { $Dest = [Environment]::GetFolderPath("Desktop") }

# 4. ZIP: kesh va loglar olinmaydi
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$skip = '(^|[\\/])(Cache|Code Cache|GPUCache|DawnCache|DawnGraphiteCache|DawnWebGPUCache|ShaderCache|Crashpad|logs?|node_modules)[\\/]'
$zip = Join-Path $Dest ("bepul-ai-nusxa-" + (Get-Date -Format "yyyy-MM-dd-HHmmss") + ".zip")
$sums = @{}
function Get-Sum($stream) { $h = [Security.Cryptography.SHA256]::Create(); try { [BitConverter]::ToString($h.ComputeHash($stream)) } finally { $h.Dispose() } }
try {
  $z = [IO.Compression.ZipFile]::Open($zip, "Create")
  try {
    foreach ($s in $src) {
      $n = 0; $size = 0
      foreach ($f in (Get-ChildItem -LiteralPath $s.Path -Recurse -File -Force)) {
        $rel = $f.FullName.Substring($s.Path.Length).TrimStart('\', '/')
        if ($rel -match $skip) { continue }
        $entry = ($s.Name + "/" + $rel) -replace '\\', '/'
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($z, $f.FullName, $entry)
        $st = [IO.File]::OpenRead($f.FullName); try { $sums[$entry] = Get-Sum $st } finally { $st.Dispose() }
        $n++; $size += $f.Length
      }
      Say ("  {0}: {1} fayl, {2:N1} MB" -f $s.Name, $n, ($size / 1MB))
    }
  } finally { $z.Dispose() }
  # 5. Tekshiruv: ZIP ichidagi har bir fayl asli bilan bir xilmi
  $bad = 0; $z = [IO.Compression.ZipFile]::OpenRead($zip)
  try {
    if ($z.Entries.Count -ne $sums.Count) { $bad++ }
    foreach ($e in $z.Entries) { $st = $e.Open(); try { if ((Get-Sum $st) -ne $sums[$e.FullName]) { $bad++ } } finally { $st.Dispose() } }
  } finally { $z.Dispose() }
  if ($bad) { throw "$bad ta fayl asliga mos kelmadi" }
} catch {
  $m = $_.Exception.Message
  Say "[YO'Q] Nusxa chiqmadi: $m" Red
  if (Test-Path $zip) { Remove-Item $zip -Force }
  Finish 1
}
Say "[OK] Nusxa tayyor va tekshirildi: $zip" Green
if ($cloud) { Say "Bulutga yuklanib bo'lishini kuting (fayl yonida yashil belgi chiqadi)." }
else { Say "Bulut papkasi topilmadi. Bu ZIP faylni drive.google.com ga o'zingiz yuklang." Yellow }
Say "Ichida API kalitlar bor: faylni hech kimga yubormang." Yellow
Finish 0
