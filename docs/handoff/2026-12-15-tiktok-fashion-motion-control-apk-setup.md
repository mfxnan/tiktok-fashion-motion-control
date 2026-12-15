# Handoff Konteks — TikTok Fashion Motion Control Pipeline & Motion Fashion Studio APK

- **Tanggal Handoff:** 2026-12-15
- **Repository GitHub:** `https://github.com/mfxnan/tiktok-fashion-motion-control`
- **Branch Utama:** `main`
- **Release Aktif:** `v1.0.0` (`https://github.com/mfxnan/tiktok-fashion-motion-control/releases/tag/v1.0.0`)

---

## 1. Tujuan & Konteks Awal

Proyek ini dibangun untuk menyediakan sistem produksi konten **TikTok Fashion Affiliate** semi-otomatis berbasis teknologi **AI Motion Control** (transfer gerakan dari video referensi ke foto model fashion), beserta aplikasi Android pendampingnya:

1. **Struktur Workspace Terorganisir**: Folder produksi bertahap (`01_foto_model/`, `02_video_referensi/`, `03_ai_motion_control/`, `04_final_edits/`, `assets/`) serta panduan `README.md`, template prompt AI Tahap 1–4, katalog produk affiliate, dan target konsistensi harian 30 hari.
2. **Otomatisasi CLI (Python + FFmpeg)**: Penamaan file sistematis & pelacakan SKU CSV, pengunduh video referensi TikTok tanpa watermark, generator variasi hook/CTA/caption, serta editor video FFmpeg otomatis format vertikal `1080x1920` (9:16).
3. **Aplikasi Android (APK)**: Aplikasi **Motion Fashion Studio** berbasis Flutter agar seluruh katalog, generator prompt, pratinjau *Safe Zone* 9:16, tracker 30 hari, dan pengunduh referensi TikTok dapat dipakai langsung dari ponsel Android.
4. **CI/CD & Publikasi GitHub**: Repo publik di GitHub beserta workflow GitHub Actions yang otomatis menguji, mengompilasi, dan melampirkan file `.apk` ke GitHub Releases.

---

## 2. Keputusan Teknis & Desain

- **Struktur Proyek Modular**: Seluruh pipeline dipusatkan dalam satu repo (`tiktok-fashion-motion-control/`) dengan folder bernomor urut (`01_` s.d. `04_`) dan `.gitkeep` agar struktur folder kosong tetap terlacak di Git.
- **Skrip Otomatisasi Python Standar + FFmpeg**:
  - `scripts/download_tiktok_ref.py` memakai `yt-dlp` sebagai metode utama dan fallback API TikWM menggunakan `urllib` standar Python sehingga tetap berjalan meski tanpa pustaka pihak ketiga tambahan.
  - `scripts/ffmpeg_editor.py` menormalisasi input ke `1080x1920` (`libx264`, `yuv420p`, `aac`, `+faststart`), mendukung `xfade` untuk multi-klip atau `tpad` untuk klip pendek, menambahkan 3 segmen `drawtext` pada zona aman UI TikTok, watermark PNG opsional, *color grading* pastel opsional, dan pencampuran BGM.
- **Aplikasi Android Flutter Tanpa Ketergantungan Pub Eksternal Berat**:
  - Dibangun dengan **Flutter 3.50.0 / Dart 3.14.0** dan paket `material_ui` (karena `package:flutter/material.dart` berstatus *deprecated* di Flutter 3.47+).
  - Untuk menghindari pembengkakan dependency plugin Android, fungsi native (direktori `filesDir` untuk persistensi JSON, `ACTION_SEND` share sheet, `ACTION_VIEW` peluncur AI web, dan Android `DownloadManager` ke `Downloads/MotionControlRefs/`) diimplementasikan langsung lewat `MethodChannel('com.fashionmotion/studio')` di `MainActivity.kt`.
- **Mirror Google Maven Central pada Gradle**:
  - Karena `repo.maven.apache.org` sempat mengembalikan `HTTP 429 Too Many Requests` di lingkungan cloud, `mobile_app/android/settings.gradle.kts` dan `mobile_app/android/build.gradle.kts` menambahkan mirror resmi Google Maven Central (`https://maven-central.storage-download.googleapis.com/maven2/`) sebelum `mavenCentral()`.
- **Distribusi APK via GitHub Actions Release**:
  - File binary `.apk` (`~48 MB`) dikecualikan dari riwayat Git via `.gitignore` (`releases/*.apk`) dan dibuild serta diunggah otomatis ke GitHub Releases melalui `.github/workflows/release-apk.yml` (menggunakan `GITHUB_TOKEN` bawaan runner dengan `permissions: contents: write`).

---

## 3. Perubahan & File Terkait

