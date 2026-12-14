import 'dart:convert';

enum PipelineStage {
  planned('Planned'),
  modelReady('Foto Model'),
  motionReady('Motion Video'),
  finalReady('Final Edit'),
  uploaded('Uploaded');

  const PipelineStage(this.label);
  final String label;

  static PipelineStage fromString(String? value) {
    return PipelineStage.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PipelineStage.planned,
    );
  }
}

class FashionProduct {
  final String code;
  final String name;
  final String category;
  final int priceIdr;
  final int bioNo;
  final String outfitPromptDesc;
  final String benefit;
  final String occasion;
  final String affiliateUrl;
  final PipelineStage stage;
  final String dateTag;

  const FashionProduct({
    required this.code,
    required this.name,
    required this.category,
    required this.priceIdr,
    required this.bioNo,
    required this.outfitPromptDesc,
    required this.benefit,
    required this.occasion,
    required this.affiliateUrl,
    required this.stage,
    required this.dateTag,
  });

  String get formattedPrice {
    final s = priceIdr.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      if (i > 0 && revIdx % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return 'Rp$buf';
  }

  String get pascalSlug {
    final matches = RegExp(r'[A-Za-z0-9]+').allMatches(name);
    final slug = matches
        .map((m) {
          final w = m.group(0)!;
          return w[0].toUpperCase() + (w.length > 1 ? w.substring(1).toLowerCase() : '');
        })
        .join();
    if (slug.isEmpty) return 'ProdukFashion';
    return slug.length > 36 ? slug.substring(0, 36) : slug;
  }

  String get baseId => '${dateTag}_${code.toUpperCase()}_${pascalSlug}_BIO$bioNo';
  String get modelFilename => '${baseId}_model.png';
  String get refFilename => '${baseId}_ref.mp4';
  String get motionFilename => '${baseId}_motion.mp4';
  String get finalFilename => '${baseId}_final.mp4';

  FashionProduct copyWith({
    String? code,
    String? name,
    String? category,
    int? priceIdr,
    int? bioNo,
    String? outfitPromptDesc,
    String? benefit,
    String? occasion,
    String? affiliateUrl,
    PipelineStage? stage,
    String? dateTag,
  }) {
    return FashionProduct(
      code: code ?? this.code,
      name: name ?? this.name,
      category: category ?? this.category,
      priceIdr: priceIdr ?? this.priceIdr,
      bioNo: bioNo ?? this.bioNo,
      outfitPromptDesc: outfitPromptDesc ?? this.outfitPromptDesc,
      benefit: benefit ?? this.benefit,
      occasion: occasion ?? this.occasion,
      affiliateUrl: affiliateUrl ?? this.affiliateUrl,
      stage: stage ?? this.stage,
      dateTag: dateTag ?? this.dateTag,
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'category': category,
        'priceIdr': priceIdr,
        'bioNo': bioNo,
        'outfitPromptDesc': outfitPromptDesc,
        'benefit': benefit,
        'occasion': occasion,
        'affiliateUrl': affiliateUrl,
        'stage': stage.name,
        'dateTag': dateTag,
      };

  factory FashionProduct.fromJson(Map<String, dynamic> json) => FashionProduct(
        code: json['code'] as String? ?? 'PRD001',
        name: json['name'] as String? ?? 'Dress Floral Korea',
        category: json['category'] as String? ?? 'Dress',
        priceIdr: (json['priceIdr'] as num?)?.toInt() ?? 85000,
        bioNo: (json['bioNo'] as num?)?.toInt() ?? 1,
        outfitPromptDesc: json['outfitPromptDesc'] as String? ??
            'lavender floral summer dress with puff sleeves and subtle ruffles',
        benefit: json['benefit'] as String? ?? 'Bahannya jatuh, adem & gak nerawang',
        occasion: json['occasion'] as String? ?? 'kondangan / hangout',
        affiliateUrl: json['affiliateUrl'] as String? ?? '',
        stage: PipelineStage.fromString(json['stage'] as String?),
        dateTag: json['dateTag'] as String? ?? todayTag(),
      );

  static String todayTag() {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}$m$d';
  }

  static List<FashionProduct> seedDefaults() {
    final tag = todayTag();
    return [
      FashionProduct(
        code: 'PRD001',
        name: 'Dress Floral Korea',
        category: 'Dress',
        priceIdr: 85000,
        bioNo: 12,
        outfitPromptDesc: 'lavender floral summer dress with puff sleeves and subtle ruffles',
        benefit: 'Bahannya jatuh, adem & gak nerawang',
        occasion: 'kondangan / hangout',
        affiliateUrl: 'https://vt.tiktok.com/example-prd001',
        stage: PipelineStage.motionReady,
        dateTag: tag,
      ),
      FashionProduct(
        code: 'PRD002',
        name: 'Pastel Blazer Dress',
        category: 'Outer & Dress',
        priceIdr: 119000,
        bioNo: 13,
        outfitPromptDesc: 'light blue pastel tailored blazer dress with gold buttons',
        benefit: 'Cutting-an rapi bikin look auto jenjang & elegan',
        occasion: 'ngantor / semi-formal',
        affiliateUrl: 'https://vt.tiktok.com/example-prd002',
        stage: PipelineStage.modelReady,
        dateTag: tag,
      ),
      FashionProduct(
        code: 'PRD003',
        name: 'Batik Modern Lengan Lace',
        category: 'Kondangan',
        priceIdr: 135000,
        bioNo: 14,
        outfitPromptDesc: 'traditional modern purple batik midi dress with delicate lace sleeves',
        benefit: 'Motif eksklusif, lace halus & nyaman seharian',
        occasion: 'kondangan / wisuda',
        affiliateUrl: 'https://vt.tiktok.com/example-prd003',
        stage: PipelineStage.planned,
        dateTag: tag,
      ),
    ];
  }
}

class DayChecklistItem {
  final int day;
  final int week;
  final String theme;
  final int targetVideos;
  final bool slot1Done;
  final bool slot2Done;
  final bool slot3Done;
  final String note;

