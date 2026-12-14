# TikTok Fashion Affiliate — AI Motion Control Pipeline

Proyek ini menyediakan struktur kerja, kumpulan prompt terstruktur, dan skrip otomatisasi Python + FFmpeg untuk memproduksi konten **TikTok Fashion Affiliate** secara konsisten menggunakan teknologi **AI Motion Control** (transfer gerakan dari video referensi ke foto model fashion).

---

## 1. Struktur Folder Proyek

```text
tiktok-fashion-motion-control/
├── 01_foto_model/           # Foto model dasar & hasil AI virtual try-on (rasio 9:16)
├── 02_video_referensi/      # Video referensi gerakan/dance/pose TikTok tanpa watermark
├── 03_ai_motion_control/    # Output mentah hasil render dari Kling AI / PixVerse / Luma
├── 04_final_edits/          # Video siap upload (1080x1920, teks hook, CTA, audio, metadata)
├── assets/
│   ├── audio/               # Backsound / audio tren (.mp3, .wav, .m4a)
│   ├── logos/               # Logo brand / watermark toko (.png transparan)
│   └── overlays/            # Stiker keranjang kuning, badge diskon, frame (.png)
├── data/
│   ├── products_template.csv          # Katalog pelacakan produk affiliate
│   └── daily_30_days_checklist.csv    # Tracker target konsistensi 30 hari
├── prompts/
│   ├── 01_foto_model_outfit.md        # Prompt AI Image Generator (Tahap 1)
│   ├── 02_motion_control_video.md     # Prompt AI Video Motion Control (Tahap 2)
│   ├── 03_copywriting_caption.md      # Template Hook, CTA, Caption & Hashtag (Tahap 3)
│   └── 04_editing_capcut.md           # Panduan timeline editing 10-12 detik (Tahap 4)
├── scripts/
│   ├── file_namer.py                  # Generator nama file sistematis & tracker katalog
│   ├── download_tiktok_ref.py         # Pengunduh video referensi TikTok tanpa watermark
│   ├── generate_copy.py               # Generator variasi hook, CTA, & caption siap pakai
│   └── ffmpeg_editor.py               # Editor otomatis FFmpeg (9:16, teks, audio, metadata)
├── README.md
└── requirements.txt
```

---

## 2. Pipeline Produksi (End-to-End)

```text
[0. Katalog & Naming] ──▶ [1. Foto Model] ──▶ [2. Driving Video] ──▶ [3. AI Motion Control] ──▶ [4. Editing FFmpeg/CapCut] ──▶ [5. Upload & Tracking]
```

1. **Siapkan Data & Penamaan Sistematis**
   - Pilih 5–10 produk terlaris dari TikTok Shop / Shopee Affiliate.
   - Catat di `data/products_template.csv` lalu buat nama file standar menggunakan `scripts/file_namer.py` (contoh: `20261214_PRD001_DressFloralKorea_BIO12_v1`).
2. **Tahap 1 — Buat Foto Model & Outfit (`01_foto_model/`)**
   - Gunakan prompt di `prompts/01_foto_model_outfit.md` pada Midjourney, Flux, atau generator gambar AI.
   - Pastikan rasio **9:16**, pencahayaan natural, dan seluruh outfit terlihat jelas dari kepala hingga kaki.
3. **Tahap 2 — Kumpulkan Video Referensi Gerakan (`02_video_referensi/`)**
   - Kumpulkan 5 video pose/spin/transisi outfit yang sedang tren di TikTok.
   - Unduh tanpa watermark menggunakan `scripts/download_tiktok_ref.py`.
4. **Tahap 3 — Render AI Motion Control (`03_ai_motion_control/`)**
   - Unggah foto dari `01_foto_model/` + video gerakan dari `02_video_referensi/` ke **Kling AI**, **PixVerse**, atau **Luma Dream Machine**.
   - Gunakan prompt di `prompts/02_motion_control_video.md`.