### A. Dokumentasi, Prompt & Data
- `README.md` — Dokumentasi lengkap arsitektur, pipeline produksi, rekomendasi tools AI, panduan CLI, checklist 30 hari, dan panduan APK.
- `prompts/01_foto_model_outfit.md` — Template prompt AI Image Generator (Tahap 1, 9:16).
- `prompts/02_motion_control_video.md` — Template prompt AI Motion Control untuk Kling AI / PixVerse / Luma (Tahap 2).
- `prompts/03_copywriting_caption.md` — Template 5 hook, teks tengah, CTA, dan caption TikTok + hashtag (Tahap 3).
- `prompts/04_editing_capcut.md` — Panduan timeline editing 10–12 detik & zona aman UI TikTok (Tahap 4).
- `data/products_template.csv` — Template katalog SKU produk affiliate dan nama file per tahap.
- `data/daily_30_days_checklist.csv` — Jadwal & target konsistensi upload 30 hari (2–3 video/hari).
- `.gitignore`, `requirements.txt`, serta `.gitkeep` pada `01_foto_model/`, `02_video_referensi/`, `03_ai_motion_control/`, `04_final_edits/`, `assets/audio/`, `assets/logos/`, `assets/overlays/`.

### B. Skrip Otomatisasi (`scripts/`)
- `scripts/file_namer.py` — Generator ID & nama file sistematis (`YYYYMMDD_CODE_Slug_BIOxx_<stage>`) + sinkronisasi CSV (`--save`, `--list`).
- `scripts/download_tiktok_ref.py` — Pengunduh video referensi TikTok tanpa watermark ke `02_video_referensi/` (`--batch-file`, `--method`).
- `scripts/generate_copy.py` — Generator variasi hook, teks tengah, CTA, dan caption TikTok + ekspor JSON.
- `scripts/ffmpeg_editor.py` — Editor video otomatis FFmpeg `1080x1920` (teks 3 segmen, `xfade`/`tpad`, audio BGM, watermark logo, *color grade*, metadata MP4).

### C. Aplikasi Android Flutter (`mobile_app/`)
- `mobile_app/pubspec.yaml` & `mobile_app/pubspec.lock` — Konfigurasi proyek Flutter `fashion_motion_studio`.
- `mobile_app/android/app/src/main/AndroidManifest.xml` — Label aplikasi `"Motion Fashion Studio"`, izin `INTERNET`, dan `<queries>` untuk membuka tautan HTTPS.
- `mobile_app/android/app/src/main/kotlin/com/fashionmotion/fashion_motion_studio/MainActivity.kt` — Implementasi `MethodChannel` (`getFilesDir`, `shareText`, `openUrl`, `downloadVideo`).
- `mobile_app/android/app/build.gradle.kts`, `mobile_app/android/build.gradle.kts`, `mobile_app/android/settings.gradle.kts` — Konfigurasi build Android & repositori Maven.
- `mobile_app/lib/main.dart` — Entrypoint Material 3 dengan 4 tab navigasi & sinkronisasi SKU aktif.
- `mobile_app/lib/models/studio_models.dart` — Model `FashionProduct`, `PipelineStage`, `DayChecklistItem`, dan generator nama file sistematis.
- `mobile_app/lib/services/native_bridge.dart` — Wrapper `MethodChannel`, penyimpanan JSON lokal (`StudioStorage`), dan `TikTokDownloaderService`.
- `mobile_app/lib/services/prompt_copy_generator.dart` — Generator prompt Tahap 1 & 2, paket copywriting, dan perintah CLI FFmpeg.
- `mobile_app/lib/screens/products_screen.dart` — Tab 1: Manajemen SKU affiliate, status pipeline, & salin nama file.
- `mobile_app/lib/screens/prompt_studio_screen.dart` — Tab 2: Generator prompt foto & motion control + pintasan web tools AI.
- `mobile_app/lib/screens/copy_editor_screen.dart` — Tab 3: Pratinjau interaktif *Safe Zone* 9:16, pilihan hook/CTA/caption, & perintah FFmpeg.
- `mobile_app/lib/screens/tracker_tools_screen.dart` — Tab 4: Downloader referensi TikTok no-watermark & checklist 30 hari.
- `mobile_app/test/widget_test.dart` — 3 unit & widget test untuk model, generator, dan UI utama.

### D. CI/CD GitHub Actions
- `.github/workflows/release-apk.yml` — Workflow otomatis untuk `flutter analyze`, `flutter test`, `flutter build apk --release`, dan unggah aset `MotionFashionStudio-<tag>.apk` ke GitHub Release saat tag `v*` di-push atau dipicu manual (`workflow_dispatch`).

---

## 4. Status Terakhir

