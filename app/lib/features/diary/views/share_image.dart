import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/theme_registry.dart';
import '../../../data/schedule.dart';
import '../diary_format.dart';

const _width = 720.0;
const _pad = 32.0;

/// Рисует расписание выбранных дней в PNG (без снимка экрана, поэтому
/// картинка не зависит от размеров телефона).
Future<List<int>> renderSchedulePng({
  required Schedule schedule,
  required String group,
  required ThemePalette palette,
  required List<DateTime> dates,
  required String title,
}) async {
  final blocks = <TextPainter>[];
  TextPainter block(String text, double size, Color color, FontWeight weight) =>
      TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: size,
            color: color,
            fontWeight: weight,
            height: 1.35,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: _width - _pad * 2);

  final gaps = <double>[];
  void add(TextPainter t, double gap) {
    blocks.add(t);
    gaps.add(gap);
  }

  add(block(title, 34, palette.ink, FontWeight.w900), 0);
  for (final d in dates) {
    add(
      block(
        '${weekdayShortUpper[d.weekday - 1]} ${d.day} ${monthsGenitive[d.month - 1]}',
        24,
        palette.acc,
        FontWeight.w900,
      ),
      24,
    );
    final entries = buildDayEntries(schedule, group, d);
    if (entries.isEmpty) {
      add(
        block(
          schedule.periodOn(group, d)?.label ?? 'Пар нет',
          22,
          palette.mute,
          FontWeight.w500,
        ),
        6,
      );
    }
    for (final e in entries) {
      add(
        block(
          '${e.rangeLabel}  ${e.subject}',
          23,
          palette.ink,
          FontWeight.w700,
        ),
        10,
      );
      final info = [
        if (e.kind.isNotEmpty) e.kind,
        if (e.room.isNotEmpty) e.room,
        if (e.teacher.isNotEmpty) e.teacher,
      ].join(' · ');
      if (info.isNotEmpty) {
        add(block(info, 19, palette.mute, FontWeight.w500), 0);
      }
    }
  }

  var height = _pad * 2;
  for (var i = 0; i < blocks.length; i++) {
    height += blocks[i].height + gaps[i];
  }

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, _width, height),
    Paint()..color = palette.page,
  );
  var y = _pad;
  for (var i = 0; i < blocks.length; i++) {
    y += gaps[i];
    blocks[i].paint(canvas, Offset(_pad, y));
    y += blocks[i].height;
    blocks[i].dispose();
  }

  final picture = recorder.endRecording();
  final image = await picture.toImage(_width.toInt(), height.ceil());
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}

/// Открывает системное «Поделиться» с картинкой расписания.
Future<void> shareSchedule(
  BuildContext context, {
  required Schedule schedule,
  required String group,
  required ThemePalette palette,
  required List<DateTime> dates,
  required String title,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final bytes = await renderSchedulePng(
      schedule: schedule,
      group: group,
      palette: palette,
      dates: dates,
      title: title,
    );
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/raspisanie-$group.png');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'image/png')]),
    );
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Не получилось поделиться расписанием')),
    );
  }
}
