#!/usr/bin/env python3
"""
Generate TikTok Fashion Affiliate copywriting:
- 5 Hook overlays (0-3s)
- 3 Mid-video detail overlays (3-7s)
- 3 CTA overlays (7-10s)
- 3 TikTok Captions + Hashtags
"""

import argparse
import json
from pathlib import Path


def build_copy(
    product: str,
    price: str,
    bio: int,
    benefit: str,
    occasion: str = "kondangan / hangout",
) -> dict:
    hooks = [
        f"Spill {product} harga {price} yang bikin kelihatan slim!",
        f"Nemu {product} se-aesthetic ini di keranjang kuning!",
        f"Outfit {occasion} anti gagal, cuma {price}!",
        f"Worth it gak sih {product} harga {price} tapi sebagus ini?",
        f"Wajib punya! {product} yang bikin look auto mahal",
    ]

    mid_texts = [
        benefit,
        "Jahitan rapi, cutting-an pas banget di badan",
        f"Nyaman dipakai seharian untuk {occasion}",
    ]

    ctas = [
        f"Klik Keranjang Kuning / Link Bio No. {bio}",
        f"Promo hari ini! Cek Link di Bio No. {bio}",
        f"Checkout sekarang di Keranjang Kuning (Bio No. {bio})",
    ]

    captions = [
        (
            f"Gak nyangka {product} sebagus ini harganya cuma {price}! "
            f"{benefit}. Link beli di bio no. {bio} yaaa! "
            "#ootdfashion #racuntiktok #affiliatetiktok #outfitideas #tiktokshop"
        ),
        (
            f"Akhirnya nemu outfit yang pas buat {occasion} tanpa bikin kantong jebol! "
            f"Langsung cek keranjang kuning atau bio no. {bio} sebelum warna favoritmu habis! "
            "#spilloutfit #fashionaffiliate #outfitinspo #racunshopee #ootdindonesia"
        ),
        (
            f"Rate {product} ini 1-10 dong! Jujur gak nyangka harganya cuma {price}. "
            f"Cek detail & pilihan warnanya di bio no. {bio}! "
            "#koreanstyle #fashiontiktok #rekomendasioutfit #keranjangkuning"
        ),
    ]

    return {
        "product": product,
        "price": price,
        "bio_no": bio,
        "benefit": benefit,
        "hooks": hooks,
        "mid_texts": mid_texts,
        "ctas": ctas,
        "captions": captions,
    }


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generator Hook, CTA, dan Caption TikTok Fashion Affiliate."
    )
    parser.add_argument("--product", default="Dress Floral Korea", help="Nama produk")
    parser.add_argument("--price", default="Rp85.000", help="Harga tampil (mis. Rp85.000)")
    parser.add_argument("--bio", type=int, default=12, help="Nomor link di bio")
    parser.add_argument(
        "--benefit",
        default="Bahannya jatuh, adem & gak nerawang",
        help="Keunggulan utama produk",
    )
    parser.add_argument("--occasion", default="kondangan / hangout", help="Cocok untuk acara apa")
    parser.add_argument("--json-out", type=Path, default=None, help="Simpan hasil ke file JSON")

    args = parser.parse_args()
    data = build_copy(
        product=args.product,
        price=args.price,
        bio=args.bio,
        benefit=args.benefit,
        occasion=args.occasion,
    )

    print(f"=== COPYWRITING: {data['product']} ({data['price']}) | Bio #{data['bio_no']} ===\n")
    print("1. Variasi Hook (Detik 0-3):")
    for i, h in enumerate(data["hooks"], 1):
        print(f"   {i}. {h}")

    print("\n2. Variasi Teks Tengah (Detik 3-7):")
    for i, m in enumerate(data["mid_texts"], 1):
        print(f"   {i}. {m}")

    print("\n3. Variasi CTA (Detik 7-10):")
    for i, c in enumerate(data["ctas"], 1):
        print(f"   {i}. {c}")

    print("\n4. Variasi Caption TikTok:")
    for i, cap in enumerate(data["captions"], 1):
        print(f"   {i}. {cap}\n")

    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(data, indent=2, ensure_ascii=False), encoding="utf-8")
        print(f"Tersimpan ke JSON: {args.json_out}")


if __name__ == "__main__":
    main()