### Selesai & Teruji
- Seluruh struktur proyek, dokumentasi, template prompt, dan data CSV sudah terbuat dan rapi.
- Skrip CLI Python (`file_namer.py`, `generate_copy.py`, `download_tiktok_ref.py --help`) teruji berjalan normal.
- `scripts/ffmpeg_editor.py` teruji *end-to-end* pada skenario klip tunggal (`tpad` + audio sunyi) maupun multi-klip (`xfade` + BGM + watermark logo + *color grade* + metadata), menghasilkan MP4 `h264` `1080x1920` + `aac` `10.0s`.
- Aplikasi Flutter lolos `flutter analyze` (**0 issues**), `flutter test` (**3/3 passed**), dan `flutter build apk --release` (APK lokal terverifikasi `apksigner` di VM sebelum migrasi).
- Repo publik GitHub `mfxnan/tiktok-fashion-motion-control` aktif di branch `main`.
- GitHub Actions workflow run `#49310288926` berhasil (`3m44s`) dan aset `MotionFashionStudio-v1.0.0.apk` (`50.330.473` bytes) sudah terunggah ke Release `v1.0.0`.

### Catatan / Keterbatasan Saat Ini
- APK release masih menggunakan **debug signing key** standar Flutter (`signingConfigs.getByName("debug")` di `mobile_app/android/app/build.gradle.kts`) — cukup untuk instalasi langsung/sideload pengujian, namun perlu *release keystore* sendiri jika ingin didistribusikan ke Google Play Store.
- Di VM remote terdapat dua salinan folder (workspace awal `/home/antigravity/tiktok-fashion-motion-control` yang terhubung ke `origin/main` dan clone proyek `/home/antigravity/mfxnan/tiktok-fashion-motion-control`); pastikan di komputer lokal Anda hanya bekerja dari satu clone fresh `origin/main`.
- Tidak ada file tambahan di `/home/antigravity/upload` dan tidak ada file `AGENTS.md` / `GEMINI.md` / `.agents/skills/` di repo ini.

---

## 5. Setup & Cara Menjalankan (Di Komputer Lokal)

### Prasyarat
- Git, Python 3.10+, dan FFmpeg (`ffmpeg` & `ffprobe` tersedia di `PATH`)
- Flutter SDK (`stable`, diuji pada `3.50.0` / Dart `3.14.0`), Java 21, dan Android SDK (untuk build APK lokal)

### 1. Clone & Setup Skrip Otomatisasi
```bash
git clone https://github.com/mfxnan/tiktok-fashion-motion-control.git
cd tiktok-fashion-motion-control
pip install -r requirements.txt
```

### 2. Menjalankan Skrip Pipeline
```bash
# Lihat atau tambah SKU produk ke katalog
python3 scripts/file_namer.py --list
python3 scripts/file_namer.py --code PRD004 --name "Cardigan Rajut Pastel" --bio 15 --price 79000 --save

# Unduh video referensi TikTok tanpa watermark
python3 scripts/download_tiktok_ref.py "<URL_VIDEO_TIKTOK>" --output-name ref_pose_01

# Generate variasi hook, CTA, dan caption
python3 scripts/generate_copy.py --product "Dress Floral Korea" --price "Rp85.000" --bio 12

# Render final edit 1080x1920 dengan FFmpeg
python3 scripts/ffmpeg_editor.py \
  --input 03_ai_motion_control/<video_motion>.mp4 \
  --output 04_final_edits/<video_final>.mp4 \
  --hook "Outfit Aesthetic Cuma 80rb-an!" \
  --mid "Bahannya jatuh, adem & gak nerawang" \
  --cta "Klik Keranjang Kuning / Link Bio No. 12" \
  --color-grade
```

### 3. Menguji & Build APK Flutter Secara Lokal
```bash
cd mobile_app
flutter pub get
flutter analyze
flutter test
flutter build apk --release
# Output: mobile_app/build/app/outputs/flutter-apk/app-release.apk
```

---

## 6. Langkah Selanjutnya (Next Steps)

1. **Clone ulang atau sinkronkan repo** `https://github.com/mfxnan/tiktok-fashion-motion-control` di Antigravity lokal (*This Computer*).
2. **Pasang & uji APK `v1.0.0`** dari GitHub Release (`MotionFashionStudio-v1.0.0.apk`) di perangkat Android asli:
   - Verifikasi persistensi SKU produk, salin prompt, pratinjau timeline 9:16, tracker 30 hari, serta fitur unduh video referensi TikTok ke folder `Downloads/MotionControlRefs/`.
3. **Siapkan aset produksi awal** di workspace lokal:
   - Pilih 5–10 produk affiliate unggulan, buat foto model di `01_foto_model/`, kumpulkan video referensi di `02_video_referensi/`, masukkan audio & watermark ke `assets/`, lalu uji batch render `scripts/ffmpeg_editor.py`.
4. *(Opsional untuk rilis berikutnya)* Perbarui `.github/workflows/release-apk.yml` dari `actions/setup-java@v4` ke `actions/setup-java@v5` dan `actions/checkout@v5`/`v4` terbaru untuk menghilangkan warning Node.js 20 deprecation pada log GitHub Actions.
5. *(Opsional untuk distribusi Play Store)* Tambahkan konfigurasi *release keystore* pada `mobile_app/android/app/build.gradle.kts` dan ikon aplikasi kustom (`flutter_launcher_icons`).
