# NVIDIA Nemotron API kalitini tekshirish va saqlash
# Ishga tushirish: o'ng tugma -> "Run with PowerShell"
# Kalit faqat shu kompyuterda (NVIDIA_API_KEY) saqlanadi va faqat NVIDIA'ga yuboriladi.
param([string]$BaseUrl = "https://integrate.api.nvidia.com/v1", [switch]$NoPause)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$models = "nvidia/nemotron-3-ultra-550b-a55b", "nvidia/nemotron-3.5-super-vl-120b-a12b", "nvidia/nemotron-3.5-lightning-30b-a3b"

function Finish([int]$code) {
  if (-not $NoPause) { Read-Host "Yopish uchun Enter bosing" | Out-Null }
  exit $code
}

$secure = Read-Host "NVIDIA API kalitini qo'ying (nvapi-...)" -AsSecureString
$key = (New-Object Net.NetworkCredential("", $secure)).Password.Trim()
if (-not $key.StartsWith("nvapi-")) {
  Write-Host "Kalit 'nvapi-' bilan boshlanishi kerak. Hech narsa saqlanmadi." -ForegroundColor Red
  Finish 1
}

$ok = 0
foreach ($m in $models) {
  $body = @{
    model = $m
    messages = @(@{ role = "user"; content = "Reply with one word: ready" })
    max_tokens = 200
    chat_template_kwargs = @{ enable_thinking = $false }
  } | ConvertTo-Json -Depth 5
  try {
    $r = Invoke-RestMethod -Method Post -Uri "$BaseUrl/chat/completions" -Headers @{ Authorization = "Bearer $key" } -ContentType "application/json" -Body $body -TimeoutSec 120
    Write-Host "[ISHLADI] $m -> $($r.choices[0].message.content)" -ForegroundColor Green
    $ok++
  } catch {
    $msg = $_.Exception.Message
    $status = 0
    if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
    $why = switch ($status) {
      401 { "kalit noto'g'ri" }
      403 { "kalitga ruxsat yo'q" }
      404 { "model topilmadi" }
      410 { "model olib tashlangan" }
      429 { "limit tugadi, 1 daqiqa kuting" }
      default { $msg }
    }
    Write-Host "[XATO $status] $m : $why" -ForegroundColor Yellow
  }
}

if ($ok -eq 0) {
  Write-Host "Birorta model javob bermadi. Kalit saqlanmadi." -ForegroundColor Red
  Finish 1
}
[Environment]::SetEnvironmentVariable("NVIDIA_API_KEY", $key, "User")
Write-Host "Tayyor: $ok ta model ishladi. Kalit NVIDIA_API_KEY nomi bilan saqlandi." -ForegroundColor Green
Write-Host "Fraxo dasturini va terminalni yopib, qayta oching."
Finish 0
