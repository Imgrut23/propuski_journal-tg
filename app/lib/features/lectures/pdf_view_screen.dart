import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../core/theme/theme_registry.dart';

/// Просмотр PDF по страницам: листать вверх-вниз, увеличивать щипком или
/// двойным тапом. Страницы рисуются в повышенном разрешении, чтобы текст
/// и схемы оставались чёткими при увеличении.
class PdfViewScreen extends StatefulWidget {
  const PdfViewScreen({
    super.key,
    required this.file,
    required this.title,
    required this.palette,
  });

  final File file;
  final String title;
  final ThemePalette palette;

  @override
  State<PdfViewScreen> createState() => _PdfViewScreenState();
}

class _PdfViewScreenState extends State<PdfViewScreen> {
  PdfDocument? _doc;
  Object? _error;
  int _page = 0;
  bool _zoomed = false;

  // Android открывает только одну страницу PDF за раз — рисуем по очереди.
  Future<void> _queue = Future<void>.value();
  final Map<int, Future<Uint8List>> _cache = {};

  @override
  void initState() {
    super.initState();
    PdfDocument.openFile(widget.file.path).then((d) {
      if (mounted) {
        setState(() => _doc = d);
      } else {
        d.close();
      }
    }).catchError((Object e) {
      if (mounted) setState(() => _error = e);
    });
  }

  @override
  void dispose() {
    final doc = _doc;
    if (doc != null) _queue.whenComplete(doc.close);
    super.dispose();
  }

  Future<Uint8List> _render(int index, double targetWidth) {
    return _cache.putIfAbsent(index, () {
      final job = _queue.then((_) async {
        if (!mounted) throw StateError('closed');
        final page = await _doc!.getPage(index + 1);
        try {
          // Не больше 3200 px по длинной стороне: иначе не хватит памяти.
          final scale = math.min(
              targetWidth / page.width, 3200 / math.max(page.width, page.height));
          final image = await page.render(
            width: page.width * scale,
            height: page.height * scale,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );
          return image!.bytes;
        } finally {
          await page.close();
        }
      });
      _queue = job.then((_) {}, onError: (_) {});
      return job;
    });
  }

  /// Держим в памяти только соседние страницы.
  void _onPage(int i) {
    _cache.removeWhere((k, _) => (k - i).abs() > 2);
    setState(() {
      _page = i;
      _zoomed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;
    final doc = _doc;
    final mq = MediaQuery.of(context);
    // Вдвое плотнее экрана — запас для увеличения.
    final width = mq.size.width * mq.devicePixelRatio * 2;
    return Scaffold(
      backgroundColor: pal.page,
      appBar: AppBar(
        backgroundColor: pal.card,
        foregroundColor: pal.ink,
        elevation: 0,
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (doc != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text('${_page + 1} / ${doc.pagesCount}',
                    style: TextStyle(color: pal.mute, fontSize: 14)),
              ),
            ),
        ],
      ),
      body: _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Не удалось открыть PDF: $_error',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: pal.ink)),
              ),
            )
          : doc == null
              ? const Center(child: CircularProgressIndicator())
              : PageView.builder(
                  scrollDirection: Axis.vertical,
                  // Увеличенную страницу двигаем, а не листаем.
                  physics:
                      _zoomed ? const NeverScrollableScrollPhysics() : null,
                  onPageChanged: _onPage,
                  itemCount: doc.pagesCount,
                  itemBuilder: (_, i) => _Page(
                    key: ValueKey(i),
                    image: _render(i, width),
                    onZoom: (z) {
                      if (z != _zoomed) setState(() => _zoomed = z);
                    },
                  ),
                ),
    );
  }
}

class _Page extends StatefulWidget {
  const _Page({super.key, required this.image, required this.onZoom});

  final Future<Uint8List> image;
  final ValueChanged<bool> onZoom;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  final _transform = TransformationController();
  Offset _tap = Offset.zero;

  @override
  void initState() {
    super.initState();
    _transform.addListener(
        () => widget.onZoom(_transform.value.getMaxScaleOnAxis() > 1.01));
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _doubleTap() {
    _transform.value = _transform.value.getMaxScaleOnAxis() > 1.01
        ? Matrix4.identity()
        : (Matrix4.identity()
          ..translate(-_tap.dx * 1.5, -_tap.dy * 1.5)
          ..scale(2.5));
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
        future: widget.image,
        builder: (context, snap) {
          if (snap.hasError) {
            return const Center(child: Text('Не удалось показать страницу'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return GestureDetector(
            onDoubleTapDown: (d) => _tap = d.localPosition,
            onDoubleTap: _doubleTap,
            child: InteractiveViewer(
              transformationController: _transform,
              maxScale: 6,
              child: SizedBox.expand(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.memory(snap.data!,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      gaplessPlayback: true),
                ),
              ),
            ),
          );
        },
      );
}
