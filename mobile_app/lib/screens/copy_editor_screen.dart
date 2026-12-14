import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/studio_models.dart';
import '../services/native_bridge.dart';
import '../services/prompt_copy_generator.dart';

class CopyEditorScreen extends StatefulWidget {
  final FashionProduct product;

  const CopyEditorScreen({super.key, required this.product});

  @override
  State<CopyEditorScreen> createState() => _CopyEditorScreenState();
}

class _CopyEditorScreenState extends State<CopyEditorScreen> {
  int _hookIdx = 0;
  int _midIdx = 0;
  int _ctaIdx = 0;
  double _previewSecond = 1.5;

  void _copy(String label, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin!'), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pack = PromptCopyGenerator.buildCopywriting(widget.product);
    final selectedHook = pack.hooks[_hookIdx % pack.hooks.length];
    final selectedMid = pack.midTexts[_midIdx % pack.midTexts.length];
    final selectedCta = pack.ctas[_ctaIdx % pack.ctas.length];

    final activeOverlayText = _previewSecond < 3.0
        ? selectedHook
        : (_previewSecond < 7.0 ? selectedMid : selectedCta);
    final activeStageLabel = _previewSecond < 3.0
        ? '0–3s • HOOK'
        : (_previewSecond < 7.0 ? '3–7s • DETAIL & SPIN' : '7–10s • CTA KERANJANG');

    final ffmpegCmd = PromptCopyGenerator.buildFfmpegCommand(
      product: widget.product,
      hook: selectedHook,
      mid: selectedMid,
      cta: selectedCta,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pratinjau Timeline 9:16 & Safe Zone TikTok',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    width: 210,
                    height: 373,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFAD0E4), Color(0xFFE7D4FA)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      border: Border.all(color: cs.primary, width: 2),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_previewSecond.toStringAsFixed(1)}s • $activeStageLabel',
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                          ),
                        ),
                        // Simulated model silhouette
                        Center(
                          child: Icon(
                            Icons.accessibility_new_rounded,
                            size: 130,
                            color: cs.primary.withValues(alpha: 0.28),
                          ),
                        ),
                        // Right-side TikTok UI safe-zone indicators
                        Positioned(
                          right: 8,
                          bottom: 66,
                          child: Column(
                            children: const [
                              Icon(Icons.favorite, color: Colors.white70, size: 22),
                              SizedBox(height: 10),
                              Icon(Icons.comment, color: Colors.white70, size: 22),
                              SizedBox(height: 10),
                              Icon(Icons.share, color: Colors.white70, size: 22),
                            ],
                          ),
                        ),
                        // Active text overlay positioned by timeline segment
                        Positioned(
                          left: 14,
                          right: 36,
                          top: _previewSecond < 3.0 ? 52 : null,
                          bottom: _previewSecond >= 3.0 ? (_previewSecond < 7.0 ? 86 : 62) : null,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: _previewSecond >= 7.0
                                  ? const Color(0xFFFFD700)
                                  : Colors.black.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              activeOverlayText,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: _previewSecond >= 7.0 ? Colors.black : Colors.white,
                              ),
                            ),
                          ),
                        ),
                        // Simulated yellow basket badge
                        Positioned(
                          left: 12,
                          bottom: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.shopping_bag, size: 12, color: Colors.black),
                                const SizedBox(width: 4),
                                Text(
                                  widget.product.name,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Slider(
                  value: _previewSecond,
                  min: 0.0,
                  max: 10.0,
                  divisions: 20,
                  label: '${_previewSecond.toStringAsFixed(1)}s',
                  onChanged: (v) => setState(() => _previewSecond = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _CopyChoiceSection(
          title: '1. Pilih Hook Overlay (0–3 Detik)',
          items: pack.hooks,
          selectedIndex: _hookIdx,
          onSelect: (i) => setState(() => _hookIdx = i),
          onCopy: (txt) => _copy('Hook', txt),
        ),
        const SizedBox(height: 12),
        _CopyChoiceSection(
          title: '2. Pilih Teks Detail Produk (3–7 Detik)',
          items: pack.midTexts,
          selectedIndex: _midIdx,
          onSelect: (i) => setState(() => _midIdx = i),
          onCopy: (txt) => _copy('Teks Tengah', txt),
        ),
        const SizedBox(height: 12),
        _CopyChoiceSection(
          title: '3. Pilih Call To Action / CTA (7–10 Detik)',
          items: pack.ctas,
          selectedIndex: _ctaIdx,
          onSelect: (i) => setState(() => _ctaIdx = i),
          onCopy: (txt) => _copy('CTA', txt),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '4. Variasi Caption TikTok + Hashtag',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ...pack.captions.asMap().entries.map((entry) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.value, style: const TextStyle(fontSize: 12.5, height: 1.4)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => NativeBridge.shareText(
                                entry.value,
                                subject: 'Caption ${widget.product.name}',
                              ),
                              icon: const Icon(Icons.share_outlined, size: 16),
                              label: const Text('Share'),
                            ),
                            FilledButton.tonalIcon(
                              onPressed: () => _copy('Caption ${entry.key + 1}', entry.value),
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Salin'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perintah FFmpeg CLI (Sinkron dengan Desktop)',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: SelectableText(
                    ffmpegCmd,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: Color(0xFFB9F6CA),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () => _copy('Perintah FFmpeg', ffmpegCmd),
                    icon: const Icon(Icons.terminal_rounded, size: 18),
                    label: const Text('Salin Perintah FFmpeg'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CopyChoiceSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<String> onCopy;

  const _CopyChoiceSection({
    required this.title,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            ...items.asMap().entries.map((entry) {
              final idx = entry.key;
              final txt = entry.value;
              final isSel = idx == selectedIndex;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(
                  isSel ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: isSel ? Theme.of(context).colorScheme.primary : null,
                ),
                title: Text(txt, style: const TextStyle(fontSize: 13)),
                trailing: IconButton(
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  onPressed: () => onCopy(txt),
                ),
                onTap: () => onSelect(idx),
              );
            }),
          ],
        ),
      ),
    );
  }
}