5. **Tahap 4 — Editing, Teks Overlay, Audio & Metadata (`04_final_edits/`)**
   - **Otomatis via FFmpeg**: jalankan `scripts/ffmpeg_editor.py` untuk memotong/mengatur durasi 10–12 detik, melakukan zoom halus, menambahkan 3 segmen teks (Hook 0–3s, Detail 3–7s, CTA 7–10s), mencampur audio dari `assets/audio/`, menambahkan watermark `assets/logos/`, dan menulis metadata video.
   - **Manual via CapCut**: ikuti panduan timeline di `prompts/04_editing_capcut.md` untuk efek transisi dan sound TikTok native.
6. **Tahap 5 — Copywriting & Upload Konsisten**
   - Hasilkan variasi hook & caption dari `scripts/generate_copy.py` atau `prompts/03_copywriting_caption.md`.
   - Upload 2–3 video per hari dengan tautan Keranjang Kuning / Link di Bio.

---

## 3. Rekomendasi Tools AI

| Tahap | Tool Rekomendasi | Keunggulan & Tips Penggunaan |
| :--- | :--- | :--- |
| **Image Generator** | **Flux.1 (Pro/Dev)**, **Midjourney v6+**, **Ideogram** | Gunakan rasio `--ar 9:16`, jaga konsistensi wajah/ruangan dengan *seed* atau *character reference* (`--cref`). |
| **AI Motion Control** | **Kling AI** (Motion Brush / Motion Control) | Sangat akurat menjaga detail wajah, lipatan kain, dan gerakan memutar (*spinning*) tanpa distorsi parah. |
| **AI Motion Control** | **PixVerse** (Motion / Image-to-Video) | Render cepat, cocok untuk variasi pose kasual dan gerakan kamera ringan. |
| **AI Motion Control** | **Luma Dream Machine** | Halus untuk transisi sinematik dan fisika kain alami. |
| **Video Editing** | **CapCut** & **FFmpeg (`scripts/ffmpeg_editor.py`)** | FFmpeg ideal untuk batch processing cepat & konsisten; CapCut ideal untuk menambahkan sound trending langsung dari library TikTok. |

---

## 4. Panduan Eksekusi Langkah demi Langkah

### A. Persiapan Lingkungan (Sekali Saja)
```bash
# Pastikan Python 3.10+ dan FFmpeg terpasang
python3 --version
ffmpeg -version

# (Opsional) Pasang yt-dlp & pillow untuk unduhan TikTok dan utilitas gambar
pip install -r requirements.txt
```

### B. Generate Nama File Sistematis
```bash
python3 scripts/file_namer.py \
  --code PRD001 \
  --name "Dress Floral Korea" \
  --bio 12 \
  --price 85000 \
  --stage all
```
Skrip ini akan mencetak standar nama file untuk setiap folder (`01_` s.d. `04_`) dan dapat mencatatnya ke `data/products_template.csv` dengan flag `--save`.

### C. Unduh Video Referensi TikTok Tanpa Watermark
```bash
python3 scripts/download_tiktok_ref.py \
  "https://www.tiktok.com/@username/video/1234567890" \
  --output-name ref_spin_pose_01
```
Video akan tersimpan rapi di `02_video_referensi/ref_spin_pose_01.mp4`.

### D. Generate Hook, CTA & Caption TikTok
```bash
python3 scripts/generate_copy.py \
  --product "Dress Floral Korea" \
  --price "Rp85.000" \
  --bio 12 \
  --benefit "Bahannya jatuh, adem & gak nerawang"
```

### E. Render Final Edit dengan FFmpeg
```bash
python3 scripts/ffmpeg_editor.py \
  --input 03_ai_motion_control/20261214_PRD001_DressFloralKorea_BIO12_raw.mp4 \
  --output 04_final_edits/20261214_PRD001_DressFloralKorea_BIO12_final.mp4 \
  --hook "Outfit Aesthetic Cuma 80rb-an" \
  --mid "Bahannya jatuh, adem & gak nerawang" \
  --cta "Klik Keranjang Kuning / Link Bio No. 12" \
  --audio assets/audio/trending_audio.mp3 \
  --title "Dress Floral Korea Rp85rb - Link Bio No. 12"
```
> **Tips**: Anda dapat menjalankan `python3 scripts/ffmpeg_editor.py --batch` atau memanggilnya dalam loop untuk memproses banyak video sekaligus.

