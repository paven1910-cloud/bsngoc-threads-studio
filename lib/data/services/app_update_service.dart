import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.apkUrl,
    required this.changelog,
  });

  final int versionCode;
  final String versionName;
  final String apkUrl;
  final String changelog;

  bool get isNewer => versionCode > AppUpdateService.currentVersionCode;
}

class AppUpdateService {
  static const int currentVersionCode = 9;
  static const String currentVersionName = '1.3.1';
  static const String defaultFeedUrl =
      'https://raw.githubusercontent.com/paven1910-cloud/bsngoc-threads-studio/releases/latest.json';
  static const _channel = MethodChannel('com.bsngocyhgt/updater');

  /// Checks a remote `latest.json` manifest (or direct `.apk` link) for updates.
  static Future<AppUpdateInfo> checkForUpdate(String feedUrl) async {
    final trimmed = feedUrl.trim().isEmpty ? defaultFeedUrl : feedUrl.trim();

    final uri = Uri.tryParse(trimmed);
    if (uri == null || !(uri.isScheme('https') || uri.isScheme('http'))) {
      throw Exception('Đường dẫn cập nhật không hợp lệ.');
    }

    if (trimmed.toLowerCase().endsWith('.apk')) {
      return AppUpdateInfo(
        versionCode: currentVersionCode + 1,
        versionName: 'Bản mới từ link trực tiếp',
        apkUrl: trimmed,
        changelog:
            'Tải trực tiếp và mở trình cài đặt cập nhật đè lên app hiện tại.',
      );
    }

    // Cache-bust GitHub CDN so newly pushed releases are detected immediately.
    final bustUri = uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        't': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    );
    final res = await http.get(bustUri).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Không đọc được thông tin cập nhật (HTTP ${res.statusCode}).');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return AppUpdateInfo(
      versionCode: (data['versionCode'] as num?)?.toInt() ?? 0,
      versionName: (data['versionName'] as String?) ?? '',
      apkUrl: (data['apkUrl'] as String?) ?? '',
      changelog: (data['changelog'] as String?) ?? '',
    );
  }

  static Future<String> downloadAndInstallApk(
    String apkUrl, {
    required void Function(double progress) onProgress,
  }) async {
    final uri = Uri.parse(apkUrl.trim());
    final client = http.Client();
    try {
      final request = http.Request('GET', uri);
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw Exception('Không tải được file cập nhật (HTTP ${response.statusCode}).');
      }

      final cacheDir = await getTemporaryDirectory();
      final updatesDir = Directory('${cacheDir.path}/updates');
      if (!await updatesDir.exists()) {
        await updatesDir.create(recursive: true);
      }
      final outFile = File('${updatesDir.path}/bsngoc_update.apk');
      final sink = outFile.openWrite();

      final totalBytes = response.contentLength ?? 0;
      var receivedBytes = 0;

      await for (final chunk in response.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0) {
          onProgress((receivedBytes / totalBytes).clamp(0.0, 1.0));
        }
      }

      await sink.flush();
      await sink.close();
      onProgress(1.0);

      final result = await _channel.invokeMethod<String>('installApk', {
        'filePath': outFile.path,
      });
      return result ?? 'LAUNCHED';
    } finally {
      client.close();
    }
  }
}
