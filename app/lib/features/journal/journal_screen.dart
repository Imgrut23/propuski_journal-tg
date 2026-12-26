import 'package:flutter/material.dart';
import '../../core/journal_service.dart';
import 'roll_call.dart';
import '../../shared/date_sheet.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.journal});
  final JournalController journal;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  DateTime _date = JournalController.workDateTime();
  String _search = '';

  Future<void> _pickDate() async {
    final picked = await showDateSheet(
      context,
      initial: _date,
      first: DateTime(2025, 9, 1),
      last: DateTime(2028, 8, 31),
      infoOf: (d) {
        final n = widget.journal.students
            .where((s) => !widget.journal.getMark(d, s).isEmpty)
            .length;
        return DayInfo(
            dots: n > 0 ? 1 : 0,
            note: n > 0 ? 'Отмечено студентов: $n' : 'Отметок нет');
      },
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _openBulkSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _BulkMarkSheet(
        journal: widget.journal,
        date: _date,
      ),
    );
  }

  void _openMarkSheet(String student) {
    final canEdit = widget.journal.canEditStudent(student);
    if (!canEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.journal.isGuest
              ? 'Выберите себя во вкладке «Ещё», чтобы ставить отметки'
              : 'Редактировать можно только свои отметки (старосты — всю группу)'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _StudentMarkSheet(
        journal: widget.journal,
        date: _date,
        student: student,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final q = _search.trim().toLowerCase();
        final list = widget.journal.students
            .where((s) => q.isEmpty || s.toLowerCase().contains(q))
            .toList();

        int absentCount = 0;
        for (final st in widget.journal.students) {
          if (!widget.journal.getMark(_date, st).isEmpty) absentCount++;
        }

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Журнал · ${widget.journal.group}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                '${_date.day.toString().padLeft(2, '0')}.${_date.month.toString().padLeft(2, '0')}.${_date.year} · отмечено: $absentCount из ${widget.journal.students.length}',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (widget.journal.canUndo)
                          IconButton.filledTonal(
                            onPressed: widget.journal.undoLast,
                            icon: const Icon(Icons.undo_rounded),
                            tooltip: 'Отменить действие',
                          ),
                        if (widget.journal.isHead) ...[
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: () =>
                                openRollCall(context, widget.journal, _date),
                            icon: const Icon(Icons.how_to_reg_rounded),
                            tooltip: 'Перекличка',
                          ),
                          const SizedBox(width: 6),
                          IconButton.filledTonal(
                            onPressed: _openBulkSheet,
                            icon: const Icon(Icons.checklist_rounded),
                            tooltip: 'Массовая отметка',
                          ),
                        ],
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_month_rounded),
                          tooltip: 'Выбрать дату',
                        ),
                        const SizedBox(width: 6),
                        IconButton.filledTonal(
                          onPressed: widget.journal.loading
                              ? null
                              : widget.journal.refreshFromCloud,
                          icon: widget.journal.loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.sync_rounded),
                          tooltip: 'Синхронизировать с Firebase',
                        ),
                      ],
                    ),
                  ),

                  if (widget.journal.syncError != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          widget.journal.syncError!,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: TextField(
                      onChanged: (v) => setState(() => _search = v),
                      decoration: InputDecoration(
                        hintText: 'Поиск студента...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: cs.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      ),
                    ),
                  ),

                  Expanded(
                    child: list.isEmpty
                        ? Center(
                            child: Text(
                              'Список студентов пуст',
                              style: TextStyle(color: cs.onSurfaceVariant),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                            itemCount: list.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final student = list[i];
                              final mark =
                                  widget.journal.getMark(_date, student);
                              final isMe = widget.journal.currentUser != null &&
                                  widget.journal.currentUser!.toLowerCase() ==
                                      student.toLowerCase();

                              return InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => _openMarkSheet(student),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainer,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isMe
                                          ? cs.primary
                                          : cs.outlineVariant,
                                      width: isMe ? 1.4 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              mark.describe(withReason: true),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: mark.isEmpty
                                                        ? cs.onSurfaceVariant
                                                        : cs.primary,
                                                    fontWeight: mark.isEmpty
                                                        ? FontWeight.w400
                                                        : FontWeight.w600,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: List.generate(4, (pIdx) {
                                          final c = mark.pairs[pIdx];
                                          return Container(
                                            width: 28,
                                            height: 28,
                                            margin:
                                                const EdgeInsets.only(left: 4),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: c.isEmpty
                                                  ? cs.surfaceContainerHigh
                                                  : (c == 'ПН'
                                                      ? cs.error
                                                          .withOpacity(0.25)
                                                      : cs.primaryContainer),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              c.isEmpty ? '${pIdx + 1}' : c,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: c.isEmpty
                                                    ? cs.onSurfaceVariant
                                                    : (c == 'ПН'
                                                        ? cs.error
                                                        : cs
                                                            .onPrimaryContainer),
                                              ),
                                            ),
                                          );
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BulkMarkSheet extends StatefulWidget {
  const _BulkMarkSheet({required this.journal, required this.date});
  final JournalController journal;
  final DateTime date;

  @override
  State<_BulkMarkSheet> createState() => _BulkMarkSheetState();
}

class _BulkMarkSheetState extends State<_BulkMarkSheet> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    final students = widget.journal.students;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.94,
      builder: (_, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Массовая отметка (${_selected.length})',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                ActionChip(
                  label: const Text('Все'),
                  onPressed: () => setState(() => _selected.addAll(students)),
                ),
                ActionChip(
                  label: const Text('Без отметок'),
                  onPressed: () => setState(() {
                    _selected
                      ..clear()
                      ..addAll(students.where(
                          (s) => widget.journal.getMark(widget.date, s).isEmpty));
                  }),
                ),
                ActionChip(
                  label: const Text('Сбросить'),
                  onPressed: () => setState(() => _selected.clear()),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: scrollCtrl,
                itemCount: students.length,
                itemBuilder: (_, i) {
                  final st = students[i];
                  final checked = _selected.contains(st);
                  return CheckboxListTile(
                    dense: true,
                    value: checked,
                    title: Text(st),
                    onChanged: (v) => setState(() {
                      if (v == true) {
                        _selected.add(st);
                      } else {
                        _selected.remove(st);
                      }
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in ['ОМ', 'СБ', 'Б', 'УП', 'ПН', ''])
                  FilledButton.tonal(
                    onPressed: _selected.isEmpty
                        ? null
                        : () async {
                            await widget.journal.bulkSetWholeDay(
                              date: widget.date,
                              targetStudents: _selected,
                              code: code,
                            );
                            if (context.mounted) Navigator.pop(context);
                          },
                    child: Text(code.isEmpty ? 'Снять отметки' : code),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentMarkSheet extends StatefulWidget {
  const _StudentMarkSheet({
    required this.journal,
    required this.date,
    required this.student,
  });

  final JournalController journal;
  final DateTime date;
  final String student;

  @override
  State<_StudentMarkSheet> createState() => _StudentMarkSheetState();
}

class _StudentMarkSheetState extends State<_StudentMarkSheet> {
  final TextEditingController _reasonCtrl = TextEditingController();
  final TextEditingController _sickHoursCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final mk = widget.journal.getMark(widget.date, widget.student);
    _reasonCtrl.text = mk.msg ?? '';
    if (mk.sickH != null) _sickHoursCtrl.text = mk.sickH.toString();
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _sickHoursCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final mark = widget.journal.getMark(widget.date, widget.student);
        final availableCodes = widget.journal.canUseCkvr
            ? absenceCodes
            : absenceCodes.where((c) => c.code != 'Ц').toList();

        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.student,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Отметьте весь день или каждую пару отдельно',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Весь день: +'),
                      onPressed: () => widget.journal.setStudentWholeDay(
                          date: widget.date,
                          student: widget.student,
                          code: ''),
                    ),
                    for (final code in ['Б', 'УП', 'ПН', 'Н', 'СБ', 'ОМ'])
                      ActionChip(
                        label: Text('Весь день: $code'),
                        onPressed: () => widget.journal.setStudentWholeDay(
                          date: widget.date,
                          student: widget.student,
                          code: code,
                          msg: _reasonCtrl.text.trim(),
                          sickH: int.tryParse(_sickHoursCtrl.text.trim()),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                for (int p = 0; p < 4; p++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 68,
                          child: Text(
                            '${p + 1} пара',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final item in availableCodes)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: ChoiceChip(
                                      label: Text(
                                          item.code.isEmpty ? '+' : item.code),
                                      selected: mark.pairs[p] == item.code,
                                      onSelected: (_) =>
                                          widget.journal.setStudentPairMark(
                                        date: widget.date,
                                        student: widget.student,
                                        pairIndex: p,
                                        code: item.code,
                                        msg: _reasonCtrl.text.trim(),
                                        sickH: int.tryParse(
                                            _sickHoursCtrl.text.trim()),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _reasonCtrl,
                  decoration: InputDecoration(
                    labelText: 'Причина (для ПН, необязательно)',
                    filled: true,
                    fillColor: cs.surfaceContainer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