---

## 5. Checklist Konten Harian — Target Konsistensi 30 Hari

Target: **2–3 video per hari** (total 60–90 video dalam 30 hari) dengan rotasi produk, gerakan referensi, dan variasi hook agar tidak dianggap duplikat oleh algoritma. Versi spreadsheet tersedia di `data/daily_30_days_checklist.csv`.

| Minggu | Fokus Utama | Target Harian | Aktivitas Kunci |
| :--- | :--- | :--- | :--- |
| **Minggu 1 (Hari 1–7)** | Pondasi & Validasi Format | 2 video/hari (14 video) | Pilih 5 baju terlaris, buat 5 foto model konsisten, kumpulkan 5 video referensi pose/spin, uji 3 tipe hook berbeda. |
| **Minggu 2 (Hari 8–14)** | Skalasi Variasi Hook & Audio | 2–3 video/hari (18 video) | Gunakan foto produk pemenang Minggu 1 dengan video referensi gerakan baru; uji sound viral speed-up vs remix. |
| **Minggu 3 (Hari 15–21)** | Ekspansi Katalog & Batching | 3 video/hari (21 video) | Tambah 5 baju baru (total 10 SKU), jalankan batch render Kling/PixVerse & FFmpeg setiap 2 hari sekali. |
| **Minggu 4 (Hari 22–30)** | Optimasi Konversi & Scaling | 3 video/hari (27 video) | Fokus 70% slot upload pada produk dengan CTR & komisi tertinggi, perkuat CTA urgensi diskon & link bio. |

### Checklist Harian (Ulangi Setiap Hari)
- [ ] **Pagi (Slot 1 — 11:30 WIB)**: Upload 1 video Hook Masalah/Harga (`"Dress di bawah 100k..."`) + cek tautan Keranjang Kuning.
- [ ] **Sore (Slot 2 — 16:30 WIB)**: Upload 1 video Hook Estetik/Spill (`"Nemu dress se-aesthetic ini..."`) + balas 5 komentar pertama untuk memancing interaksi.
- [ ] **Malam (Slot 3 — 19:30 WIB)**: Upload 1 video Hook Solusi/Acara (`"Outfit kondangan/hangout anti gagal..."`) + catat views, CTR keranjang kuning, dan order harian.
- [ ] **Persiapan Besok**: Siapkan minimal 3 file di `04_final_edits/` sebelum tidur agar jadwal upload tidak pernah terlewat.

---

## 6. Aplikasi Android APK (`mobile_app/` & `releases/`)

Proyek ini juga dilengkapi aplikasi Android **Motion Fashion Studio** (Flutter Material 3) yang telah dikompilasi menjadi APK siap pasang:

- **File APK Siap Install**: `releases/MotionFashionStudio-v1.0.0.apk` (atau `mobile_app/build/app/outputs/flutter-apk/app-release.apk`)
- **Kode Sumber Flutter**: `mobile_app/`

### Fitur Utama APK
1. **Tab Produk**: Kelola katalog SKU affiliate (kode, harga, no. bio, status pipeline) lengkap dengan generator penamaan file sistematis sekali tap salin.
2. **Tab Prompt AI**: Generator otomatis Prompt Tahap 1 (AI Image Generator) & Tahap 2 (Motion Control) dengan preset model/ruangan serta tombol pintas ke Kling AI, PixVerse, Luma, dan CapCut.
3. **Tab Copy & 9:16**: Generator 5 Hook, teks tengah, CTA, dan caption TikTok + pratinjau *Safe Zone* timeline 9:16 interaktif (`0.0s–10.0s`) + perintah FFmpeg siap salin.
4. **Tab 30 Hari & Ref**: Pengunduh video referensi TikTok tanpa watermark langsung ke folder `Downloads/MotionControlRefs/` via Android `DownloadManager` serta tracker checklist harian 30 hari yang tersimpan lokal di perangkat.

### Build Ulang APK dari Kode Sumber
```bash
cd mobile_app
flutter analyze
flutter test
flutter build apk --release
```

