import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/practice_service.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  List<PracticeSubject> _subjects = [];
  Set<String> _done = {};
  bool _loading = true;
  int _subjectIdx = 0;
  int _topicIdx = 0;
  String _section = 'z'; // q = Вопросы, z = Задания, k = Задачи

  @override
  void initState() {
    super.initState();
    Future.wait([
      PracticeRepository.load(),
      PracticeRepository.loadDone(),
    ]).then((res) {
      if (mounted) {
        setState(() {
          _subjects = res[0] as List<PracticeSubject>;
          _done = res[1] as Set<String>;
          _loading = false;
        });
      }
    });
  }

  Future<void> _toggleDone(String key) async {
    await PracticeRepository.toggleDone(key);
    setState(() {
      if (_done.contains(key)) {
        _done.remove(key);
      } else {
        _done.add(key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_loading) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }
    if (_subjects.isEmpty) {
      return const SafeArea(child: Center(child: Text('Материалы не найдены')));
    }

    final subj = _subjects[_subjectIdx.clamp(0, _subjects.length - 1)];
    final topic = subj.topics[_topicIdx.clamp(0, subj.topics.length - 1)];

    final List<PracticeItem> items = _section == 'q'
        ? topic.questions
        : _section == 'k'
            ? topic.cases
            : topic.tasks;
    final kindLabel = _section == 'q'
        ? 'Вопрос'
        : _section == 'k'
            ? 'Задача'
            : 'Задание';

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Практикум · ${subj.title}',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    if (subj.sub.isNotEmpty)
                      Text(
                        subj.sub,
                        style: TextStyle(color: cs.onSurfaceVariant),
                      ),
                  ],
                ),
              ),

              // Выбор темы
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: DropdownButtonFormField<int>(
                  value: _topicIdx,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: cs.surfaceContainer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: [
                    for (int i = 0; i < subj.topics.length; i++)
                      DropdownMenuItem(
                        value: i,
                        child: Text(
                          'Тема ${subj.topics[i].number}. ${subj.topics[i].title}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _topicIdx = v);
                  },
                ),
              ),

              // Вкладки Вопросы / Задания / Задачи
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: Row(
                  children: [
                    _SectionChip(
                      label: 'Вопросы (${topic.questions.length})',
                      selected: _section == 'q',
                      onTap: () => setState(() => _section = 'q'),
                    ),
                    const SizedBox(width: 8),
                    _SectionChip(
                      label: 'Задания (${topic.tasks.length})',
                      selected: _section == 'z',
                      onTap: () => setState(() => _section = 'z'),
                    ),
                    const SizedBox(width: 8),
                    _SectionChip(
                      label: 'Задачи (${topic.cases.length})',
                      selected: _section == 'k',
                      onTap: () => setState(() => _section = 'k'),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          'В этом разделе пока пусто',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final it = items[i];
                          final doneKey =
                              '${subj.id}:${topic.number}:$_section:${it.number}';
                          final isDone = _done.contains(doneKey);

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainer,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDone ? cs.primary : cs.outlineVariant,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '$kindLabel ${it.number}',
                                        style: TextStyle(
                                          color: cs.primary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.copy_rounded,
                                          size: 18),
                                      tooltip: 'Скопировать текст',
                                      onPressed: () {
                                        final prompt =
                                            'Реши в соответствии с действующим кодексом Республики Беларусь.\n\n${it.toPlainText(kindLabel)}';
                                        Clipboard.setData(
                                            ClipboardData(text: prompt));
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content:
                                                  Text('Условие скопировано')),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        isDone
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked_rounded,
                                        color: isDone
                                            ? cs.primary
                                            : cs.onSurfaceVariant,
                                      ),
                                      tooltip: 'Отметить выполненным',
                                      onPressed: () => _toggleDone(doneKey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                SelectableText(
                                  it.blocks
                                      .map((b) => b.toPlainText())
                                      .join('\n\n'),
                                  style: const TextStyle(
                                      height: 1.45, fontSize: 14.5),
                                ),
                              ],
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
  }
}

class _SectionChip extends StatelessWidget {
  const _SectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
