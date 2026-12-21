# Kompyuterdagi Claude Code uchun topshiriq

Bu matnni **kompyuteringizda ochilgan Claude Code**ga (Claude Desktop → Code, papka: `Videos\HearthAndFrost`) to'liq nusxalab yuboring.

---

Sen mening Windows kompyuterimda ishlayapsan. Pinokio (pinokio.computer) o'rnatilgan. Maqsad: YouTube kanalim "Hearth & Frost" (tarixiy omon qolish hujjatli filmlari, 2D "Storybook Firelight" uslubi, gouache, iliq olov va sovuq ko'k rang) uchun haqiqiy harakatli 2D animatsiya ishlab chiqarish quvurini sozlash. Javoblarni o'zbek tilida, 12 yoshli bola tushunadigan qilib ber.

Qadamlar (har qadamdan keyin menga qisqa hisobot ber, xato bo'lsa o'zing tuzat):

1. `Desktop\pinokio_hisobot.txt` ni o'qi. GPU nomi va VRAM'ni aniqla. Agar fayl yo'q bo'lsa, `nvidia-smi` va tizim ma'lumotlarini o'zing tekshir.
2. VRAM'ga qarab yo'l tanla:
   - NVIDIA ≥ 12 GB: Pinokio'da **ComfyUI** (Wan 2.2 I2V 14B fp8 yoki GGUF Q5) + **FramePack**.
   - NVIDIA 6–11 GB: **Wan2GP** (Wan 2.2 TI2V-5B / Wan 2.1 1.3B, profil "low VRAM") + **FramePack**.
   - NVIDIA < 6 GB, AMD/Intel yoki GPU yo'q: lokal video yasama; buning o'rniga Kaggle (bepul 2×T4) notebook'ini tayyorla, u Wan 2.1 I2V GGUF bilan `scenes_png` dan kliplar yasasin.
3. Pinokio ilovalarini o'rnatish: Pinokio GUI orqali o'rnatish kerak bo'lsa, menga aniq qaysi tugmani bosishimni ayt va kutib tur. Iloji bo'lsa `C:\pinokio\api` dagi skriptlar orqali o'zing qil.
4. Har bir ilovani bitta test rasm bilan sina: 4 soniyalik 480p klip, olov lipillashi va personaj sekin nafas olishi. Vaqtni va VRAM'ni o'lcha.
5. Ommaviy ishlov skripti yoz (`tools\batch_animate.py`): `scenes_png\*.png` va `prompts.csv` (fayl nomi, harakat matni) ni o'qib, har biridan 4–5 soniyalik klip yasab, `clips_raw\` ga saqlasin. To'xtab qolsa, qolgan joyidan davom etsin.
6. FFmpeg bilan yig'ish skripti yoz (`tools\assemble.py`): kliplar + `voice\narration.wav` + `music\` → 1080p 16:9, kesishmalar (crossfade) bilan, `renders\` ga.
7. Hammasini `README_UZ.md` da qisqa yo'riqnoma qilib yoz: "yangi video uchun qaysi tugmalarni bosish kerak".

Qoidalar: video 8–10 daqiqa. Hamma sahnani animatsiya qilish shart emas: 25–35 ta asosiy sahna harakatli, qolganlari sekin zoom. Ovoz: Gemini TTS "Orus". Yo'qotib bo'lmaydigan narsani (fayl o'chirish, tizim sozlamasi) qilishdan oldin mendan so'ra.
