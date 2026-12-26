import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/journal_service.dart';
import 'practice_service.dart';
import '../../core/theme/theme_registry.dart';
import '../../shared/material_page.dart';
import '../../shared/ui_kit.dart';

/// «📝 Практикумы»: предметы → темы (с поиском) → вопросы / задания / задачи.
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.journal});

  final JournalController journal;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  List<PracticeSubject> _subjects = [];
  Set<String> _done = {};
  bool _loading = true;
  int? _subjIdx;
  int? _topicIdx;
  String _section = 'z'; // q = Вопросы, z = Задания, k = Задачи
  String _query = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.wait([PracticeRepository.load(), PracticeRepository.loadDone()])
        .then((res) {
          if (mounted) {
            setState(() {
              _subjects = res[0] as List<PracticeSubject>;
              _done = res[1] as Set<String>;
              _loading = false;
            });
          }
        });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  ThemePalette get _pal => resolveActivePalette(
    widget.journal.themeId,
    widget.journal.themeBrightness,
  );

  static const _secs = [
    ['q', 'Вопросы', 'Вопрос', 'Ответь на вопросы'],
    ['z', 'Задания', 'Задание', 'Выполни задания'],
    ['k', 'Задачи', 'Задача', 'Реши задачи'],
  ];
  static const _law =
      ' в соответствии с действующим кодексом Республики Беларусь.\n\n';

  List<PracticeItem> _items(PracticeTopic t, String sec) =>
      sec == 'q' ? t.questions : (sec == 'k' ? t.cases : t.tasks);

  String _kind(String sec) => _secs.firstWhere((s) => s[0] == sec)[2];

  String _introOne(String sec) => sec == 'q'
      ? 'Ответь на вопрос'
      : (sec == 'k' ? 'Реши задачу' : 'Выполни задание');

  String _plural(int n, String a, String b, String c) {
    final m = n % 10, k = n % 100;
    if (k > 10 && k < 20) return c;
    if (m == 1) return a;
    if (m > 1 && m < 5) return b;
    return c;
  }

  Future<void> _toggleDone(String key) async {
    await PracticeRepository.toggleDone(key);
    if (!mounted) return;
    setState(() {
      if (!_done.remove(key)) _done.add(key);
    });
  }

  void _copy(String text, String msg) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _up() {
    setState(() {
      if (_topicIdx != null) {
        _topicIdx = null;
      } else {
        _subjIdx = null;
        _query = '';
        _searchCtrl.clear();
      }
    });
  }

  String _flat(PracticeItem it) => it.blocks
      .map((b) => b.toPlainText())
      .join(' ')
      .toLowerCase()
      .replaceAll('ё', 'е');

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final pal = _pal;

        if (_loading || _subjects.isEmpty) {
          return MatPage(
            pal: pal,
            title: '📝 Практикумы',
            atRoot: true,
            onUp: () {},
            body: _loading
                ? SkeletonList(base: pal.card)
                : EmptyState(
                    emoji: '📝',
                    title: 'Практикумы не загружены',
                    subtitle: 'Проверьте интернет и откройте раздел ещё раз',
                    color: pal.card,
                    mute: pal.mute,
                  ),
          );
        }

        // Уровень 1: предметы.
        if (_subjIdx == null) {
          return MatPage(
            pal: pal,
            title: '📝 Практикумы',
            atRoot: true,
            onUp: () {},
            body: matGrid([
              for (var i = 0; i < _subjects.length; i++)
                MatCard(
                  pal: pal,
                  emoji: '⚖️',
                  title: _subjects[i].title,
                  sub: _subjects[i].sub,
                  count:
                      '${_subjects[i].topics.length} ${_plural(_subjects[i].topics.length, 'тема', 'темы', 'тем')}',
                  onTap: () => setState(() => _subjIdx = i),
                ),
            ]),
          );
        }

        final subj = _subjects[_subjIdx!.clamp(0, _subjects.length - 1)];

        // Уровень 3: тема.
        if (_topicIdx != null) {
          final topic =
              subj.topics[_topicIdx!.clamp(0, subj.topics.length - 1)];
          final avail = _secs
              .where((s) => _items(topic, s[0]).isNotEmpty)
              .toList();
          if (avail.isNotEmpty && !avail.any((s) => s[0] == _section)) {
            _section = avail.first[0];
          }
          final items = _items(topic, _section);
          final kind = _kind(_section);
          final intro = _secs.firstWhere((s) => s[0] == _section)[3];

          return MatPage(
            pal: pal,
            title: 'Тема ${topic.number}',
            atRoot: false,
            onUp: _up,
            top: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Text(
                    'Тема ${topic.number}. ${topic.title}',
                    style: TextStyle(
                      color: pal.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      for (final s in avail)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              '${s[1]} ${_items(topic, s[0]).length}',
                            ),
                            selected: s[0] == _section,
                            onSelected: (_) => setState(() => _section = s[0]),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
                  child: TextButton.icon(
                    onPressed: items.isEmpty
                        ? null
                        : () => _copy(
                            '$intro$_law${items.map((x) => x.toPlainText(kind)).join('\n\n')}',
                            'Раздел скопирован',
                          ),
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('Копировать весь раздел'),
                  ),
                ),
              ],
            ),
            body: items.isEmpty
                ? EmptyState(
                    emoji: '🗂',
                    title: 'В этом разделе пока пусто',
                    subtitle: 'Новые материалы появятся здесь',
                    color: pal.card,
                    mute: pal.mute,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final it = items[i];
                      final key =
                          '${subj.id}:${topic.number}:$_section:${it.number}';
                      final isDone = _done.contains(key);
                      return Container(
                        padding: const EdgeInsets.fromLTRB(14, 6, 6, 14),
                        decoration: BoxDecoration(
                          color: pal.soft,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDone
                                ? pal.acc
                                : pal.mute.withOpacity(0.18),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '$kind ${it.number}',
                                    style: TextStyle(
                                      color: pal.acc,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Скопировать',
                                  icon: Icon(
                                    Icons.copy_rounded,
                                    size: 18,
                                    color: pal.mute,
                                  ),
                                  onPressed: () => _copy(
                                    '${_introOne(_section)}$_law${it.toPlainText(kind)}',
                                    'Условие скопировано',
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Отметить выполненным',
                                  icon: Icon(
                                    isDone
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: isDone ? pal.acc : pal.mute,
                                  ),
                                  onPressed: () => _toggleDone(key),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: SelectableText(
                                it.blocks
                                    .map((b) => b.toPlainText())
                                    .join('\n\n'),
                                style: TextStyle(
                                  color: pal.ink,
                                  height: 1.45,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          );
        }

        // Уровень 2: темы предмета или результаты поиска.
        final q = _query.trim().toLowerCase().replaceAll('ё', 'е');
        final words = q
            .split(RegExp(r'[^a-zа-я0-9\-]+'))
            .where((w) => w.isNotEmpty)
            .toList();

        Widget body;
        String meta;
        if (words.isEmpty) {
          meta =
              '${subj.topics.length} ${_plural(subj.topics.length, 'тема', 'темы', 'тем')}';
          body = ListView.separated(
            key: PageStorageKey('topics_${subj.id}'),
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
            itemCount: subj.topics.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final t = subj.topics[i];
              final parts = [
                for (final s in _secs)
                  if (_items(t, s[0]).isNotEmpty)
                    '${s[1]} ${_items(t, s[0]).length}',
              ];
              return MatTile(
                pal: pal,
                label: 'Тема ${t.number}',
                title: t.title,
                note: parts.join(' · '),
                onTap: () => setState(() => _topicIdx = i),
              );
            },
          );
        } else {
          final hits = <({int topic, String sec, PracticeItem item})>[];
          for (var ti = 0; ti < subj.topics.length; ti++) {
            for (final s in _secs) {
              for (final it in _items(subj.topics[ti], s[0])) {
                final f = _flat(it);
                if (words.every(f.contains)) {
                  hits.add((topic: ti, sec: s[0], item: it));
                }
              }
            }
          }
          meta = hits.isEmpty ? '' : 'Найдено: ${hits.length}';
          body = hits.isEmpty
              ? Center(
                  child: Text(
                    'Ничего не найдено',
                    style: TextStyle(color: pal.mute),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                  itemCount: hits.length > 60 ? 60 : hits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final h = hits[i];
                    final t = subj.topics[h.topic];
                    final text = h.item.blocks
                        .map((b) => b.toPlainText())
                        .join(' ')
                        .replaceAll('\n', ' ');
                    return MatTile(
                      pal: pal,
                      label: 'Тема ${t.number}',
                      title:
                          '${_kind(h.sec)}${h.item.number.isNotEmpty ? ' ${h.item.number}' : ''}',
                      note: text,
                      onTap: () => setState(() {
                        _topicIdx = h.topic;
                        _section = h.sec;
                      }),
                    );
                  },
                );
        }

        return MatPage(
          pal: pal,
          title: '📝 ${subj.title}',
          atRoot: false,
          onUp: _up,
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MatSearch(
                pal: pal,
                controller: _searchCtrl,
                hint: 'Поиск по практикуму',
                onChanged: (v) => setState(() => _query = v),
              ),
              if (meta.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: Text(
                    meta,
                    style: TextStyle(color: pal.mute, fontSize: 12),
                  ),
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }
}
