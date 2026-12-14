#!/usr/bin/env python3
"""
Systematic file naming & affiliate product catalog tracker.
Format: <YYYYMMDD>_<CODE>_<PascalCaseProductName>_BIO<bio_no>[_v<ver>]_<stage>.<ext>
"""

import argparse
import csv
import re
from datetime import date
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_CSV = PROJECT_ROOT / "data" / "products_template.csv"

STAGE_MAP = {
    "model": ("01_foto_model", "png"),
    "ref": ("02_video_referensi", "mp4"),
    "motion": ("03_ai_motion_control", "mp4"),
    "final": ("04_final_edits", "mp4"),
}

CSV_FIELDS = [
    "product_code",
    "product_name",
    "category",
    "price_idr",
    "bio_no",
    "affiliate_url",
    "model_image",
    "ref_video",
    "motion_video",
    "final_video",
    "status",
]


def to_pascal_slug(text: str, max_len: int = 36) -> str:
    words = re.findall(r"[A-Za-z0-9]+", text)
    slug = "".join(w.capitalize() for w in words)
    return slug[:max_len] if slug else "ProdukFashion"


def build_base_name(
    code: str,
    name: str,
    bio: int,
    version: int = 1,
    date_str: str | None = None,
) -> str:
    dt = date_str or date.today().strftime("%Y%m%d")
    clean_code = re.sub(r"[^A-Za-z0-9_-]", "", code.upper()) or "PRD000"
    slug = to_pascal_slug(name)
    ver_part = f"_v{version}" if version > 1 else ""
    return f"{dt}_{clean_code}_{slug}_BIO{bio}{ver_part}"


def generate_stage_paths(
    base_name: str,
    stage: str = "all",
    ref_name: str | None = None,
) -> dict[str, Path]:
    stages = list(STAGE_MAP.keys()) if stage == "all" else [stage]
    results: dict[str, Path] = {}
    for st in stages:
        folder, ext = STAGE_MAP[st]
        if st == "ref" and ref_name:
            filename = ref_name if ref_name.endswith(f".{ext}") else f"{ref_name}.{ext}"
        else:
            filename = f"{base_name}_{st}.{ext}"
        results[st] = PROJECT_ROOT / folder / filename
    return results


def upsert_product_csv(
    csv_path: Path,
    row_data: dict[str, str],
) -> None:
    csv_path.parent.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, str]] = []
    updated = False

    if csv_path.exists():
        with csv_path.open("r", newline="", encoding="utf-8") as f:
            reader = csv.DictReader(f)
            for row in reader:
                if row.get("product_code") == row_data["product_code"]:
                    rows.append({k: row_data.get(k, row.get(k, "")) for k in CSV_FIELDS})
                    updated = True
                else:
                    rows.append({k: row.get(k, "") for k in CSV_FIELDS})

    if not updated:
        rows.append({k: row_data.get(k, "") for k in CSV_FIELDS})

    with csv_path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=CSV_FIELDS)
        writer.writeheader()
        writer.writerows(rows)


def list_products(csv_path: Path) -> None:
    if not csv_path.exists():
        print(f"Katalog tidak ditemukan: {csv_path}")
        return
    with csv_path.open("r", newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = list(reader)
    if not rows:
        print("Katalog kosong.")
        return
    print(f"{'KODE':<8} {'NAMA PRODUK':<28} {'HARGA':<10} {'BIO':<5} {'STATUS':<10} {'FINAL VIDEO'}")
    print("-" * 95)
    for r in rows:
        print(
            f"{r.get('product_code',''):<8} "
            f"{r.get('product_name','')[:27]:<28} "
            f"Rp{r.get('price_idr','0'):<8} "
            f"{r.get('bio_no',''):<5} "
            f"{r.get('status',''):<10} "
            f"{r.get('final_video','')}"
        )


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generator nama file sistematis untuk pipeline TikTok Fashion Affiliate."
    )
    parser.add_argument("--list", action="store_true", help="Tampilkan isi katalog produk CSV")
    parser.add_argument("--csv", type=Path, default=DEFAULT_CSV, help="Path file CSV katalog")
    parser.add_argument("--code", default="PRD001", help="Kode SKU produk (mis. PRD001)")
    parser.add_argument("--name", default="Dress Floral Korea", help="Nama produk fashion")
    parser.add_argument("--category", default="Fashion", help="Kategori produk")
    parser.add_argument("--price", type=int, default=85000, help="Harga produk dalam Rupiah")
    parser.add_argument("--bio", type=int, default=1, help="Nomor urutan link di bio")
    parser.add_argument("--url", default="", help="URL affiliate produk")
    parser.add_argument("--version", type=int, default=1, help="Versi konten (default: 1)")
    parser.add_argument("--date", dest="date_str", default=None, help="Tanggal YYYYMMDD (opsional)")
    parser.add_argument(
        "--stage",
        choices=["all", "model", "ref", "motion", "final"],
        default="all",
        help="Tahap folder yang ingin ditampilkan",
    )
    parser.add_argument("--ref-name", default=None, help="Nama custom untuk video referensi")
    parser.add_argument("--status", default="planned", help="Status di CSV (planned/rendered/uploaded)")
    parser.add_argument("--save", action="store_true", help="Simpan/update entri ke CSV katalog")

    args = parser.parse_args()

    if args.list:
        list_products(args.csv)
        return

    base_name = build_base_name(
        code=args.code,
        name=args.name,
        bio=args.bio,
        version=args.version,
        date_str=args.date_str,
    )
    paths = generate_stage_paths(base_name, stage="all", ref_name=args.ref_name)

    print(f"Base ID : {base_name}")
    for st, path in paths.items():
        if args.stage == "all" or args.stage == st:
            print(f"  [{st:<6}] {path.relative_to(PROJECT_ROOT)}")

    if args.save:
        row = {
            "product_code": args.code.upper(),
            "product_name": args.name,
            "category": args.category,
            "price_idr": str(args.price),
            "bio_no": str(args.bio),
            "affiliate_url": args.url,
            "model_image": paths["model"].name,
            "ref_video": paths["ref"].name,
            "motion_video": paths["motion"].name,
            "final_video": paths["final"].name,
            "status": args.status,
        }
        upsert_product_csv(args.csv, row)
        print(f"\nTersimpan ke katalog: {args.csv.relative_to(PROJECT_ROOT)}")


if __name__ == "__main__":
    main()
