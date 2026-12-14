import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/studio_models.dart';
import '../services/native_bridge.dart';
import '../services/prompt_copy_generator.dart';

class PromptStudioScreen extends StatefulWidget {
  final FashionProduct product;

  const PromptStudioScreen({super.key, required this.product});

  @override
  State<PromptStudioScreen> createState() => _PromptStudioScreenState();
}

class _PromptStudioScreenState extends State<PromptStudioScreen> {
  int _roomIdx = 0;
  int _modelIdx = 0;
  late TextEditingController _outfitCtrl;

  @override
  void initState() {
    super.initState();
    _outfitCtrl = TextEditingController(text: widget.product.outfitPromptDesc);
  }

  @override
  void didUpdateWidget(covariant PromptStudioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.code != widget.product.code ||
        oldWidget.product.outfitPromptDesc != widget.product.outfitPromptDesc) {
      _outfitCtrl.text = widget.product.outfitPromptDesc;
    }
  }

  @override
  void dispose() {
    _outfitCtrl.dispose();
    super.dispose();
  }

  void _copyPrompt(String label, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke clipboard!')),
    );
  }

  Future<void> _launchTool(String name, String url) async {
    try {
      await NativeBridge.openUrl(url);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat membuka $name ($url)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stage1Prompt = PromptCopyGenerator.buildStage1ImagePrompt(
      outfitDesc: _outfitCtrl.text,
      roomPreset: PromptCopyGenerator.roomPresets[_roomIdx],
      modelPreset: PromptCopyGenerator.modelPresets[_modelIdx],
    );

    final bgShort = switch (_roomIdx) {
      0 => 'pink room background',
      1 => 'bright Korean aesthetic bedroom background',
      _ => 'cream boutique fitting room background',
    };
    final stage2Prompt = PromptCopyGenerator.buildStage2MotionPrompt(
      outfitDesc: _outfitCtrl.text,
      backgroundNote: bgShort,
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
                  'Kustomisasi Model & Ruangan (${widget.product.name})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _outfitCtrl,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Detail Baju / Outfit (English)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _modelIdx,
                  decoration: const InputDecoration(
                    labelText: 'Gaya Model Konsisten',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Model Kuncir Ponytail (Default)')),
                    DropdownMenuItem(value: 1, child: Text('Model Rambut Wavy Chic')),
                    DropdownMenuItem(value: 2, child: Text('Model Hijab Pastel')),
                  ],
                  onChanged: (v) => setState(() => _modelIdx = v ?? 0),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: _roomIdx,
                  decoration: const InputDecoration(
                    labelText: 'Latar Ruangan (9:16)',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Pastel Pink Aesthetic Room')),
                    DropdownMenuItem(value: 1, child: Text('Minimalist White Korean Studio')),
                    DropdownMenuItem(value: 2, child: Text('Chic Boutique Fitting Room')),
                  ],
                  onChanged: (v) => setState(() => _roomIdx = v ?? 0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _PromptCard(
          badge: 'TAHAP 1 • AI IMAGE GENERATOR',
          title: 'Prompt Foto Model & Outfit (Flux / Midjourney)',
          prompt: stage1Prompt,
          onCopy: () => _copyPrompt('Prompt Tahap 1', stage1Prompt),
          onShare: () => NativeBridge.shareText(stage1Prompt, subject: 'Prompt Foto Model'),
        ),
        const SizedBox(height: 14),
        _PromptCard(
          badge: 'TAHAP 2 • AI MOTION CONTROL',
          title: 'Prompt Motion Transfer (Kling AI / PixVerse / Luma)',
          prompt: stage2Prompt,
          onCopy: () => _copyPrompt('Prompt Tahap 2', stage2Prompt),
          onShare: () => NativeBridge.shareText(stage2Prompt, subject: 'Prompt Motion Control'),
        ),
        const SizedBox(height: 14),
        Text(
          'Buka AI Generator',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.movie_creation_outlined, size: 18),
              label: const Text('Kling AI'),
              onPressed: () => _launchTool('Kling AI', 'https://klingai.com'),
            ),
            ActionChip(
              avatar: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text('PixVerse'),
              onPressed: () => _launchTool('PixVerse', 'https://app.pixverse.ai'),
            ),
            ActionChip(
              avatar: const Icon(Icons.videocam_outlined, size: 18),
              label: const Text('Luma Dream Machine'),
              onPressed: () => _launchTool('Luma', 'https://lumalabs.ai/dream-machine'),
            ),
            ActionChip(
              avatar: const Icon(Icons.cut_outlined, size: 18),
              label: const Text('CapCut'),
              onPressed: () => _launchTool('CapCut', 'https://www.capcut.com'),
            ),
          ],
        ),
      ],
    );
  }
}

class _PromptCard extends StatelessWidget {
  final String badge;
  final String title;
  final String prompt;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  const _PromptCard({
    required this.badge,
    required this.title,
    required this.prompt,
    required this.onCopy,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.secondaryContainer,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: cs.onSecondaryContainer,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                prompt,
                style: const TextStyle(fontSize: 12.5, height: 1.45),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Bagikan'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: const Text('Salin Prompt'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
