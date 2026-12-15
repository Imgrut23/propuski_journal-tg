import 'package:flutter/material.dart';
import '../services/journal_service.dart';

/// Админские настройки, как на сайте: лимит отметок в день и права ЦКВР.
class AdminSettings extends StatelessWidget {
  const AdminSettings({super.key, required this.journal});
  final JournalController journal;

  @override
  Widget build(BuildContext context) {
    final limit = journal.dailyLimit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: const Text('Лимит отметок в день'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed:
                    limit > 1 ? () => journal.setDailyLimit(limit - 1) : null,
              ),
              Text('$limit'),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed:
                    limit < 10 ? () => journal.setDailyLimit(limit + 1) : null,
              ),
            ],
          ),
        ),
        ExpansionTile(
          title: const Text('Временный староста'),
          subtitle: Text(journal.tempHeadName ?? 'не назначен'),
          children: [
            if (journal.tempHeadName != null)
              TextButton(
                onPressed: journal.cancelTempHead,
                child: const Text('Отменить назначение'),
              ),
            for (final s in journal.students)
              ListTile(
                dense: true,
                title: Text(s),
                trailing: PopupMenuButton<int>(
                  icon: const Icon(Icons.schedule),
                  onSelected: (h) => journal.setTempHead(s, h),
                  itemBuilder: (_) => [
                    for (final h in const [2, 8, 24, 72])
                      PopupMenuItem(value: h, child: Text('на $h ч')),
                  ],
                ),
              ),
          ],
        ),
        ExpansionTile(
          title: const Text('Права ЦКВР'),
          children: [
            for (final s in journal.students)
              CheckboxListTile(
                dense: true,
                title: Text(s),
                value: journal.hasCkvr(s),
                onChanged: (v) => journal.setCkvr(s, v ?? false),
              ),
          ],
        ),
      ],
    );
  }
}
