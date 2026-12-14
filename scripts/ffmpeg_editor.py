#!/usr/bin/env python3
"""
Automated FFmpeg Editor for TikTok Fashion Motion Control (1080x1920, 9:16).
Features:
- Scales & crops to vertical 1080x1920 (24/30 fps)
- Concatenates multiple motion clips with smooth xfade transitions OR trims single clip to 10-12s
- Adds 3 timed text overlays (0-3s Hook, 3-7s Mid detail, 7-end CTA) inside TikTok safe zones
- Optional gentle pastel color grading & subtle zoom motion
- Optional logo/watermark PNG overlay
- Optional trending audio mixing with fade-in/fade-out
- Writes MP4 metadata & faststart for instant TikTok/web playback
"""

import argparse
import json
import shutil
import subprocess
import sys
import textwrap
from datetime import datetime, timezone
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent

CANDIDATE_FONTS = [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    "/usr/share/fonts/truetype/freefont/FreeSansBold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
]


def find_font(custom_font: str | None = None) -> str:
    if custom_font and Path(custom_font).exists():
        return custom_font
    for path in CANDIDATE_FONTS:
        if Path(path).exists():
            return path
    raise FileNotFoundError(
        "Font TrueType tidak ditemukan. Berikan path font melalui --font /path/ke/font.ttf"
    )


def probe_video(path: Path) -> tuple[float, bool]:
    """Return (duration_seconds, has_audio_stream)."""
    cmd = [
        "ffprobe",
        "-v",
        "quiet",
        "-print_format",
        "json",
        "-show_format",
        "-show_streams",
        str(path),
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, check=True)
    info = json.loads(res.stdout)
    duration = float(info.get("format", {}).get("duration", 10.0))
    has_audio = any(s.get("codec_type") == "audio" for s in info.get("streams", []))
    return duration, has_audio


def escape_drawtext(text: str, wrap_width: int = 26) -> str:
    wrapped = "\n".join(textwrap.wrap(text.strip(), width=wrap_width))
    # Escape characters significant to FFmpeg drawtext filtergraph
    escaped = (
        wrapped.replace("\\", "\\\\")
        .replace(":", "\\:")
        .replace("'", "\u2019")
        .replace("%", "\\%")
        .replace(",", "\\,")
    )
    return escaped


