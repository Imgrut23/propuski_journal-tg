import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/journal_service.dart';
import 'diary_format.dart';

/// Начало учёта пропусков.
final DateTime reportStart = DateTime(2026, 9, 1);

String formatDay(DateTime d) => '${two(d.day)}.${two(d.month)}.${d.year}';

/// PDF-отчёт по пропускам за период. Староста видит всю группу,
/// студент только себя. Возвращает false, если файл нечем открыть.
Future<bool> exportAbsenceReport(
  JournalController journal, {
  required DateTime from,
  required DateTime to,
  required int accentArgb,
  bool onlyAbsent = false,
}) async {
  final font = pw.Font.ttf(
      await rootBundle.load('assets/LiberationSans-Regular.ttf'));
  final bold =
      pw.Font.ttf(await rootBundle.load('assets/LiberationSans-Bold.ttf'));
  final names = journal.isHead
      ? journal.students
      : journal.students.where(journal.canEditStudent).toList();

  // Столбцы по кодам отметок, в том же порядке, что в журнале.
  final codes = [
    for (final c in absenceCodes)
      if (c.code.isNotEmpty) c.code
  ];

  final rows = <List<String>>[];
  final totals = List<int>.filled(codes.length, 0);
  var all = 0, unexcused = 0, absentStudents = 0;
  for (final name in names) {
    final count = List<int>.filled(codes.length, 0);
    var sum = 0;
    for (var d = from;
        !d.isAfter(to);
        d = DateTime(d.year, d.month, d.day + 1)) {
      for (final code in journal.getMark(d, name).pairs) {
        if (code.isEmpty) continue;
        sum++;
        final i = codes.indexOf(code);
        if (i >= 0) count[i]++;
        if (code == 'ПН') unexcused++;
      }
    }
    if (sum > 0) absentStudents++;
    if (onlyAbsent && sum == 0) continue;
    all += sum;
    for (var i = 0; i < codes.length; i++) {
      totals[i] += count[i];
    }
    rows.add([
      '${rows.length + 1}',
      name,
      for (final v in count) v == 0 ? '' : '$v',
      '$sum',
    ]);
  }
  rows.add([
    '',
    'Итого',
    for (final v in totals) '$v',
    '$all',
  ]);

  final accent = PdfColor.fromInt(accentArgb);
  const grey = PdfColor.fromInt(0xFF6B7080);
  const lineColor = PdfColor.fromInt(0xFFDADCE5);
  const zebra = PdfColor.fromInt(0xFFF4F5F9);

  pw.Widget tile(String value, String label) => pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: pw.BoxDecoration(
            color: zebra,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(value,
                  style: pw.TextStyle(font: bold, fontSize: 20, color: accent)),
              pw.Text(label,
                  style: const pw.TextStyle(fontSize: 9, color: grey)),
            ],
          ),
        ),
      );

  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: bold));
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(32),
    footer: (ctx) => pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Сформировано ${formatDay(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 8, color: grey)),
        pw.Text('Стр. ${ctx.pageNumber} из ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: grey)),
      ],
    ),
    build: (_) => [
      pw.Text('Отчёт по пропускам',
          style: pw.TextStyle(font: bold, fontSize: 20)),
      pw.SizedBox(height: 2),
      pw.Text(
          'Группа ${journal.group} · с ${formatDay(from)} по ${formatDay(to)}',
          style: const pw.TextStyle(fontSize: 11, color: grey)),
      pw.SizedBox(height: 8),
      pw.Container(height: 2, color: accent),
      pw.SizedBox(height: 12),
      pw.Row(children: [
        tile('$all', 'отметок всего, пар'),
        pw.SizedBox(width: 8),
        tile('$unexcused', 'из них ПН, пар'),
        pw.SizedBox(width: 8),
        tile('$absentStudents из ${names.length}', 'студентов с отметками'),
      ]),
      pw.SizedBox(height: 14),
      pw.TableHelper.fromTextArray(
        headers: ['№', 'Студент', ...codes, 'Всего'],
        data: rows,
        headerStyle:
            pw.TextStyle(font: bold, fontSize: 9, color: PdfColors.white),
        headerDecoration: pw.BoxDecoration(color: accent),
        cellStyle: const pw.TextStyle(fontSize: 9),
        oddRowDecoration: const pw.BoxDecoration(color: zebra),
        border: const pw.TableBorder(
          horizontalInside: pw.BorderSide(color: lineColor, width: 0.5),
          bottom: pw.BorderSide(color: lineColor, width: 0.5),
        ),
        cellPadding:
            const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        cellAlignment: pw.Alignment.center,
        cellAlignments: {1: pw.Alignment.centerLeft},
        columnWidths: {
          0: const pw.FixedColumnWidth(22),
          1: const pw.FlexColumnWidth(),
          for (var i = 0; i < codes.length; i++)
            i + 2: const pw.FixedColumnWidth(28),
          codes.length + 2: const pw.FixedColumnWidth(38),
        },
      ),
      pw.SizedBox(height: 10),
      for (final c in absenceCodes)
        if (c.code.isNotEmpty)
          pw.Text('${c.title}: ${c.shortDesc.toLowerCase()}',
              style: const pw.TextStyle(fontSize: 8, color: grey)),
      pw.Text(
          '«Всего» включает все отметки, в том числе Н и ПР (в часы пропусков они не входят).',
          style: const pw.TextStyle(fontSize: 8, color: grey)),
      if (journal.isHead) ...[
        pw.SizedBox(height: 28),
        pw.Text('Староста группы  ______________________',
            style: const pw.TextStyle(fontSize: 11)),
      ],
    ],
  ));

  final dir = await getTemporaryDirectory();
  final file = File(
      '${dir.path}/propuski_${journal.group}_${formatDay(from)}-${formatDay(to)}.pdf');
  await file.writeAsBytes(await doc.save());
  final res = await OpenFilex.open(file.path, type: 'application/pdf');
  return res.type == ResultType.done;
}
