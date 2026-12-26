# Bepul AI rejasi: FreeLLMAPI + OpenCode + Pinokio

| Dastur | Vazifasi | Kuchi | Zaifligi |
|---|---|---|---|
| FreeLLMAPI | Bepul kalitlarni bitta manzilga yig'adi | Limit tugasa boshqa modelga o'tadi, `fusion` da modellar birga ishlaydi | Kechga borib kuchli modellar limiti tugaydi |
| OpenCode | Papkada kod va fayllar bilan ishlaydi | Kichik dastur, sayt, skript | Murakkab ishda Claude Code'dan zaifroq |
| Pinokio | AI'larni kompyuterning o'zida ishlatadi | Rasm, video, ovoz: kunlik limitsiz | Videokartaga bog'liq |

## 1-bosqich. Kalitlar
- [ ] NVIDIA: build.nvidia.com
- [ ] Gemini: aistudio.google.com
- [ ] OpenRouter: openrouter.ai
- [ ] FreeLLMAPI -> Keys sahifasida uchalasini qo'shing
- [ ] Shu yerdagi umumiy kalitni (`freellmapi-...`) nusxalang

## 2-bosqich. Matn studiyasi
- [ ] `5_bepul_studiya.ps1` -> o'ng tugma -> Run with PowerShell
- [ ] Umumiy kalitni qo'ying (bir marta), mavzuni o'zbekcha yozing
- [ ] Natija: Hujjatlar\BepulStudiya. [VERIFY] belgilangan faktlarni tekshiring

## 3-bosqich. OpenCode
- [ ] Node.js bo'lmasa: nodejs.org dan LTS versiya
- [ ] Terminalda: `npx freellmapi setup-opencode --url http://127.0.0.1:31415`
- [ ] OpenCode'ni qayta ochib, bo'sh papkada sinang

## 4-bosqich. Pinokio
- [ ] `1_tekshirish.ps1` ni ishga tushiring (videokarta va xotirani aniqlaydi)
- [ ] 12 GB+: ComfyUI (rasm, video) va FramePack
- [ ] 6-11 GB: Wan2GP (low VRAM) va FramePack
- [ ] 6 GB dan kam: video uchun Kaggle (`kaggle/YORIQNOMA.md`)

## 5-bosqich. Fraxo
- [ ] `4_FRAXO_NEMOTRON_TOPSHIRIQ.md` matnini `fraxo` papkasidagi Claude Code'ga yuboring

## Kundalik tartib
1. Studiya skripti: mavzudan ssenariygacha
2. Claude: yakuniy tahrir va fakt tekshiruvi
3. Pinokio yoki Kaggle: rasm va harakat
4. Gemini TTS: ovoz
5. Yig'ish

## Qoidalar
- Bepul tariflar shaxsiy sinov uchun. Fraxo mijozlarga ochilsa, pullik API kerak.
- Kalit, parol va shaxsiy ma'lumotni promptga yozmang.
- Har xizmatda bitta akkaunt.
