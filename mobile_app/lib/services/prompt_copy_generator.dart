import '../models/studio_models.dart';

class CopywritingPack {
  final List<String> hooks;
  final List<String> midTexts;
  final List<String> ctas;
  final List<String> captions;

  const CopywritingPack({
    required this.hooks,
    required this.midTexts,
    required this.ctas,
    required this.captions,
  });
}

class PromptCopyGenerator {
  static const List<String> roomPresets = [
    'a brightly lit modern aesthetic pastel pink room with a minimalist door, indoor lighting',
    'a bright minimalist Korean aesthetic bedroom with sheer white curtains and warm sunlight',
    'a chic boutique fitting room with soft cream walls, full-length mirror, and warm ambient light',
  ];

  static const List<String> modelPresets = [
    'fashionable young Indonesian woman, 22 years old, natural warm complexion, smiling gently, natural makeup, ponytailed dark hair with subtle bangs',
    'stylish young Indonesian woman, 23 years old, soft glowing skin, gentle smile, loose wavy dark brown hair, casual chic look',
    'elegant young Indonesian hijab woman, 22 years old, pastel matching pashmina hijab, natural makeup, warm friendly smile',
  ];

  static String buildStage1ImagePrompt({
    required String outfitDesc,
    required String roomPreset,
    required String modelPreset,
  }) {
    final cleanOutfit = outfitDesc.trim().isEmpty
        ? 'lavender floral summer dress with puff sleeves and subtle ruffles'
        : outfitDesc.trim();

    return 'A photorealistic full-body portrait shot of a $modelPreset, standing naturally inside $roomPreset.\n\n'
        'She is modeling a stylish $cleanOutfit.\n\n'
        'Full outfit visible from head to toe, realistic clothing fabric texture, natural drape, '
        'photorealistic studio quality, shot on smartphone camera style, soft ambient lighting, '
        'candid fashion lookbook style, high detail, 4k resolution, aspect ratio 9:16.';
  }

  static String buildStage2MotionPrompt({
    required String outfitDesc,
    String backgroundNote = 'pink room background',
  }) {
    final cleanOutfit = outfitDesc.trim().isEmpty
        ? 'exact lavender floral dress with puff sleeves'
        : 'exact ${outfitDesc.trim()}';

    return 'Animate the woman from the reference image to accurately perform the exact movement, '
        'natural poses, spinning, and gestures of the person in the reference video. '
        'Keep her facial features, age, body proportions, hair, clothing ($cleanOutfit), '
        'and $backgroundNote completely consistent.\n\n'
        'The movement must be smooth, realistic, natural, and well-synchronized with the reference video, '
        'showing off the details and flow of the dress as she spins and poses in front of the camera. '
        'Vertical 9:16 aspect ratio, 24fps, high fidelity video, realistic human physics.';
  }

  static CopywritingPack buildCopywriting(FashionProduct p) {
    final price = p.formattedPrice;
    final name = p.name;
    final bio = p.bioNo;
    final benefit = p.benefit.trim().isEmpty
        ? 'Bahannya jatuh, adem & gak nerawang'
        : p.benefit.trim();
    final occasion = p.occasion.trim().isEmpty ? 'kondangan / hangout' : p.occasion.trim();

    return CopywritingPack(
      hooks: [
        'Spill $name harga $price yang bikin kelihatan slim!',
        'Nemu $name se-aesthetic ini di keranjang kuning!',
        'Outfit $occasion anti gagal, cuma $price!',
        'Worth it gak sih $name harga $price tapi sebagus ini?',
        'Wajib punya! $name yang bikin look auto mahal',
      ],
      midTexts: [
        benefit,
        'Jahitan rapi, cutting-an pas banget di badan',
        'Nyaman dipakai seharian untuk $occasion',
      ],
      ctas: [
        'Klik Keranjang Kuning / Cek Link di Bio No. $bio',
        'Promo diskon hari ini! Cek Link Bio No. $bio',
        'Buruan checkout di Keranjang Kuning (Bio No. $bio)',
      ],
      captions: [
        'Gak nyangka $name sebagus ini harganya cuma $price! $benefit. '
            'Link beli di bio no. $bio yaaa! #ootdfashion #racuntiktok #affiliatetiktok #outfitideas #tiktokshop',
        'Akhirnya nemu outfit yang pas buat $occasion tanpa bikin kantong jebol! '
            'Langsung cek keranjang kuning atau bio no. $bio sebelum warna favoritmu habis! '
            '#spilloutfit #fashionaffiliate #outfitinspo #racunshopee #ootdindonesia',
        'Rate $name ini 1-10 dong! Jujur gak nyangka harganya cuma $price. '
            'Cek detail & pilihan warnanya di bio no. $bio! #koreanstyle #fashiontiktok #keranjangkuning',
      ],
    );
  }

  static String buildFfmpegCommand({
    required FashionProduct product,
    required String hook,
    required String mid,
    required String cta,
    bool colorGrade = true,
  }) {
    final safeHook = hook.replaceAll('"', '\\"');
    final safeMid = mid.replaceAll('"', '\\"');
    final safeCta = cta.replaceAll('"', '\\"');
    final gradeFlag = colorGrade ? ' \\\n  --color-grade' : '';

    return 'python3 scripts/ffmpeg_editor.py \\\n'
        '  --input 03_ai_motion_control/${product.motionFilename} \\\n'
        '  --output 04_final_edits/${product.finalFilename} \\\n'
        '  --hook "$safeHook" \\\n'
        '  --mid "$safeMid" \\\n'
        '  --cta "$safeCta" \\\n'
        '  --title "${product.name} ${product.formattedPrice} - Bio No. ${product.bioNo}"$gradeFlag';
  }
}
