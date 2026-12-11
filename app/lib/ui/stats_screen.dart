import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../services/journal_service.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.journal});
  final JournalController journal;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String _sortBy = 'hours'; // hours, pn, name
  String? _expandedStudent;

  Future<void> _exportCsv() async {
    try {
      final csv = widget.journal.generateCsvExport();
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/propuski_${widget.journal.group}.csv');
      await file.writeAsString(csv, flush: true);
      await OpenFilex.open(file.path, type: 'text/csv');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Не удалось экспортировать CSV: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final statsMap = widget.journal.calculateStats();
        final entries = statsMap.entries.toList()
          ..sort((a, b) {
            if (_sortBy == 'pn') {
              return b.value.unexcused.compareTo(a.value.unexcused) != 0
                  ? b.value.unexcused.compareTo(a.value.unexcused)
                  : b.value.total.compareTo(a.value.total);
            }
            if (_sortBy == 'name') {
              return a.key.compareTo(b.key);
            }
            return b.value.total.compareTo(a.value.total) != 0
                ? b.value.total.compareTo(a.value.total)
                : b.value.unexcused.compareTo(a.value.unexcused);
          });

        final totalAll = entries.fold<int>(0, (sum, e) => sum + e.value.total);
        final unexcusedAll =
            entries.fold<int>(0, (sum, e) => sum + e.value.unexcused);

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Пропуски · ${widget.journal.group}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: _exportCsv,
                          icon: const Icon(Icons.download_rounded),
                          tooltip: 'Выгрузить CSV',
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SummaryBox(
                            label: 'Всего часов',
                            value: '$totalAll ч',
                            accent: cs.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _SummaryBox(
                            label: 'Без уваж. (ПН)',
                            value: '$unexcusedAll ч',
                            accent: cs.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('По часам'),
                            selected: _sortBy == 'hours',
                            onSelected: (_) =>
                                setState(() => _sortBy = 'hours'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('По прогулам (ПН)'),
                            selected: _sortBy == 'pn',
                            onSelected: (_) => setState(() => _sortBy = 'pn'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('По алфавиту'),
                            selected: _sortBy == 'name',
                            onSelected: (_) => setState(() => _sortBy = 'name'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final item = entries[i];
                        final isMe = widget.journal.currentUser != null &&
                            widget.journal.currentUser!.toLowerCase() ==
                                item.key.toLowerCase();
                        final expanded = _expandedStudent == item.key;

                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() {
                            _expandedStudent = expanded ? null : item.key;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainer,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isMe ? cs.primary : cs.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 28,
                                      child: Text(
                                        '${i + 1}.',
                                        style: TextStyle(
                                          color: cs.onSurfaceVariant,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        item.key,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    if (item.value.unexcused > 0)
                                      Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: cs.error.withOpacity(0.20),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          'ПН: ${item.value.unexcused} ч',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: cs.error,
                                          ),
                                        ),
                                      ),
                                    Text(
                                      '${item.value.total} ч',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: cs.primary,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                if (expanded) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      if (item.value.byCode.isEmpty)
                                        Text('Пропусков нет',
                                            style: TextStyle(
                                                color: cs.onSurfaceVariant,
                                                fontSize: 12))
                                      else
                                        for (final c
                                            in item.value.byCode.entries)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: cs.surfaceContainerHigh,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              '${c.key}: ${c.value} ч',
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                    ],
                                  ),
                                ],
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

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelMedium
                ?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
          ),
        ],
      ),
    );
  }
}
