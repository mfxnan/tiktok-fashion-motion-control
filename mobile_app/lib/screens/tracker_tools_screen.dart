import 'package:material_ui/material_ui.dart';

import '../models/studio_models.dart';
import '../services/native_bridge.dart';

class TrackerToolsScreen extends StatefulWidget {
  final List<DayChecklistItem> checklist;
  final ValueChanged<DayChecklistItem> onUpdateDay;

  const TrackerToolsScreen({
    super.key,
    required this.checklist,
    required this.onUpdateDay,
  });

  @override
  State<TrackerToolsScreen> createState() => _TrackerToolsScreenState();
}

class _TrackerToolsScreenState extends State<TrackerToolsScreen> {
  int _selectedWeek = 0; // 0 = All, 1..4 = Week
  final _urlCtrl = TextEditingController();
  bool _loading = false;
  TikTokVideoInfo? _fetchedInfo;
  String? _errorMsg;

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkVideo() async {
    setState(() {
      _loading = true;
      _errorMsg = null;
      _fetchedInfo = null;
    });
    try {
      final info = await TikTokDownloaderService.fetchNoWatermark(_urlCtrl.text);
      if (!mounted) return;
      setState(() => _fetchedInfo = info);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMsg = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _downloadToDevice(TikTokVideoInfo info) async {
    final safeAuthor = info.author.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final filename = 'ref_${safeAuthor}_${DateTime.now().millisecondsSinceEpoch}.mp4';
    try {
      await NativeBridge.downloadVideo(info.playUrl, filename);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mengunduh ke Downloads/MotionControlRefs/$filename')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memulai unduhan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final completedDays = widget.checklist.where((d) => d.isCompleted).length;
    final totalVideosDone =
        widget.checklist.fold<int>(0, (sum, d) => sum + d.completedSlots);

    final filtered = _selectedWeek == 0
        ? widget.checklist
        : widget.checklist.where((d) => d.week == _selectedWeek).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        // TikTok Reference Downloader Card
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.download_for_offline_rounded, color: cs.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Unduh Video Referensi TikTok (No Watermark)',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _urlCtrl,
                  decoration: const InputDecoration(
                    hintText: 'https://www.tiktok.com/@username/video/...',
                    labelText: 'Tempel URL Video Gerakan Referensi',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _loading ? null : _checkVideo,
                    icon: _loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search_rounded),
                    label: Text(_loading ? 'Mengambil Info Video...' : 'Ambil Link Tanpa Watermark'),
                  ),
                ),
                if (_errorMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorMsg!,
                    style: TextStyle(color: cs.error, fontSize: 12),
                  ),
                ],
                if (_fetchedInfo != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@${_fetchedInfo!.author} • ${_fetchedInfo!.durationSeconds}s',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _fetchedInfo!.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.tonalIcon(
                          onPressed: () => _downloadToDevice(_fetchedInfo!),
                          icon: const Icon(Icons.save_alt_rounded),
                          label: const Text('Unduh MP4 ke Downloads'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 30-Day Consistency Tracker Header
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Target Konsistensi 30 Hari',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '$completedDays / 30 Hari',
                    style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: completedDays / 30,
                borderRadius: BorderRadius.circular(99),
                minHeight: 8,
              ),
              const SizedBox(height: 8),
              Text(
                'Total Video Diupload: $totalVideosDone video (Target: 2–3 video/hari)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Week Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final w in [0, 1, 2, 3, 4])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(w == 0 ? 'Semua (30 Hari)' : 'Minggu $w'),
                    selected: _selectedWeek == w,
                    onSelected: (_) => setState(() => _selectedWeek = w),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Daily Checklist Items
        ...filtered.map((item) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor:
                            item.isCompleted ? Colors.green : cs.secondaryContainer,
                        child: Text(
                          '${item.day}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: item.isCompleted ? Colors.white : cs.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hari ${item.day} • ${item.theme}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              item.note,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('11:30 WIB'),
                        selected: item.slot1Done,
                        onSelected: (v) => widget.onUpdateDay(item.copyWith(slot1Done: v)),
                      ),
                      FilterChip(
                        label: const Text('16:30 WIB'),
                        selected: item.slot2Done,
                        onSelected: (v) => widget.onUpdateDay(item.copyWith(slot2Done: v)),
                      ),
                      if (item.targetVideos >= 3)
                        FilterChip(
                          label: const Text('19:30 WIB'),
                          selected: item.slot3Done,
                          onSelected: (v) => widget.onUpdateDay(item.copyWith(slot3Done: v)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
