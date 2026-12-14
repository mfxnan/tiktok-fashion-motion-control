# Tahap 2: Prompt AI Motion Control (Video Generator)

Gunakan prompt ini di **Kling AI**, **PixVerse**, atau **Luma Dream Machine** saat menggunakan fitur *Motion Control / Image-to-Video with Video Reference*.

## Input yang Diunggah
- **Reference Image**: Foto model dari folder `01_foto_model/`
- **Reference Video (Motion)**: Video gerakan/pose/dance TikTok dari folder `02_video_referensi/`

## Prompt Utama

```text
Animate the woman from the reference image to accurately perform the exact movement, natural poses, spinning, and gestures of the person in the reference video. Keep her facial features, age, body proportions, hair, clothing ([GANTI DESKRIPSI BAJU SAMA DENGAN TAHAP 1, misal: exact lavender floral dress with puff sleeves]), and pink room background completely consistent.

The movement must be smooth, realistic, natural, and well-synchronized with the reference video, showing off the details and flow of the dress as she spins and poses in front of the camera. Vertical 9:16 aspect ratio, 24fps, high fidelity video, realistic human physics.
```

## Checklist Kualitas Render (`03_ai_motion_control/`)
- [ ] Wajah model tetap konsisten dan tidak berubah bentuk saat menoleh/berputar.
- [ ] Motif, warna, dan potongan baju tetap akurat sesuai produk affiliate.
- [ ] Tidak ada distorsi jari/tangan atau efek kain meleleh (*morphing*).
- [ ] Durasi cukup untuk diedit menjadi 10–12 detik (atau gabungkan 2 klip gerakan jika referensi berdurasi 5 detik).
