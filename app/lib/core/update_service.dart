import 'dart:ffi' show Abi;
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'app_settings.dart';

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
    // Android: ставит APK из последнего релиза. Windows: тихо запускает установщик.
    if (!Platform.isAndroid && !Platform.isWindows) {
      return const UpdateCheckResult(
        error: 'Автообновление работает на Android и Windows.',
      );
    }
    final client = http.Client();
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;
      final currentBuild = int.tryParse(packageInfo.buildNumber) ?? 0;

      if (Platform.isWindows) {
        return await _checkWindows(client, currentVersion, currentBuild);
      }

      final uri = Uri.parse(
        'https://github.com/$repoOwner/$repoName/releases/latest',
      );
      final req = http.Request('GET', uri)
        ..followRedirects = false
        ..headers['User-Agent'] = 'ZhurnalPropuskovApp/$currentVersion';

      final res = await client.send(req).timeout(const Duration(seconds: 10));
      if (res.statusCode == 403 || res.statusCode == 429) {
        return UpdateCheckResult(
          error: 'GitHub временно ограничил запросы (${res.statusCode}). Попробуйте позже.',
        );
      }

      final location = res.headers['location'] ?? '';
      if (location.isEmpty || !location.contains('/releases/tag/')) {
        return const UpdateCheckResult(update: null);
      }

      final rawTag = location.split('/releases/tag/').last.split('?').first;
      final tagName = Uri.decodeComponent(rawTag).trim();
      final cleanTag = tagName.startsWith('v') ? tagName.substring(1) : tagName;

      final parts = cleanTag.split('+');
      final remoteVersion = parts[0];
      final remoteBuild = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

      if (!_isNewer(
        remoteVersion,
        remoteBuild,
        currentVersion,
        currentBuild,
      )) {
        return const UpdateCheckResult(update: null);
      }

      final encodedTag = Uri.encodeComponent(tagName);
      final apkUrl =
          'https://github.com/$repoOwner/$repoName/releases/download/$encodedTag/zhurnal-native-v$remoteVersion-$remoteBuild${_abiSuffix()}.apk';

      return UpdateCheckResult(
        update: UpdateInfo(
          tagName: tagName,
          versionName: remoteVersion,
          buildNumber: remoteBuild,
          apkUrl: apkUrl,
          releaseNotes:
              'Доступна новая версия ${prettyVersion(remoteVersion)}, сборка $remoteBuild.',
        ),
      );
    } catch (e) {
      return UpdateCheckResult(
        error: 'Ошибка проверки обновлений: $e',
      );
    } finally {
      client.close();
    }
  }

  /// Суффикс APK под процессор телефона (см. flutter.yml). Для прочих
  /// архитектур — пустой: скачивается общий APK.
  static String _abiSuffix() {
    final abi = Abi.current();
    if (abi == Abi.androidArm64) return '-arm64';
    if (abi == Abi.androidArm) return '-armv7';
    return '';
  }

  /// Windows: рабочий процесс windows.yml держит релиз `win-latest` с файлами
  /// version.txt (например `27.4.12+12`) и zhurnal-setup.exe. Скачивание идёт по
  /// github.com/.../releases/download, поэтому api.github.com и его лимиты не нужны.
  static const String _winBase =
      'https://github.com/$repoOwner/$repoName/releases/download/win-latest';

  static Future<UpdateCheckResult> _checkWindows(
    http.Client client,
    String currentVersion,
    int currentBuild,
  ) async {
    final res = await client
        .get(
          Uri.parse('$_winBase/version.txt'),
          headers: {'User-Agent': 'ZhurnalPropuskovApp/$currentVersion'},
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode == 404) {
      return const UpdateCheckResult(update: null);
    }
    if (res.statusCode == 403 || res.statusCode == 429) {
      return UpdateCheckResult(
        error: 'GitHub временно ограничил запросы (${res.statusCode}). Попробуйте позже.',
      );
    }
    if (res.statusCode != 200) {
      return UpdateCheckResult(error: 'Не удалось проверить обновления (HTTP ${res.statusCode}).');
    }
    final tag = res.body.trim();
    final clean = tag.startsWith('v') ? tag.substring(1) : tag;
    final parts = clean.split('+');
    final remoteVersion = parts[0];
    final remoteBuild = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    if (!_isNewer(remoteVersion, remoteBuild, currentVersion, currentBuild)) {
      return const UpdateCheckResult(update: null);
    }
    return UpdateCheckResult(
      update: UpdateInfo(
        tagName: tag,
        versionName: remoteVersion,
        buildNumber: remoteBuild,
        apkUrl: '$_winBase/zhurnal-setup.exe',
        releaseNotes: 'Доступна новая версия ${prettyVersion(remoteVersion)}, сборка $remoteBuild. '
            'Установка пройдёт автоматически, приложение перезапустится.',
      ),
    );
  }

  /// Проверяет последний релиз через редирект github.com/releases/latest
  /// (не использует api.github.com, поэтому не упирается в лимит 403).
  static Future<UpdateInfo?> checkForUpdate() async {
    final detailed = await checkDetailed();
    return detailed.update;
  }

  static bool _isNewer(
    String remoteVer,
    int remoteBuild,
    String localVer,
    int localBuild,
  ) {
    final rParts =
        remoteVer.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final lParts =
        localVer.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final maxLen =
        rParts.length > lParts.length ? rParts.length : lParts.length;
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

    final client = http.Client();
    IOSink? sink;
    try {
      // Android: контрольная сумма лежит рядом с APK в релизе (<apk>.sha256).
      String? expectedHash;
      if (!Platform.isWindows) {
        final hashRes = await client
            .get(
              Uri.parse('${widget.info.apkUrl}.sha256'),
              headers: {'User-Agent': 'ZhurnalPropuskovApp'},
            )
            .timeout(const Duration(seconds: 15));
        if (hashRes.statusCode != 200) {
          throw Exception('нет контрольной суммы (HTTP ${hashRes.statusCode})');
        }
        expectedHash = hashRes.body.trim().split(RegExp(r'\s+')).first.toLowerCase();
        if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(expectedHash)) {
          throw Exception('контрольная сумма в неверном формате');
        }
      }
      final request = http.Request('GET', Uri.parse(widget.info.apkUrl));
      request.headers['User-Agent'] = 'ZhurnalPropuskovApp';
      final response =
          await client.send(request).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }

      final totalBytes = response.contentLength ?? 0;
      int receivedBytes = 0;

      final dir = await getTemporaryDirectory();
      final isWin = Platform.isWindows;
      final file = File(isWin
          ? '${dir.path}\\zhurnal-setup-update.exe'
          : '${dir.path}/update_${widget.info.tagName}.apk');
      sink = file.openWrite();

      // Если 30 секунд не приходит ни байта, это обрыв: не висим вечно.
      await for (final chunk
          in response.stream.timeout(const Duration(seconds: 30))) {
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
      sink = null;

      if (expectedHash != null) {
        final actual = (await sha256.bind(file.openRead()).first).toString();
        if (actual != expectedHash) {
          try {
            await file.delete();
          } catch (_) {}
          throw Exception('файл повреждён или подменён (контрольная сумма не совпала)');
        }
      }

      if (!mounted) return;
      Navigator.of(context).pop();

      if (isWin) {
        // Тихая установка поверх старой версии (тот же AppId), потом установщик
        // сам запускает новую версию (см. windows-installer.iss).
        await Process.start(
          file.path,
          ['/SILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/CLOSEAPPLICATIONS'],
          mode: ProcessStartMode.detached,
        );
        exit(0);
      }

      await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = 'Не удалось скачать обновление: $e';
        });
      }
    } finally {
      try {
        await sink?.close();
      } catch (_) {}
      client.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Dialog(
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [cs.primary, cs.tertiary],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.onPrimary.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.system_update_alt, color: cs.onPrimary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Доступно обновление',
                          style: text.titleMedium?.copyWith(
                            color: cs.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Версия ${prettyVersion(widget.info.versionName)}',
                          style: text.bodyMedium?.copyWith(
                            color: cs.onPrimary.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.info.releaseNotes.isNotEmpty)
                    Text(
                      widget.info.releaseNotes,
                      style: text.bodyMedium?.copyWith(height: 1.4),
                    ),
                  if (_downloading) ...[
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                          value: _progress, minHeight: 8),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _progress != null
                          ? 'Загрузка: ${(_progress! * 100).toStringAsFixed(0)}%'
                          : 'Загрузка...',
                      style: text.bodySmall,
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(color: cs.error),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Row(
                children: [
                  if (!_downloading)
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Позже'),
                      ),
                    ),
                  if (!_downloading) const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: _downloading ? null : _downloadAndInstall,
                      child: const Text('Обновить'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
