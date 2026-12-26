# Fraxo stansiyasiga Nemotron'ni ulash

> **Eskirgan (2026-12-26).** Fraxo dvigateli kompyuterda emas, bulutda ishlashi aniqlandi. Bu faylni unga yubormang. Kompyuterdagi FreeLLMAPI'ni tekshirish uchun `7_freellmapi_tekshir.ps1` ni ishlating.

Avval `3_nemotron_ulash.ps1` ni ishga tushirib, kalitni saqlang. Keyin kompyuterdagi Claude Code'da `fraxo` papkasini ochib, quyidagini yuboring.

---

Fraxo stansiyasiga NVIDIA Nemotron'ni qo'shimcha AI provayder qilib ula. Javoblarni sodda o'zbek tilida ber.

1. Avval kodni o'rgan: hozir AI qayerda chaqiriladi, sozlamalar qayerda turadi. Mavjud uslubga mos qil.
2. Ulanish (OpenAI bilan mos API):
   - Manzil: `https://integrate.api.nvidia.com/v1`
   - Kalit: `NVIDIA_API_KEY` muhit o'zgaruvchisi. Kalitni kodga, logga, gitga yoki brauzer tomoniga yozma; so'rov faqat server tomondan ketsin.
   - Asosiy model: `nvidia/nemotron-3-ultra-550b-a55b`
   - Tez model: `nvidia/nemotron-3.5-lightning-30b-a3b`
   - Rasm tushunadigan model: `nvidia/nemotron-3.5-super-vl-120b-a12b`
3. Fikrlash rejimi: so'rovda `"chat_template_kwargs": {"enable_thinking": true}` yoki `false`. Fikrlash tokenlari ham `max_tokens` ichiga kiradi, shuning uchun yoqilganda limitni katta qo'y.
4. Xatolar: 429 da kutib qayta urin; 410 (model olib tashlangan) va 404 da `GET /v1/models` dan yangi nomni topishni ayt. Model nomlari sozlamada tursin.
5. Mavjud AI'larni o'chirma. Nemotron tanlanadigan qo'shimcha variant bo'lsin.
6. Til tartibi: men o'zbekcha yozaman, tayyor kontent inglizcha chiqadi (AQSh auditoriyasi).
   - Nemotron'ning rasmiy tillari orasida o'zbekcha yo'q. Fraxo'da o'zbekchani yaxshi biladigan AI bo'lsa, u avval mening matnimni aniq inglizcha topshiriqqa aylantirsin. Bo'lmasa, matnni to'g'ridan-to'g'ri Nemotron'ga yubor.
   - Ishni boshlashdan oldin tushunilgan topshiriqni menga ko'rsat, xato bo'lsa tuzatay.
   - Nemotron'ga tizim ko'rsatmasi: "The user may write in Uzbek. Always write the final content in natural American English. Never invent facts; mark anything uncertain with [VERIFY]."
   - Natija ikki qismda chiqsin: inglizcha tayyor kontent va qisqa o'zbekcha izoh. Izohni ham imkon bo'lsa o'zbekchani biladigan AI yozsin.
7. Nemotron'ga beriladigan vazifalar (Fraxo'da borlariga ula, yo'g'ini qo'shishdan oldin mendan so'ra):
   - Ultra, fikrlash yoqilgan: video g'oyalari, ssenariy, ssenariy tanqidi, uzun matn tahlili.
   - Lightning, fikrlash o'chirilgan: sarlavha variantlari, tavsif, teglar, qisqartirish.
   - Super VL: muqova (thumbnail) va skrinshot tahlili.
8. Oxirida bitta haqiqiy sinov: o'zbekcha mavzu ber, inglizcha sarlavha va kirish qismi chiqsin. Natijani ko'rsat.

## FreeLLMAPI o'rnatilgan bo'lsa

Fraxo shu kompyuterda ishlasa, asosiy ulanish FreeLLMAPI bo'lsin, NVIDIA'ga to'g'ridan-to'g'ri ulanish zaxira bo'lib qolsin:

- Manzil: `http://127.0.0.1:31415/v1`
- Kalit: `FREELLMAPI_API_KEY` muhit o'zgaruvchisi
- Modellar: `auto:smart` (ssenariy), `auto:fast` (sarlavha, teglar), `fusion` (tanqid va muhim ishlar: bir nechta model birga)
- Javobdagi `X-Routed-Via` sarlavhasini ko'rsat, qaysi model javob bergani bilinsin.
- Fraxo boshqa serverda ishlasa, bu manzil ishlamaydi. Unda faqat to'g'ridan-to'g'ri ulanishdan foydalan.
