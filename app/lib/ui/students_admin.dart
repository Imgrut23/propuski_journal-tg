import 'package:flutter/material.dart';
import '../services/journal_service.dart';

/// Список студентов: добавить, удалить, обнулить пропуски одного.
class StudentsAdmin extends StatelessWidget {
  const StudentsAdmin({super.key, required this.journal});
  final JournalController journal;

  Future<bool> _confirm(BuildContext context, String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(text),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Отмена')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Да')),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text('Список студентов'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            decoration: const InputDecoration(
                labelText: 'Новый студент: фамилия имя и «Готово»'),
            onSubmitted: journal.addStudent,
          ),
        ),
        for (final s in journal.students)
          ListTile(
            dense: true,
            title: Text(s),
            trailing: PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'rbase') {
                  final messenger = ScaffoldMessenger.of(context);
                  if (!journal.hasBaseHours(s)) {
                    messenger.showSnackBar(
                        SnackBar(content: Text('$s: часы ещё не вносились.')));
                    return;
                  }
                  if (!await _confirm(context,
                      'Сбросить стартовые часы: $s? Он сможет внести их заново.')) {
                    return;
                  }
                  await journal.resetBaseHours(s);
                  messenger.showSnackBar(SnackBar(
                      content: Text(
                          'Часы сброшены. $s теперь может внести их заново.')));
                  return;
                }
                final remove = action == 'remove';
                final yes = await _confirm(
                    context,
                    remove
                        ? 'Удалить из списка: $s?'
                        : 'Обнулить все пропуски: $s? Это коснётся и сайта.');
                if (!yes) return;
                remove
                    ? await journal.removeStudent(s)
                    : await journal.resetStudentMarks(s);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'reset', child: Text('Обнулить пропуски')),
                PopupMenuItem(
                    value: 'rbase', child: Text('Сбросить стартовые часы')),
                PopupMenuItem(value: 'remove', child: Text('Удалить из списка')),
              ],
            ),
          ),
      ],
    );
  }
}