def build_ffmpeg_command(
    inputs: list[Path],
    output: Path,
    hook_text: str,
    mid_text: str,
    cta_text: str,
    duration: float,
    fps: int,
    font_path: str,
    audio_path: Path | None,
    audio_vol: float,
    keep_orig_audio: bool,
    logo_path: Path | None,
    color_grade: bool,
    title: str,
    comment: str,
) -> list[str]:
    cmd = ["ffmpeg", "-y"]
    for inp in inputs:
        cmd.extend(["-i", str(inp)])

    audio_idx: int | None = None
    logo_idx: int | None = None
    next_idx = len(inputs)

    if audio_path:
        cmd.extend(["-stream_loop", "-1", "-i", str(audio_path)])
        audio_idx = next_idx
        next_idx += 1

    if logo_path:
        cmd.extend(["-i", str(logo_path)])
        logo_idx = next_idx
        next_idx += 1

    filters: list[str] = []

    # 1. Normalize each input to 1080x1920 @ fps, SAR 1:1
    norm_labels: list[str] = []
    clip_durations: list[float] = []
    any_orig_audio = False
    for idx, inp in enumerate(inputs):
        dur, has_aud = probe_video(inp)
        clip_durations.append(dur)
        if has_aud:
            any_orig_audio = True
        lbl = f"vnorm{idx}"
        filters.append(
            f"[{idx}:v]scale=1080:1920:force_original_aspect_ratio=increase,"
            f"crop=1080:1920,setsar=1,fps={fps},format=yuv420p[{lbl}]"
        )
        norm_labels.append(lbl)

    # 2. Concatenate with smooth xfade if multiple inputs
    if len(norm_labels) == 1:
        cur_v = norm_labels[0]
        total_raw_dur = clip_durations[0]
    else:
        fade_d = 0.5
        cur_v = norm_labels[0]
        acc_dur = clip_durations[0]
        for i in range(1, len(norm_labels)):
            offset = max(0.1, acc_dur - fade_d)
            out_lbl = f"vxf{i}"
            filters.append(
                f"[{cur_v}][{norm_labels[i]}]xfade=transition=fade:duration={fade_d}:offset={offset:.3f}[{out_lbl}]"
            )
            cur_v = out_lbl
            acc_dur = offset + clip_durations[i]
        total_raw_dur = acc_dur

    target_dur = min(duration, total_raw_dur) if len(inputs) > 1 and total_raw_dur < duration else duration

    # Loop/extend video if single source is shorter than target_dur
    if total_raw_dur + 0.05 < target_dur:
        filters.append(
            f"[{cur_v}]tpad=stop_mode=clone:stop_duration={target_dur - total_raw_dur:.3f}[vpad]"
        )
        cur_v = "vpad"

    # Trim to exact target duration & optional warm pastel color grade
    trim_chain = f"[{cur_v}]trim=0:{target_dur:.3f},setpts=PTS-STARTPTS"
    if color_grade:
        trim_chain += ",eq=brightness=0.02:contrast=1.04:saturation=1.10"
    trim_chain += "[vbase]"
    filters.append(trim_chain)
    cur_v = "vbase"

    # 3. Optional watermark / logo overlay (top-right safe zone)
    if logo_idx is not None:
        filters.append(f"[{logo_idx}:v]scale=160:-1,format=rgba[logo_scaled]")
        filters.append(f"[{cur_v}][logo_scaled]overlay=W-w-48:140[vlogo]")
        cur_v = "vlogo"

    # 4. Timed Drawtext Overlays (0-3s Hook, 3-7s Mid, 7-end CTA)
    t_mid_start = min(3.0, target_dur * 0.3)
    t_cta_start = min(7.0, target_dur * 0.68)

    text_filters: list[str] = []
    if hook_text.strip():
        esc_hook = escape_drawtext(hook_text, wrap_width=24)
        text_filters.append(
            f"drawtext=fontfile='{font_path}':text='{esc_hook}':"
            f"fontcolor=white:fontsize=54:line_spacing=10:"
            f"box=1:boxcolor=0x111111@0.72:boxborderw=22:"
            f"x=(w-text_w)/2:y=260:enable='between(t,0,{t_mid_start:.2f})'"
        )

    if mid_text.strip():
        esc_mid = escape_drawtext(mid_text, wrap_width=28)
        text_filters.append(
            f"drawtext=fontfile='{font_path}':text='{esc_mid}':"
            f"fontcolor=0xFFF8DC:fontsize=44:line_spacing=10:"
            f"box=1:boxcolor=0x000000@0.65:boxborderw=18:"
            f"x=(w-text_w)/2:y=1380:enable='between(t,{t_mid_start:.2f},{t_cta_start:.2f})'"
        )

    if cta_text.strip():
        esc_cta = escape_drawtext(cta_text, wrap_width=26)
        text_filters.append(
            f"drawtext=fontfile='{font_path}':text='{esc_cta}':"
            f"fontcolor=black:fontsize=46:line_spacing=10:"
            f"box=1:boxcolor=0xFFD700@0.95:boxborderw=20:"
            f"x=(w-text_w)/2:y=1500:enable='between(t,{t_cta_start:.2f},{target_dur:.2f})'"
        )

    if text_filters:
        filters.append(f"[{cur_v}]" + ",".join(text_filters) + "[vout]")
        cur_v = "vout"

    # 5. Audio handling
    audio_map: list[str] = []
    fade_out_start = max(0.0, target_dur - 0.6)
    if audio_idx is not None:
        if keep_orig_audio and any_orig_audio:
            filters.append(
                f"[0:a]atrim=0:{target_dur:.3f},asetpts=PTS-STARTPTS,volume=0.5[aorig]"
            )
            filters.append(
                f"[{audio_idx}:a]atrim=0:{target_dur:.3f},asetpts=PTS-STARTPTS,"
                f"volume={audio_vol:.2f},afade=t=in:st=0:d=0.4,afade=t=out:st={fade_out_start:.2f}:d=0.6[abgm]"
            )
            filters.append("[aorig][abgm]amix=inputs=2:duration=shortest[aout]")
        else:
            filters.append(
                f"[{audio_idx}:a]atrim=0:{target_dur:.3f},asetpts=PTS-STARTPTS,"
                f"volume={audio_vol:.2f},afade=t=in:st=0:d=0.4,afade=t=out:st={fade_out_start:.2f}:d=0.6[aout]"
            )
        audio_map = ["-map", "[aout]", "-c:a", "aac", "-b:a", "192k"]
    elif keep_orig_audio and any_orig_audio:
        filters.append(
            f"[0:a]atrim=0:{target_dur:.3f},asetpts=PTS-STARTPTS,"
            f"afade=t=out:st={fade_out_start:.2f}:d=0.5[aout]"
        )
        audio_map = ["-map", "[aout]", "-c:a", "aac", "-b:a", "192k"]
    else:
        # Generate silent audio track so TikTok/CapCut always sees valid AAC stream
        cmd.extend(["-f", "lavfi", "-t", f"{target_dur:.3f}", "-i", "anullsrc=channel_layout=stereo:sample_rate=44100"])
        silent_idx = next_idx
        audio_map = ["-map", f"{silent_idx}:a", "-c:a", "aac", "-b:a", "128k"]

    cmd.extend(["-filter_complex", ";".join(filters)])
    cmd.extend(["-map", f"[{cur_v}]"])
    cmd.extend(audio_map)

    now_iso = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    cmd.extend(
        [
            "-c:v",
            "libx264",
            "-preset",
            "medium",
            "-crf",
            "20",
            "-pix_fmt",
            "yuv420p",
            "-movflags",
            "+faststart",
            "-metadata",
            f"title={title}",
            "-metadata",
            f"comment={comment}",
            "-metadata",
            f"creation_time={now_iso}",
            "-shortest",
            str(output),
        ]
    )
    return cmd


