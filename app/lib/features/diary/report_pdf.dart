import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../core/journal_service.dart';

/// PDF-отчёт по пропускам с начала семестра. Староста видит всю группу,
/// студент только себя. Возвращает false, если файл нечем открыть.
Future<bool> exportAbsenceReport(JournalController journal) async {
  final font = pw.Font.ttf(
      await rootBundle.load('assets/LiberationSans-Regular.ttf'));
  final bold =
      pw.Font.ttf(await rootBundle.load('assets/LiberationSans-Bold.ttf'));
  final names = journal.isHead
      ? journal.students
      : journal.students.where(journal.canEditStudent).toList();
  final today = DateTime.now();

  final rows = <List<String>>[];
  for (var n = 0; n < names.length; n++) {
    var bad = 0, other = 0;
    for (var d = DateTime(2026, 9, 1);
        !d.isAfter(today);
        d = DateTime(d.year, d.month, d.day + 1)) {
      for (final code in journal.getMark(d, names[n]).pairs) {
        if (code.isEmpty) continue;
        code == 'ПН' ? bad++ : other++;
      }
    }
    rows.add(['${n + 1}', names[n], '$bad', '$other', '${bad + other}']);
  }

  String two(int v) => v.toString().padLeft(2, '0');
  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: bold));
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    build: (_) => [
      pw.Text('Пропуски, группа ${journal.group}',
          style: pw.TextStyle(font: bold, fontSize: 16)),
      pw.Text(
          'С 01.09.2026 по ${two(today.day)}.${two(today.month)}.${today.year}, в парах'),
      pw.SizedBox(height: 10),
      pw.TableHelper.fromTextArray(
        headers: ['№', 'Студент', 'ПН', 'Другие', 'Всего'],
        data: rows,
        headerStyle: pw.TextStyle(font: bold),
        cellAlignment: pw.Alignment.center,
        cellAlignments: {1: pw.Alignment.centerLeft},
        columnWidths: {
          0: const pw.FixedColumnWidth(30),
          1: const pw.FlexColumnWidth(),
          2: const pw.FixedColumnWidth(45),
          3: const pw.FixedColumnWidth(60),
          4: const pw.FixedColumnWidth(50),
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
