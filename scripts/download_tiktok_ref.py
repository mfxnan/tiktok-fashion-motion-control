#!/usr/bin/env python3
"""
Download TikTok reference videos (without watermark) into 02_video_referensi/.
Uses yt-dlp when available, with a pure-Python TikWM API fallback.
"""

import argparse
import json
import re
import shutil
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUT_DIR = PROJECT_ROOT / "02_video_referensi"

USER_AGENT = (
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
)


def sanitize_filename(name: str) -> str:
    clean = re.sub(r"[^A-Za-z0-9._-]+", "_", name).strip("_")
    return clean or "tiktok_ref"


def extract_video_id(url: str) -> str:
    match = re.search(r"/video/(\d+)", url)
    if match:
        return match.group(1)
    return "tiktok_ref"


def download_via_ytdlp(url: str, output_path: Path) -> bool:
    ytdlp_bin = shutil.which("yt-dlp")
    if not ytdlp_bin:
        return False

    cmd = [
        ytdlp_bin,
        "--no-playlist",
        "-f",
        "mp4/bestvideo+bestaudio/best",
        "--merge-output-format",
        "mp4",
        "-o",
        str(output_path),
        url,
    ]
    print(f"[yt-dlp] Mengunduh {url} -> {output_path.name}")
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode == 0 and output_path.exists() and output_path.stat().st_size > 0:
        return True
    print(f"[yt-dlp] Gagal ({proc.returncode}): {proc.stderr.strip()[:300]}")
    return False


def download_via_tikwm(url: str, output_path: Path) -> bool:
    api_url = f"https://www.tikwm.com/api/?url={urllib.parse.quote(url, safe='')}&hd=1"
    req = urllib.request.Request(api_url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            payload = json.loads(resp.read().decode("utf-8"))
    except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
        print(f"[tikwm] Gagal menghubungi API: {exc}")
        return False

    if payload.get("code") != 0 or not isinstance(payload.get("data"), dict):
        print(f"[tikwm] Respons error: {payload.get('msg', 'Unknown error')}")
        return False

    data = payload["data"]
    video_url = data.get("hdplay") or data.get("play")
    if not video_url:
        print("[tikwm] URL video tanpa watermark tidak tersedia di respons.")
        return False

    print(f"[tikwm] Mengunduh stream -> {output_path.name}")
    vid_req = urllib.request.Request(video_url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(vid_req, timeout=60) as resp, output_path.open("wb") as out_f:
            shutil.copyfileobj(resp, out_f)
    except (urllib.error.URLError, TimeoutError) as exc:
        print(f"[tikwm] Gagal mengunduh file video: {exc}")
        return False

    return output_path.exists() and output_path.stat().st_size > 0


def process_url(url: str, out_dir: Path, output_name: str | None = None, method: str = "auto") -> Path | None:
    out_dir.mkdir(parents=True, exist_ok=True)
    stem = sanitize_filename(output_name or f"ref_{extract_video_id(url)}")
    if stem.endswith(".mp4"):
        stem = stem[:-4]
    output_path = out_dir / f"{stem}.mp4"

    ok = False
    if method in ("auto", "ytdlp"):
        ok = download_via_ytdlp(url, output_path)
    if not ok and method in ("auto", "tikwm"):
        ok = download_via_tikwm(url, output_path)

    if ok:
        size_mb = output_path.stat().st_size / (1024 * 1024)
        print(f"[OK] Tersimpan: {output_path.relative_to(PROJECT_ROOT)} ({size_mb:.2f} MB)")
        return output_path

    print(f"[GAGAL] Tidak dapat mengunduh video dari: {url}", file=sys.stderr)
    return None


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Unduh video referensi gerakan TikTok tanpa watermark."
    )
    parser.add_argument("url", nargs="?", help="URL video TikTok")
    parser.add_argument("--batch-file", type=Path, help="File .txt berisi daftar URL (1 per baris)")
    parser.add_argument("--output-name", help="Nama file output tanpa ekstensi (untuk single URL)")
    parser.add_argument("--out-dir", type=Path, default=DEFAULT_OUT_DIR, help="Folder tujuan")
    parser.add_argument(
        "--method",
        choices=["auto", "ytdlp", "tikwm"],
        default="auto",
        help="Metode unduhan (default: auto)",
    )

    args = parser.parse_args()

    urls: list[str] = []
    if args.url:
        urls.append(args.url.strip())
    if args.batch_file:
        if not args.batch_file.exists():
            print(f"Batch file tidak ditemukan: {args.batch_file}", file=sys.stderr)
            sys.exit(1)
        for line in args.batch_file.read_text(encoding="utf-8").splitlines():
            line = line.strip()
            if line and not line.startswith("#"):
                urls.append(line)

    if not urls:
        parser.print_help()
        sys.exit(1)

    failures = 0
    for idx, u in enumerate(urls, start=1):
        name = args.output_name if (args.output_name and len(urls) == 1) else (
            f"{args.output_name}_{idx:02d}" if args.output_name else None
        )
        res = process_url(u, args.out_dir, output_name=name, method=args.method)
        if res is None:
            failures += 1

    if failures:
        sys.exit(1)


if __name__ == "__main__":
    main()