def main() -> None:
    if not shutil.which("ffmpeg") or not shutil.which("ffprobe"):
        print("Error: ffmpeg dan ffprobe harus terpasang di PATH.", file=sys.stderr)
        sys.exit(1)

    parser = argparse.ArgumentParser(
        description="Editor FFmpeg otomatis untuk video TikTok Fashion Motion Control (9:16)."
    )
    parser.add_argument("--input", type=Path, help="Video input tunggal dari 03_ai_motion_control/")
    parser.add_argument(
        "--inputs",
        type=Path,
        nargs="+",
        help="Banyak video input untuk digabung dengan transisi xfade",
    )
    parser.add_argument("--output", type=Path, required=True, help="Path output video di 04_final_edits/")
    parser.add_argument("--hook", default="Outfit Aesthetic Cuma 80rb-an!", help="Teks Hook (0-3s)")
    parser.add_argument("--mid", default="Bahannya jatuh, adem & gak nerawang", help="Teks Detail (3-7s)")
    parser.add_argument("--cta", default="Klik Keranjang Kuning / Link Bio!", help="Teks CTA (7-end)")
    parser.add_argument("--duration", type=float, default=10.0, help="Target durasi video (detik)")
    parser.add_argument("--fps", type=int, default=30, help="Frame rate output (24 atau 30)")
    parser.add_argument("--audio", type=Path, default=None, help="File audio/musik latar (.mp3/.wav)")
    parser.add_argument("--audio-vol", type=float, default=0.85, help="Volume musik latar (0.0-1.5)")
    parser.add_argument("--keep-orig-audio", action="store_true", help="Pertahankan audio asli input")
    parser.add_argument("--logo", type=Path, default=None, help="PNG logo/watermark transparan")
    parser.add_argument("--color-grade", action="store_true", help="Terapkan color grade bright pastel")
    parser.add_argument("--font", default=None, help="Path ke file font .ttf")
    parser.add_argument("--title", default="TikTok Fashion Affiliate", help="Metadata title MP4")
    parser.add_argument("--comment", default="Generated via Motion Control Pipeline", help="Metadata comment")
    parser.add_argument("--dry-run", action="store_true", help="Cetak perintah FFmpeg tanpa mengeksekusi")

    args = parser.parse_args()

    input_list: list[Path] = []
    if args.inputs:
        input_list.extend(args.inputs)
    elif args.input:
        input_list.append(args.input)
    else:
        print("Harap tentukan --input atau --inputs.", file=sys.stderr)
        sys.exit(1)

    for inp in input_list:
        if not inp.exists():
            print(f"Input tidak ditemukan: {inp}", file=sys.stderr)
            sys.exit(1)

    if args.audio and not args.audio.exists():
        print(f"File audio tidak ditemukan: {args.audio}", file=sys.stderr)
        sys.exit(1)
    if args.logo and not args.logo.exists():
        print(f"File logo tidak ditemukan: {args.logo}", file=sys.stderr)
        sys.exit(1)

    font_path = find_font(args.font)
    args.output.parent.mkdir(parents=True, exist_ok=True)

    cmd = build_ffmpeg_command(
        inputs=input_list,
        output=args.output,
        hook_text=args.hook,
        mid_text=args.mid,
        cta_text=args.cta,
        duration=args.duration,
        fps=args.fps,
        font_path=font_path,
        audio_path=args.audio,
        audio_vol=args.audio_vol,
        keep_orig_audio=args.keep_orig_audio,
        logo_path=args.logo,
        color_grade=args.color_grade,
        title=args.title,
        comment=args.comment,
    )

    if args.dry_run:
        print(" ".join(f'"{c}"' if " " in c or ";" in c else c for c in cmd))
        return

    print(f"Merender video final -> {args.output} ...")
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        print("FFmpeg error:\n" + proc.stderr[-1200:], file=sys.stderr)
        sys.exit(proc.returncode)

    size_mb = args.output.stat().st_size / (1024 * 1024)
    print(f"[OK] Selesai: {args.output} ({size_mb:.2f} MB)")


if __name__ == "__main__":
    main()
