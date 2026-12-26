import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/journal_service.dart';

/// Первый учебный день: раньше него отчёт не строится.
final DateTime reportStart = DateTime(2026, 9, 1);

/// Дата в виде 01.09.2026.
String formatDay(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

/// PDF-отчёт по пропускам за период (обе даты включительно), в парах.
/// Староста видит всю группу, студент только себя.
/// Возвращает false, если файл нечем открыть.
Future<bool> exportAbsenceReport(
  JournalController journal, {
  required DateTime from,
  required DateTime to,
  required int accentArgb,
  required bool onlyAbsent,
}) async {
  final font = pw.Font.ttf(
      await rootBundle.load('assets/LiberationSans-Regular.ttf'));
  final bold =
      pw.Font.ttf(await rootBundle.load('assets/LiberationSans-Bold.ttf'));
  final names = journal.isHead
      ? journal.students
      : journal.students.where(journal.canEditStudent).toList();
  final codes = [
    for (final c in absenceCodes)
      if (c.code.isNotEmpty) c
  ];

  final rows = <List<String>>[];
  final sums = List<int>.filled(codes.length, 0);
  var sumTotal = 0;
  for (final name in names) {
    final counts = List<int>.filled(codes.length, 0);
    for (var d = from;
        !d.isAfter(to);
        d = DateTime(d.year, d.month, d.day + 1)) {
      for (final code in journal.getMark(d, name).pairs) {
        final i = codes.indexWhere((c) => c.code == code);
        if (i >= 0) counts[i]++;
      }
    }
    if (onlyAbsent && counts.every((v) => v == 0)) continue;
    var total = 0;
    for (var i = 0; i < codes.length; i++) {
      sums[i] += counts[i];
      if (codes[i].countsAsHours) total += counts[i];
    }
    sumTotal += total;
    rows.add(['${rows.length + 1}', name, ...counts.map((v) => '$v'), '$total']);
  }
  if (rows.length > 1) {
    rows.add(['', 'Итого', ...sums.map((v) => '$v'), '$sumTotal']);
  }

  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: bold));
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4.landscape,
    build: (_) => [
      pw.Text('Пропуски, группа ${journal.group}',
          style: pw.TextStyle(font: bold, fontSize: 16)),
      pw.Text('С ${formatDay(from)} по ${formatDay(to)}, в парах. '
          '«Всего» без Н и ПР.'),
      pw.SizedBox(height: 10),
      if (rows.isEmpty)
        pw.Text('Нет данных за выбранный период.')
      else
        pw.TableHelper.fromTextArray(
          headers: ['№', 'Студент', ...codes.map((c) => c.code), 'Всего'],
          data: rows,
          headerStyle: pw.TextStyle(font: bold, color: PdfColors.white),
          headerDecoration:
              pw.BoxDecoration(color: PdfColor.fromInt(accentArgb)),
          cellStyle: const pw.TextStyle(fontSize: 10),
          cellAlignment: pw.Alignment.center,
          cellAlignments: {1: pw.Alignment.centerLeft},
          columnWidths: {
            0: const pw.FixedColumnWidth(28),
            1: const pw.FlexColumnWidth(),
            for (var i = 0; i < codes.length; i++)
              i + 2: const pw.FixedColumnWidth(36),
            codes.length + 2: const pw.FixedColumnWidth(48),
          },
        ),
    ],
  ));

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/propuski_${journal.group}.pdf');
  await file.writeAsBytes(await doc.save());
  final res = await OpenFilex.open(file.path, type: 'application/pdf');
  return res.type == ResultType.done;
}
