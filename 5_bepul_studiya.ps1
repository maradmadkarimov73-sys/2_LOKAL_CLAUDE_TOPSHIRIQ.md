# Bepul studiya: o'zbekcha mavzu -> inglizcha YouTube paketi (FreeLLMAPI orqali)
# Ishga tushirish: o'ng tugma -> "Run with PowerShell". Avval FreeLLMAPI ochiq bo'lsin.
param([string]$Topic, [int]$Minutes = 8, [string]$Url, [string]$OutDir, [switch]$NoPause)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

function Finish([int]$code) {
  if (-not $NoPause) { Read-Host "Yopish uchun Enter bosing" | Out-Null }
  exit $code
}
function Say($text, $color = "Gray") { Write-Host $text -ForegroundColor $color }

# 1. FreeLLMAPI'ni topish (Windows dasturi: 31415, Docker: 3001)
if ($Url) { $bases = @($Url) } else { $bases = "http://127.0.0.1:31415", "http://127.0.0.1:3001" }
function Test-Gateway($base, $k) {
  try {
    Invoke-WebRequest -Uri "$base/v1/models" -Headers @{ Authorization = "Bearer $k" } -UseBasicParsing -TimeoutSec 15 | Out-Null
    return 200
  } catch {
    if ($_.Exception.Response) { return [int]$_.Exception.Response.StatusCode }
    return 0
  }
}
$base = $null
foreach ($b in $bases) { if ((Test-Gateway $b "tekshiruv") -ne 0) { $base = $b; break } }
if (-not $base) {
  Say "FreeLLMAPI topilmadi. Dasturni oching va qayta urinib ko'ring." Red
  Finish 1
}

# 2. Umumiy kalit (bir marta so'raladi)
$key = $env:FREELLMAPI_API_KEY
if (-not $key) { $key = [Environment]::GetEnvironmentVariable("FREELLMAPI_API_KEY", "User") }
$isNew = $false
if (-not $key) {
  $secure = Read-Host "FreeLLMAPI umumiy kalitini qo'ying (freellmapi-...)" -AsSecureString
  $key = (New-Object Net.NetworkCredential("", $secure)).Password.Trim()
  $isNew = $true
}
$status = Test-Gateway $base $key
if ($status -ne 200) {
  Say "Kalit qabul qilinmadi (kod: $status). FreeLLMAPI'dagi umumiy kalitni tekshiring." Red
  if ($status -eq 401 -or $status -eq 403) { [Environment]::SetEnvironmentVariable("FREELLMAPI_API_KEY", $null, "User") }
  Finish 1
}
if ($isNew) { [Environment]::SetEnvironmentVariable("FREELLMAPI_API_KEY", $key, "User") }

if (-not $Topic) { $Topic = Read-Host "Mavzuni o'zbekcha yozing" }
if (-not $Topic.Trim()) { Say "Mavzu bo'sh." Red; Finish 1 }

# 3. AI'ga so'rov. Ro'yxatdagi birinchi model ishlamasa, keyingisi.
function Ask([string[]]$models, [string]$system, [string]$user) {
  foreach ($m in $models) {
    $json = @{
      model = $m; max_tokens = 8000
      messages = @(@{ role = "system"; content = $system }, @{ role = "user"; content = $user })
    } | ConvertTo-Json -Depth 5
    try {
      $r = Invoke-WebRequest -Method Post -Uri "$base/v1/chat/completions" -Headers @{ Authorization = "Bearer $key" } `
        -ContentType "application/json; charset=utf-8" -Body ([Text.Encoding]::UTF8.GetBytes($json)) -UseBasicParsing -TimeoutSec 300
      $text = ([Text.Encoding]::UTF8.GetString($r.RawContentStream.ToArray()) | ConvertFrom-Json).choices[0].message.content
      if ($text -and $text.Trim()) {
        Say "   model: $m  $($r.Headers['X-Routed-Via'])" DarkGray
        return $text.Trim()
      }
      Say "   $m bo'sh javob berdi" Yellow
    } catch { Say "   $m ishlamadi: $($_.Exception.Message)" Yellow }
  }
  Say "Hech bir model javob bermadi. Limit tugagan bo'lishi mumkin, keyinroq urinib ko'ring." Red
  Finish 1
}

$rules = "You write YouTube documentaries for a US audience in natural American English. Never invent facts, quotes, dates or numbers. Mark every claim you are not sure about with [VERIFY]. Output only what is asked, with no preamble."
$words = $Minutes * 145

Say "1/6 Mavzu tushunilmoqda..." Cyan
$brief = Ask @("auto:smart", "auto") $rules "The topic below is written in Uzbek. Turn it into a precise English video brief: topic, angle, central question, what the viewer gains. Max 120 words.`n`n$Topic"
Write-Host "`n$brief`n"
if (-not $NoPause) {
  $fix = Read-Host "To'g'ri tushundimi? Enter = ha, yoki tuzatishni o'zbekcha yozing"
  if ($fix.Trim()) { $brief = Ask @("auto:smart", "auto") $rules "Revise this brief using the correction, which is written in Uzbek.`n`nBRIEF:`n$brief`n`nCORRECTION:`n$fix" }
}
Say "2/6 Sarlavhalar (bir nechta model birga)..." Cyan
$titles = Ask @("fusion", "auto:smart", "auto") $rules "Write 10 YouTube titles under 60 characters for this brief, best first. Honest curiosity, no clickbait lies. After the list, give 3 thumbnail ideas, each with at most 4 words of text.`n`n$brief"
Say "3/6 Ssenariy..." Cyan
$draft = Ask @("auto:smart", "auto") $rules "Write the full narration script, about $words words. Open with a concrete moment in the first 2 sentences, raise one central question, renew curiosity about every 60 seconds, pay it off at the end. Narration only.`n`n$brief"
Say "4/6 Tanqid (bir nechta model birga)..." Cyan
$notes = Ask @("fusion", "auto:smart", "auto") "You are a strict documentary editor. Be specific and brief." "List the 8 most important problems in this script: weak hook, slow parts, repetition, doubtful facts, AI-sounding phrases. Quote the line and give the fix.`n`n$draft"
Say "5/6 Qayta yozish..." Cyan
$final = Ask @("auto:smart", "auto") $rules "Rewrite the script applying the editor notes. Keep about $words words and keep every [VERIFY] mark that is still needed. Narration only.`n`nSCRIPT:`n$draft`n`nNOTES:`n$notes"
Say "6/6 Tavsif va o'zbekcha izoh..." Cyan
$meta = Ask @("auto:fast", "auto") $rules "Write a YouTube description (120 words) and 15 comma-separated tags for this script.`n`n$final"
$uz = Ask @("auto:smart", "auto") "You write simple, correct Uzbek in Latin script." "Summarize this script in Uzbek in 6 short sentences. Then list in Uzbek every claim marked [VERIFY].`n`n$final"

# 4. Saqlash
if (-not $OutDir) { $OutDir = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "BepulStudiya" }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$file = Join-Path $OutDir ("video_{0:yyyy-MM-dd_HH-mm-ss}.md" -f (Get-Date))
$doc = "# O'zbekcha izoh`n`n$uz`n`n# Brief`n`n$brief`n`n# Titles and thumbnails`n`n$titles`n`n# Script`n`n$final`n`n# Description and tags`n`n$meta`n`n# Editor notes`n`n$notes`n"
[IO.File]::WriteAllText($file, $doc, (New-Object Text.UTF8Encoding($true)))
Say "Tayyor: $file" Green
Finish 0
