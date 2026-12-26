# FreeLLMAPI'da nima ulangan, nima ulanmagan: tekshiradi, hech narsani o'zgartirmaydi.
# Ishga tushirish: o'ng tugma -> "Run with PowerShell". Avval FreeLLMAPI ochiq bo'lsin.
param([string]$Url, [string]$OutFile, [switch]$NoPause)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$lines = New-Object System.Collections.ArrayList
function Say($text, $color = "Gray") { Write-Host $text -ForegroundColor $color; [void]$lines.Add([string]$text) }
function Finish([int]$code) {
  if (-not $OutFile) { $script:OutFile = Join-Path ([Environment]::GetFolderPath("Desktop")) "freellmapi_hisobot.txt" }
  try { [IO.File]::WriteAllLines($OutFile, [string[]]$lines); Write-Host "Hisobot: $OutFile (ichida kalit yo'q)" } catch { Write-Host "Hisobot saqlanmadi." }
  if (-not $NoPause) { Read-Host "Yopish uchun Enter bosing" | Out-Null }
  exit $code
}
$script:code = 0
function Get-Json($path) {
  try {
    $r = Invoke-WebRequest -Uri "$base$path" -Headers @{ Authorization = "Bearer $key" } -UseBasicParsing -TimeoutSec 20
    $script:code = 200
    return ($r.Content | ConvertFrom-Json)
  } catch {
    $script:code = 0
    if ($_.Exception.Response) { $script:code = [int]$_.Exception.Response.StatusCode }
    return $null
  }
}

# 1. Dastur ochiqmi (Windows: 31415, Docker: 3001)
if ($Url) { $bases = @($Url) } else { $bases = "http://127.0.0.1:31415", "http://127.0.0.1:3001" }
$key = "tekshiruv"; $found = $null
foreach ($b in $bases) { $base = $b; [void](Get-Json "/v1/models"); if ($script:code -ne 0) { $found = $b; break } }
if (-not $found) { Say "[YO'Q] FreeLLMAPI topilmadi. Dasturni oching va qayta yurgizing." Red; Finish 1 }
$base = $found
Say "[OK] FreeLLMAPI ishlayapti: $base" Green

# 2. Umumiy kalit
$key = $env:FREELLMAPI_API_KEY
if (-not $key) { $key = [Environment]::GetEnvironmentVariable("FREELLMAPI_API_KEY", "User") }
if (-not $key) {
  $secure = Read-Host "FreeLLMAPI umumiy kalitini qo'ying (freellmapi-...)" -AsSecureString
  $key = (New-Object Net.NetworkCredential("", $secure)).Password.Trim()
}
$ready = Get-Json "/v1/models?execution_status=ready"
if ($script:code -ne 200) { Say "[YO'Q] Umumiy kalit qabul qilinmadi (kod: $($script:code))." Red; Finish 1 }
Say "[OK] Umumiy kalit to'g'ri" Green

# 3. Qaysi xizmatlar tayyor, qaysi biriga kalit kerak
function Names($data) {
  @($data.data | Where-Object { $_.id -and $_.id -notmatch '^(auto|fusion)' } | Group-Object { if ($_.owned_by) { $_.owned_by } else { "noma'lum" } } | Sort-Object Count -Descending)
}
$r = @(Names $ready)
$n = @(Names (Get-Json "/v1/models?execution_status=needsKey"))
$x = @(Names (Get-Json "/v1/models?execution_status=exhausted"))
Say ""
Say "TAYYOR xizmatlar: $($r.Count)" Green
foreach ($g in $r) { Say "  $($g.Name): $($g.Count) model" }
Say "KALIT KERAK: $($n.Count)" Yellow
foreach ($g in $n) { Say "  $($g.Name): $($g.Count) model" }
if ($x.Count) { Say "BUGUNGI LIMITI TUGAGAN: $($x.Count)" Yellow; foreach ($g in $x) { Say "  $($g.Name)" } }

# 4. Bitta haqiqiy savol
Say ""
$body = '{"model":"auto","max_tokens":300,"messages":[{"role":"user","content":"Reply with one word: OK"}]}'
try {
  $a = Invoke-WebRequest -Method Post -Uri "$base/v1/chat/completions" -Headers @{ Authorization = "Bearer $key" } -ContentType "application/json" -Body $body -UseBasicParsing -TimeoutSec 60
  $via = $a.Headers["X-Routed-Via"]
  Say "[OK] Haqiqiy savolga javob keldi. Javob bergan model: $via" Green
} catch {
  $m = $_.Exception.Message
  Say "[YO'Q] Haqiqiy savolga javob kelmadi: $m" Red
  Finish 1
}
if ($r.Count -lt 3) { Say "Maslahat: kamida 3 ta xizmat tayyor bo'lsin, biri tugasa boshqasi ishlaydi." Yellow }
Finish 0
