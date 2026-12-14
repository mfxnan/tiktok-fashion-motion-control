import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../models/studio_models.dart';

class NativeBridge {
  static const _channel = MethodChannel('com.fashionmotion/studio');

  static Future<String> getFilesDir() async {
    try {
      final path = await _channel.invokeMethod<String>('getFilesDir');
      if (path != null && path.isNotEmpty) return path;
    } catch (_) {}
    return Directory.systemTemp.path;
  }

  static Future<void> shareText(String text, {String subject = 'TikTok Fashion Studio'}) async {
    try {
      await _channel.invokeMethod('shareText', {'text': text, 'subject': subject});
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  static Future<void> openUrl(String url) async {
    await _channel.invokeMethod('openUrl', {'url': url});
  }

  static Future<String?> downloadVideo(String url, String filename) async {
    return _channel.invokeMethod<String>('downloadVideo', {
      'url': url,
      'filename': filename,
    });
  }
}

class StudioStorage {
  Future<File> _file(String name) async {
    final dir = await NativeBridge.getFilesDir();
    return File('$dir/$name');
  }

  Future<List<FashionProduct>> loadProducts() async {
    try {
      final f = await _file('products.json');
      if (await f.exists()) {
        final raw = await f.readAsString();
        final list = jsonDecode(raw) as List<dynamic>;
        if (list.isNotEmpty) {
          return list
              .map((e) => FashionProduct.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    final defaults = FashionProduct.seedDefaults();
    await saveProducts(defaults);
    return defaults;
  }

  Future<void> saveProducts(List<FashionProduct> products) async {
    try {
      final f = await _file('products.json');
      await f.writeAsString(jsonEncode(products.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  Future<List<DayChecklistItem>> loadChecklist() async {
    try {
      final f = await _file('checklist_30d.json');
      if (await f.exists()) {
        final raw = await f.readAsString();
        final list = jsonDecode(raw) as List<dynamic>;
        if (list.length == 30) {
          return list
              .map((e) => DayChecklistItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    final defaults = DayChecklistItem.seed30Days();
    await saveChecklist(defaults);
    return defaults;
  }

  Future<void> saveChecklist(List<DayChecklistItem> items) async {
    try {
      final f = await _file('checklist_30d.json');
      await f.writeAsString(DayChecklistItem.encodeList(items));
    } catch (_) {}
  }
}

class TikTokVideoInfo {
  final String title;
  final String author;
  final int durationSeconds;
  final String playUrl;
  final String coverUrl;

  const TikTokVideoInfo({
    required this.title,
    required this.author,
    required this.durationSeconds,
    required this.playUrl,
    required this.coverUrl,
  });
}

class TikTokDownloaderService {
  static Future<TikTokVideoInfo> fetchNoWatermark(String tiktokUrl) async {
    final trimmed = tiktokUrl.trim();
    if (trimmed.isEmpty || !trimmed.startsWith('http')) {
      throw const FormatException('Masukkan URL video TikTok yang valid (diawali https://).');
    }

    final encoded = Uri.encodeQueryComponent(trimmed);
    final apiUri = Uri.parse('https://www.tikwm.com/api/?url=$encoded&hd=1');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.getUrl(apiUri);
      req.headers.set(
        HttpHeaders.userAgentHeader,
        'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/126.0.0.0 Mobile Safari/537.36',
      );
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body) as Map<String, dynamic>;

      if (decoded['code'] != 0 || decoded['data'] is! Map<String, dynamic>) {
        final msg = decoded['msg']?.toString() ?? 'Video tidak ditemukan atau privat.';
        throw HttpException(msg);
      }

      final data = decoded['data'] as Map<String, dynamic>;
      final playUrl = (data['hdplay'] ?? data['play'] ?? '').toString();
      if (playUrl.isEmpty) {
        throw const HttpException('URL stream tanpa watermark tidak tersedia.');
      }

      final authorMap = data['author'] as Map<String, dynamic>?;
      final author = authorMap?['unique_id']?.toString() ??
          authorMap?['nickname']?.toString() ??
          'creator';

      return TikTokVideoInfo(
        title: (data['title'] ?? 'Video Referensi TikTok').toString(),
        author: author,
        durationSeconds: (data['duration'] as num?)?.toInt() ?? 0,
        playUrl: playUrl,
        coverUrl: (data['cover'] ?? '').toString(),
      );
    } finally {
      client.close();
    }
  }
}
