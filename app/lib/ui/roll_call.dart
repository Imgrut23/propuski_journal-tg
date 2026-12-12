import 'package:flutter/material.dart';
import '../services/journal_service.dart';

/// Перекличка, как на сайте: по одному студенту, «Здесь» или «Нет».
/// Тех, у кого уже есть другая отметка (не ПН), не трогаем.
void openRollCall(
    BuildContext context, JournalController journal, DateTime date) {
  final queue = journal.students
      .where((s) =>
          journal.getMark(date, s).pairs.every((p) => p.isEmpty || p == 'ПН'))
      .toList();
  var i = 0;
  var busy = false;
  final absent = <String>{};
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        Future<void> answer(bool here) async {
          if (busy) return;
          busy = true;
          final s = queue[i];
          final marked = !journal.getMark(date, s).isEmpty;
          if (!here || marked) {
            await journal.setStudentWholeDay(
                date: date, student: s, code: here ? '' : 'ПН');
          }
          here ? absent.remove(s) : absent.add(s);
          busy = false;
          if (ctx.mounted) setState(() => i++);
        }

        final done = i >= queue.length;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(done ? 'Перекличка окончена' : '${i + 1} из ${queue.length}',
                    textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Text(
                  done
                      ? (absent.isEmpty
                          ? 'Отсутствующих не отмечено'
                          : 'Нет: ${absent.join(', ')}')
                      : queue[i],
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                if (!done)
                  Row(
                    children: [
                      Expanded(
                          child: FilledButton(
                              onPressed: () => answer(true),
                              child: const Text('Здесь'))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: FilledButton.tonal(
                              onPressed: () => answer(false),
                              child: const Text('Нет'))),
                    ],
                  ),
                TextButton(
                  onPressed: done
                      ? () => Navigator.pop(ctx)
                      : (i > 0 ? () => setState(() => i--) : null),
                  child: Text(done ? 'Закрыть' : '‹ Назад'),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
