# Tahap 1: Prompt Foto Model & Outfit (AI Image Generator)

Gunakan prompt ini pada AI Image Generator (Midjourney, Flux, Ideogram, atau generator gambar pilihan Anda) untuk menghasilkan foto model fashion yang konsisten dengan rasio vertikal **9:16**.

## Prompt Utama

```text
A photorealistic full-body portrait shot of a fashionable young Indonesian woman, 22 years old, natural warm complexion, smiling gently, natural makeup, ponytailed dark hair with subtle bangs, standing naturally inside a brightly lit modern aesthetic pastel pink room with a minimalist door, indoor lighting.

She is modeling a stylish [GANTI NAMA BAJU, CONTOH: lavender floral summer dress with puff sleeves and subtle ruffles / traditional modern purple batik dress with lace sleeves / light blue pastel blazer dress].

Full outfit visible from head to toe, realistic clothing fabric texture, natural drape, photorealistic studio quality, shot on smartphone camera style, soft ambient lighting, candid fashion lookbook style, high detail, 4k resolution, aspect ratio 9:16.
```

## Contoh Pengisian Produk Affiliate

1. **Dress Floral Korea**
   - Isi `[...]`: `lavender floral summer dress with puff sleeves and subtle ruffles`
2. **Blazer Dress Kantor / Hangout**
   - Isi `[...]`: `light blue pastel tailored blazer dress with gold buttons and belted waist`
3. **Batik Modern Kondangan**
   - Isi `[...]`: `traditional modern purple batik midi dress with delicate lace sleeves`

## Tips Konsistensi Model
- Gunakan parameter `--ar 9:16` (jika di Midjourney) atau atur dimensi `1080x1920` / `768x1344`.
- Simpan gambar hasil terbaik ke folder `01_foto_model/` menggunakan nama file standar dari `scripts/file_namer.py`.
- Pastikan tidak ada bagian tubuh atau ujung baju yang terpotong (*full-body head to toe*) agar AI Motion Control di tahap berikutnya dapat menganimasikan gerakan memutar tanpa artefak.
