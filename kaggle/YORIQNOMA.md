# Kaggle'da harakatli klip yasash — yo'riqnoma

## 1. Rasmlarni yuklash (bir marta)
1. Sahna rasmlarini (PNG/JPG) bitta papkaga to'plang. Birinchi sinov uchun 2–3 ta rasm yetadi.
2. Ixtiyoriy: shu papkaga `prompts.csv` faylini qo'shing (har sahna uchun alohida harakat matni):
   ```
   file,motion
   scene_001.png,fire flickering, woman slowly stirring a pot, steam rising
   scene_002.png,boy looks up and smiles, snow falling outside the tent door
   ```
   Agar bu fayl bo'lmasa, umumiy harakat ishlatiladi (olov, qor, yengil nafas).
3. kaggle.com → chapda **Datasets** → **+ New Dataset** → rasmlarni sudrab tashlang → nomi: `scenes` → **Create**.

## 2. Notebook'ni ochish
1. **Code** → **+ New Notebook** → **File → Import Notebook** → `hearth_frost_wan_i2v.ipynb` faylini tanlang.
2. O'ng panel → **Session options**: **Accelerator = GPU T4 x2**, **Internet = On**.
3. O'ng panel → **+ Add Input** → **Your Datasets** → `scenes`.

## 3. Sinov
1. 2-katakda `LIMIT = 1` qiling.
2. **Run All**. Model birinchi marta 10–15 daqiqa yuklanadi.
3. Natija: o'ng panel → **Output** → `clips/` ichida. Menga natijani va har klipga ketgan soniyani yuboring.

## 4. Hammasini yasash
- `LIMIT = None` qiling va **Save Version → Save & Run All (Commit)** ni bosing: brauzerni yopsangiz ham ishlayveradi (bitta sessiya 12 soatgacha).
- Tugagach **Output** dan `clips.zip` ni yuklab oling.

## Sozlash
| Muammo | Yechim |
|---|---|
| Juda sekin | `STEPS = 20` |
| Sifat past | `HEIGHT, WIDTH = 704, 1280`, `STEPS = 40` |
| "CUDA out of memory" | `NUM_FRAMES = 49` |
| Qora yoki buzuq video | Xato matnini Claude'ga yuboring (float16 muammosi bo'lishi mumkin) |
