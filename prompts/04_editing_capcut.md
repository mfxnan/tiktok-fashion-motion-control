# Tahap 4: Panduan Editing Video & Audio (CapCut / FFmpeg)

Struktur video berdurasi **10–12 detik** dengan format vertikal **1080x1920 (9:16)** untuk retensi penonton dan CTR tertinggi.

## Timeline Editing

| Segmen Waktu | Visual & Transisi | Teks Overlay & Animasi |
| :--- | :--- | :--- |
| **Detik 0–3** | Pose depan yang paling jelas dan menarik perhatian. | Hook besar di area aman atas/tengah:<br>`"Outfit Aesthetic Cuma 80rb-an ✨"`<br>(Animasi *Bounce / Pop Up*) |
| **Detik 3–7** | Transisi halus (*zoom in/out* ringan 1.0x → 1.06x) menampilkan model berputar dan detail kain. | Value produk:<br>`"Bahannya jatuh, adem & gak nerawang 😍"` |
| **Detik 7–10/12** | Pose *full-body candid* tersenyum menghadap kamera. | CTA jelas mengarah ke kiri bawah (posisi keranjang kuning):<br>`"Beli di Keranjang Kuning 👇 / Klik Link di Bio No. 12"` |

## Audio & Color Grading
- **Musik**: Gunakan sound TikTok yang sedang tren/viral (*speed-up / remix aesthetic*), volume backsound seimbang (atau `-4dB` jika ada suara ambient).
- **Color Grading**: Warm, bright pastel aesthetic (kulit natural cerah, tone pink lembut tetap bersih).
- **Subtitle / Safe Zone**: Pastikan teks tidak tertutup UI TikTok (hindari 15% bagian paling atas, 20% bagian paling bawah, dan 15% sisi kanan ikon like/komentar).

## Eksekusi Otomatis via FFmpeg
Untuk memproses struktur timeline di atas secara otomatis dari terminal, jalankan:
```bash
python3 scripts/ffmpeg_editor.py \
  --input 03_ai_motion_control/<nama_video>.mp4 \
  --output 04_final_edits/<nama_video>_final.mp4 \
  --hook "Outfit Aesthetic Cuma 80rb-an" \
  --mid "Bahannya jatuh, adem & gak nerawang" \
  --cta "Beli di Keranjang Kuning / Link Bio No. 12"
```
