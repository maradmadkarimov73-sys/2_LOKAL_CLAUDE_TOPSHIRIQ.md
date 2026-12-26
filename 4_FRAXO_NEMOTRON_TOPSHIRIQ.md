# Fraxo stansiyasiga Nemotron'ni ulash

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
6. Oxirida bitta haqiqiy so'rov bilan sinab, natijani ko'rsat.