  const DayChecklistItem({
    required this.day,
    required this.week,
    required this.theme,
    required this.targetVideos,
    required this.slot1Done,
    required this.slot2Done,
    required this.slot3Done,
    required this.note,
  });

  bool get isCompleted {
    final count = (slot1Done ? 1 : 0) + (slot2Done ? 1 : 0) + (slot3Done ? 1 : 0);
    return count >= targetVideos;
  }

  int get completedSlots => (slot1Done ? 1 : 0) + (slot2Done ? 1 : 0) + (slot3Done ? 1 : 0);

  DayChecklistItem copyWith({
    bool? slot1Done,
    bool? slot2Done,
    bool? slot3Done,
  }) {
    return DayChecklistItem(
      day: day,
      week: week,
      theme: theme,
      targetVideos: targetVideos,
      slot1Done: slot1Done ?? this.slot1Done,
      slot2Done: slot2Done ?? this.slot2Done,
      slot3Done: slot3Done ?? this.slot3Done,
      note: note,
    );
  }

  Map<String, dynamic> toJson() => {
        'day': day,
        'week': week,
        'theme': theme,
        'targetVideos': targetVideos,
        'slot1Done': slot1Done,
        'slot2Done': slot2Done,
        'slot3Done': slot3Done,
        'note': note,
      };

  factory DayChecklistItem.fromJson(Map<String, dynamic> json) => DayChecklistItem(
        day: (json['day'] as num).toInt(),
        week: (json['week'] as num).toInt(),
        theme: json['theme'] as String? ?? '',
        targetVideos: (json['targetVideos'] as num?)?.toInt() ?? 2,
        slot1Done: json['slot1Done'] as bool? ?? false,
        slot2Done: json['slot2Done'] as bool? ?? false,
        slot3Done: json['slot3Done'] as bool? ?? false,
        note: json['note'] as String? ?? '',
      );

  static List<DayChecklistItem> seed30Days() {
    return List.generate(30, (idx) {
      final day = idx + 1;
      final week = ((day - 1) ~/ 7) + 1;
      final clampedWeek = week > 4 ? 4 : week;
      final isEval = day == 7 || day == 14 || day == 21 || day == 30;
      final target = clampedWeek == 1 ? 2 : (day == 14 ? 2 : 3);
      final theme = switch (clampedWeek) {
        1 => isEval ? 'Evaluasi Minggu 1' : 'Pondasi & Validasi Format',
        2 => isEval ? 'Evaluasi Minggu 2' : 'Skalasi Variasi Hook & Audio',
        3 => isEval ? 'Evaluasi Minggu 3' : 'Ekspansi Katalog & Batching',
        _ => isEval ? 'Evaluasi Bulanan' : 'Optimasi Konversi & Scaling',
      };
      final note = switch (clampedWeek) {
        1 => 'Uji 3 tipe hook pada 5 baju terlaris & 5 referensi gerakan.',
        2 => 'Gunakan produk pemenang Minggu 1 + sound speed-up tren baru.',
        3 => 'Tambah SKU baru & render batch Kling/PixVerse setiap 2 hari.',
        _ => 'Fokus 70% slot upload ke SKU dengan CTR & komisi tertinggi.',
      };
      return DayChecklistItem(
        day: day,
        week: clampedWeek,
        theme: theme,
        targetVideos: target,
        slot1Done: false,
        slot2Done: false,
        slot3Done: false,
        note: note,
      );
    });
  }

  static String encodeList(List<DayChecklistItem> items) =>
      jsonEncode(items.map((e) => e.toJson()).toList());
}
