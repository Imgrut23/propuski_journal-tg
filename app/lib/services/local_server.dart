import 'dart:io';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:path_provider/path_provider.dart';

class LocalWebServer {
  HttpServer? _server;
  String? _rootPath;
  int get port => _server?.port ?? 0;

  static const _mimeTypes = <String, String>{
    '.html': 'text/html; charset=utf-8',
    '.htm': 'text/html; charset=utf-8',
    '.css': 'text/css; charset=utf-8',
    '.js': 'application/javascript; charset=utf-8',
    '.mjs': 'application/javascript; charset=utf-8',
    '.json': 'application/json; charset=utf-8',
    '.webmanifest': 'application/manifest+json; charset=utf-8',
    '.png': 'image/png',
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.svg': 'image/svg+xml',
    '.webp': 'image/webp',
    '.ico': 'image/x-icon',
    '.wasm': 'application/wasm',
    '.ttf': 'font/ttf',
    '.woff': 'font/woff',
    '.woff2': 'font/woff2',
    '.pfb': 'application/octet-stream',
    '.bin': 'application/octet-stream',
  };

  Future<String> start(String buildVersion) async {
    final supportDir = await getApplicationSupportDirectory();
    final wwwDir = Directory('${supportDir.path}/www_$buildVersion');
    _rootPath = wwwDir.path;

    final marker = File('${wwwDir.path}/.ready');
    if (!await marker.exists()) {
      if (await supportDir.exists()) {
        await for (final entity in supportDir.list()) {
          if (entity is Directory &&
              entity.path.contains('/www_') &&
              entity.path != wwwDir.path) {
            await entity.delete(recursive: true);
          }
        }
      }
      await wwwDir.create(recursive: true);

      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assetPaths = manifest
          .listAssets()
          .where((p) => p.startsWith('assets/www/'))
          .toList();

      for (final assetPath in assetPaths) {
        final relPath = assetPath.substring('assets/www/'.length);
        if (relPath.isEmpty || relPath.endsWith('/')) continue;
        final data = await rootBundle.load(assetPath);
        final outFile = File('${wwwDir.path}/$relPath');
        await outFile.parent.create(recursive: true);
        await outFile.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
      }
      await marker.writeAsString('ok');
    }

    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen(_handleRequest);
    return 'http://127.0.0.1:${_server!.port}/index.html';
  }

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      var reqPath = Uri.decodeComponent(request.uri.path);
      if (reqPath.isEmpty || reqPath == '/') {
        reqPath = '/index.html';
      }
      final safePath = reqPath.replaceAll('..', '');
      var file = File('$_rootPath$safePath');
      if (!await file.exists()) {
        file = File('$_rootPath/index.html');
      }

      final extIndex = file.path.lastIndexOf('.');
      final ext = extIndex != -1 ? file.path.substring(extIndex).toLowerCase() : '';
      final mime = _mimeTypes[ext] ?? 'application/octet-stream';

      request.response.headers.set('Content-Type', mime);
      request.response.headers.set('Access-Control-Allow-Origin', '*');
      await request.response.addStream(file.openRead());
      await request.response.close();
    } catch (_) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    }
  }

  Future<void> stop() async {
    await _server?.close(force: true);
  }
}
