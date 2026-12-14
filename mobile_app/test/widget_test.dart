import 'package:flutter_test/flutter_test.dart';
import 'package:fashion_motion_studio/main.dart';
import 'package:fashion_motion_studio/models/studio_models.dart';
import 'package:fashion_motion_studio/services/prompt_copy_generator.dart';

void main() {
  test('FashionProduct generates systematic filenames and formatted price', () {
    final p = FashionProduct(
      code: 'PRD001',
      name: 'Dress Floral Korea',
      category: 'Dress',
      priceIdr: 85000,
      bioNo: 12,
      outfitPromptDesc: 'lavender floral summer dress',
      benefit: 'Bahannya jatuh & adem',
      occasion: 'hangout',
      affiliateUrl: '',
      stage: PipelineStage.planned,
      dateTag: '20261214',
    );
    expect(p.formattedPrice, 'Rp85.000');
    expect(p.baseId, '20261214_PRD001_DressFloralKorea_BIO12');
    expect(p.finalFilename, '20261214_PRD001_DressFloralKorea_BIO12_final.mp4');
  });

  test('PromptCopyGenerator builds Tahap 1, Tahap 2, and Copywriting pack', () {
    final p = FashionProduct.seedDefaults().first;
    final imgPrompt = PromptCopyGenerator.buildStage1ImagePrompt(
      outfitDesc: p.outfitPromptDesc,
      roomPreset: PromptCopyGenerator.roomPresets.first,
      modelPreset: PromptCopyGenerator.modelPresets.first,
    );
    final motPrompt = PromptCopyGenerator.buildStage2MotionPrompt(
      outfitDesc: p.outfitPromptDesc,
    );
    final copy = PromptCopyGenerator.buildCopywriting(p);

    expect(imgPrompt.contains('lavender floral summer dress'), isTrue);
    expect(motPrompt.contains('aspect ratio'), isTrue);
    expect(copy.hooks.length, 5);
    expect(copy.captions.length, 3);
  });

  testWidgets('Motion Fashion Studio renders main navigation tabs', (tester) async {
    await tester.pumpWidget(const FashionMotionStudioApp());
    expect(find.text('Motion Fashion Studio'), findsOneWidget);
    expect(find.text('Produk'), findsOneWidget);
    expect(find.text('Prompt AI'), findsOneWidget);
    expect(find.text('Copy & 9:16'), findsOneWidget);
    expect(find.text('30 Hari & Ref'), findsOneWidget);
  });
}
