import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/studio_models.dart';

class ProductsScreen extends StatelessWidget {
  final List<FashionProduct> products;
  final int selectedIndex;
  final ValueChanged<int> onSelectProduct;
  final ValueChanged<FashionProduct> onSaveProduct;
  final ValueChanged<int> onDeleteProduct;

  const ProductsScreen({
    super.key,
    required this.products,
    required this.selectedIndex,
    required this.onSelectProduct,
    required this.onSaveProduct,
    required this.onDeleteProduct,
  });

  void _copyText(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin: $value'), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _openProductSheet(BuildContext context, {FashionProduct? existing}) async {
    final codeCtrl = TextEditingController(
      text: existing?.code ?? 'PRD${(products.length + 1).toString().padLeft(3, '0')}',
    );
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Dress');
    final priceCtrl = TextEditingController(text: (existing?.priceIdr ?? 89000).toString());
    final bioCtrl = TextEditingController(text: (existing?.bioNo ?? 15).toString());
    final outfitCtrl = TextEditingController(
      text: existing?.outfitPromptDesc ??
          'pastel pink midi dress with puff sleeves and soft chiffon fabric',
    );
    final benefitCtrl = TextEditingController(
      text: existing?.benefit ?? 'Bahannya jatuh, adem & gak nerawang',
    );
    final occasionCtrl = TextEditingController(text: existing?.occasion ?? 'kondangan / hangout');
    final urlCtrl = TextEditingController(text: existing?.affiliateUrl ?? '');
    var stage = existing?.stage ?? PipelineStage.planned;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      existing == null ? 'Tambah Produk Affiliate' : 'Edit Produk ${existing.code}',
                      style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: codeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Kode SKU',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: catCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Kategori',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Produk (cth: Dress Floral Korea)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Harga (Rp)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: bioCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'No. Bio',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: outfitCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi Baju (English untuk Prompt AI)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: benefitCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Keunggulan Produk (Teks Tengah)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: occasionCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Cocok Untuk Acara',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: urlCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Link Affiliate (Opsional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PipelineStage>(
                      initialValue: stage,
                      decoration: const InputDecoration(
                        labelText: 'Status Pipeline',
                        border: OutlineInputBorder(),
                      ),
                      items: PipelineStage.values
                          .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setSheetState(() => stage = v);
                      },
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) return;
                        final saved = FashionProduct(
                          code: codeCtrl.text.trim().toUpperCase(),
                          name: nameCtrl.text.trim(),
                          category: catCtrl.text.trim().isEmpty ? 'Fashion' : catCtrl.text.trim(),
                          priceIdr: int.tryParse(priceCtrl.text.trim()) ?? 85000,
                          bioNo: int.tryParse(bioCtrl.text.trim()) ?? 1,
                          outfitPromptDesc: outfitCtrl.text.trim(),
                          benefit: benefitCtrl.text.trim(),
                          occasion: occasionCtrl.text.trim(),
                          affiliateUrl: urlCtrl.text.trim(),
                          stage: stage,
                          dateTag: existing?.dateTag ?? FashionProduct.todayTag(),
                        );
                        onSaveProduct(saved);
                        Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.save_rounded),
                      label: const Text('Simpan Produk'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final readyCount = products
        .where((p) => p.stage == PipelineStage.finalReady || p.stage == PipelineStage.uploaded)
        .length;

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primaryContainer, cs.secondaryContainer],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pipeline Produk & Penamaan Otomatis',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onPrimaryContainer,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pilih produk aktif untuk menyinkronkan Prompt AI, Copywriting, dan penamaan file sistematis.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onPrimaryContainer.withValues(alpha: 0.85),
                      ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatPill(label: 'Total SKU', value: '${products.length}'),
                    const SizedBox(width: 10),
                    _StatPill(label: 'Siap / Tayang', value: '$readyCount'),
                    const SizedBox(width: 10),
                    _StatPill(
                      label: 'Aktif',
                      value: products.isEmpty ? '-' : products[selectedIndex].code,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(products.length, (index) {
            final p = products[index];
            final isSelected = index == selectedIndex;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isSelected ? cs.primary : cs.outlineVariant.withValues(alpha: 0.5),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelectProduct(index),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isSelected ? cs.primary : cs.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${p.code} • Bio #${p.bioNo}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(p.stage.label, style: const TextStyle(fontSize: 11)),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            onPressed: () => _openProductSheet(context, existing: p),
                            tooltip: 'Edit produk',
                          ),
                          if (products.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => onDeleteProduct(index),
                              tooltip: 'Hapus produk',
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            p.formattedPrice,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: cs.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${p.category} • ${p.benefit}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        dense: true,
                        title: Text(
                          'Penamaan File Sistematis (${p.baseId})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        children: [
                          _FileRow(
                            folder: '01_foto_model',
                            filename: p.modelFilename,
                            onCopy: () => _copyText(context, 'Nama File Model', p.modelFilename),
                          ),
                          _FileRow(
                            folder: '02_video_referensi',
                            filename: p.refFilename,
                            onCopy: () => _copyText(context, 'Nama File Ref', p.refFilename),
                          ),
                          _FileRow(
                            folder: '03_ai_motion_control',
                            filename: p.motionFilename,
                            onCopy: () => _copyText(context, 'Nama File Motion', p.motionFilename),
                          ),
                          _FileRow(
                            folder: '04_final_edits',
                            filename: p.finalFilename,
                            onCopy: () => _copyText(context, 'Nama File Final', p.finalFilename),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProductSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah SKU'),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: cs.surface.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 2),
            Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  final String folder;
  final String filename;
  final VoidCallback onCopy;

  const _FileRow({
    required this.folder,
    required this.filename,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(folder, style: Theme.of(context).textTheme.labelSmall),
                Text(
                  filename,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 18),
            onPressed: onCopy,
            tooltip: 'Salin nama file',
          ),
        ],
      ),
    );
  }
}
