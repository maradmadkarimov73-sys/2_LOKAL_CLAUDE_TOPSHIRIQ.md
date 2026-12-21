# Hearth & Frost - Pinokio tayyorgarlik tekshiruvi
# Ishga tushirish: faylni o'ng tugma bilan bosing -> "Run with PowerShell"
$ErrorActionPreference = "SilentlyContinue"
$out = "$env:USERPROFILE\Desktop\pinokio_hisobot.txt"
$r = @()
$r += "=== KOMPYUTER HISOBOTI ($(Get-Date)) ==="
$os = Get-CimInstance Win32_OperatingSystem
$r += "Windows: $($os.Caption) $($os.Version)"
$r += "RAM: {0:N1} GB" -f ($os.TotalVisibleMemorySize/1MB)
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$r += "CPU: $($cpu.Name)"
$r += ""
$r += "--- VIDEOKARTALAR ---"
Get-CimInstance Win32_VideoController | ForEach-Object { $r += "GPU: $($_.Name) | Driver: $($_.DriverVersion)" }
$smi = Get-Command nvidia-smi
if ($smi) {
  $r += "nvidia-smi:"
  $r += (& nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv)
} else {
  $r += "nvidia-smi topilmadi (NVIDIA yo'q yoki drayver o'rnatilmagan)"
}
$r += ""
$r += "--- DISKLAR (bo'sh joy) ---"
Get-PSDrive -PSProvider FileSystem | ForEach-Object {
  if ($_.Free) { $r += "{0}: bo'sh {1:N0} GB / jami {2:N0} GB" -f $_.Name, ($_.Free/1GB), (($_.Free+$_.Used)/1GB) }
}
$r += ""
$r += "--- PINOKIO ---"
$paths = @("C:\pinokio", "$env:USERPROFILE\pinokio", "$env:LOCALAPPDATA\Programs\Pinokio")
foreach ($p in $paths) { if (Test-Path $p) { $r += "Topildi: $p" } }
if (Test-Path "C:\pinokio\api") { $r += "O'rnatilgan ilovalar:"; Get-ChildItem "C:\pinokio\api" -Directory | ForEach-Object { $r += "  - $($_.Name)" } }
$r += ""
$r += "--- CLAUDE ---"
$cl = Get-Command claude
if ($cl) { $r += "Claude Code: $(& claude --version)" } else { $r += "Claude Code CLI topilmadi" }

# Loyiha papkalari
$proj = "$env:USERPROFILE\Videos\HearthAndFrost"
"scenes_png","clips_raw","clips_final","voice","music","refs_characters","renders" | ForEach-Object {
  New-Item -ItemType Directory -Force -Path "$proj\$_" | Out-Null
}
$r += ""
$r += "Loyiha papkasi yaratildi: $proj"

$r | Out-File -Encoding utf8 $out
$r | ForEach-Object { Write-Host $_ }
Write-Host ""
Write-Host "Hisobot saqlandi: $out  -> shu faylni Claude'ga yuboring." -ForegroundColor Green
Read-Host "Yopish uchun Enter bosing"
