import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

class UpdateInfo {
  final String tagName;
  final String versionName;
  final int buildNumber;
  final String apkUrl;
  final String releaseNotes;

  UpdateInfo({
    required this.tagName,
    required this.versionName,
    required this.buildNumber,
    required this.apkUrl,
    required this.releaseNotes,
  });
}

class UpdateCheckResult {
  final UpdateInfo? update;
  final String? error;
  const UpdateCheckResult({this.update, this.error});
}

class UpdateService {
  static const String repoOwner = 'Imgrut23';
  static const String repoName = 'propuski_journal-tg';

  static Future<UpdateCheckResult> checkDetailed() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      final uri = Uri.parse(
        'https://api.github.com/repos/$repoOwner/$repoName/releases/latest',
      );
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'ZhurnalPropuskovApp/$currentVersion',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return UpdateCheckResult(error: 'GitHub API: HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final tagName = (data['tag_name'] as String? ?? '').trim();
      final cleanTag = tagName.startsWith('v') ? tagName.substring(1) : tagName;

      // Парсим формат "0.4.0+15"
      final parts = cleanTag.split('+');
      final remoteVersion = parts[0];
      final remoteBuild = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      if (!_isNewer(
        remoteVersion,
        remoteBuild,
        currentVersion,
        currentBuild,
      )) {
        return const UpdateCheckResult();
      }

      final assets = (data['assets'] as List<dynamic>? ?? []);
      String? apkDownloadUrl;
      for (final asset in assets) {
        final name = asset['name'] as String? ?? '';
        if (name.endsWith('.apk')) {
          apkDownloadUrl = asset['browser_download_url'] as String?;
          break;
        }
      }

      if (apkDownloadUrl == null) {
        return const UpdateCheckResult(error: 'В релизе не найден .apk файл');
      }

      return UpdateCheckResult(
        update: UpdateInfo(
          tagName: tagName,
          versionName: remoteVersion,
          buildNumber: remoteBuild,
          apkUrl: apkDownloadUrl,
          releaseNotes: (data['body'] as String? ?? '').trim(),
        ),
      );
    } catch (e) {
      return UpdateCheckResult(error: 'Ошибка сети: $e');
    }
  }

  static Future<UpdateInfo?> checkForUpdate() async {
    final res = await checkDetailed();
    return res.update;
  }

  static bool _isNewer(
    String remoteVer,
    int remoteBuild,
    String localVer,
    int localBuild,
  ) {
    final rParts = remoteVer.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final lParts = localVer.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final maxLen = rParts.length > lParts.length ? rParts.length : lParts.length;
    for (int i = 0; i < maxLen; i++) {
      final r = i < rParts.length ? rParts[i] : 0;
      final l = i < lParts.length ? lParts[i] : 0;
      if (r > l) return true;
      if (r < l) return false;
    }
    return remoteBuild > localBuild;
  }

  static Future<void> showUpdateDialogIfAvailable(BuildContext context) async {
    final info = await checkForUpdate();
    if (info == null || !context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _UpdateDialog(info: info),
    );
  }
}

class _UpdateDialog extends StatefulWidget {
  final UpdateInfo info;
  const _UpdateDialog({required this.info});

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _downloading = false;
  double? _progress;
  String? _error;

  Future<void> _downloadAndInstall() async {
    setState(() {
      _downloading = true;
      _progress = 0;
      _error = null;
    });

    try {
      final client = http.Client();
      final request = http.Request('GET', Uri.parse(widget.info.apkUrl));
      request.headers['User-Agent'] = 'ZhurnalPropuskovApp';
      final response = await client.send(request);

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final totalBytes = response.contentLength ?? 0;
      int receivedBytes = 0;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/update_${widget.info.tagName}.apk');
      final sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (totalBytes > 0 && mounted) {
          setState(() {
            _progress = receivedBytes / totalBytes;
          });
        }
      }

      await sink.flush();
      await sink.close();
      client.close();

      if (!mounted) return;
      Navigator.of(context).pop();

      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );
      if (result.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Установщик: ${result.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = 'Не удалось скачать обновление: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Доступно обновление ${widget.info.tagName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.info.releaseNotes.isNotEmpty) ...[
            Text(
              widget.info.releaseNotes,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
          ],
          if (_downloading) ...[
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 8),
            Text(
              _progress != null
                  ? 'Загрузка: ${(_progress! * 100).toStringAsFixed(0)}%'
                  : 'Загрузка APK...',
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      actions: [
        if (!_downloading)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Позже'),
          ),
        FilledButton(
          onPressed: _downloading ? null : _downloadAndInstall,
          child: const Text('Обновить'),
        ),
      ],
    );
  }
}
