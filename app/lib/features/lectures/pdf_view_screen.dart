import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';

import '../../core/theme/theme_registry.dart';

/// Просмотр PDF: масштаб щипком, прокрутка, номер страницы в шапке.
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
  late final PdfControllerPinch _controller;

  @override
  void initState() {
    super.initState();
    _controller = PdfControllerPinch(
      document: PdfDocument.openFile(widget.file.path),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = widget.palette;
    return Scaffold(
      backgroundColor: Colors.transparent,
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
          PdfPageNumber(
            controller: _controller,
            builder: (context, state, page, pagesCount) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  state == PdfLoadingState.success
                      ? '$page / ${pagesCount ?? 0}'
                      : '',
                  style: TextStyle(color: pal.mute, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
      body: PdfViewPinch(
        controller: _controller,
        padding: 8,
        builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(),
          documentLoaderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
          pageLoaderBuilder: (_) =>
              const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Не удалось открыть PDF: $error',
                textAlign: TextAlign.center,
                style: TextStyle(color: pal.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
