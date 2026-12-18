import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';

/// «Часы по видам пропусков» для старост, как карточка «Часы» на сайте:
/// вносим часы студенту по каждому виду, они добавляются к отметкам журнала.
/// «Всего» считается без ПР.
class HoursScreen extends StatefulWidget {
  const HoursScreen({super.key, required this.journal});

  final JournalController journal;

  @override
  State<HoursScreen> createState() => _HoursScreenState();
}

const _codes = ['Б', 'УП', 'ПН', 'СБ', 'ОМ', 'Ц', 'ПР'];
const _names = {
  'Б': 'болезнь',
  'УП': 'по заявлению',
  'ПН': 'прогул',
  'СБ': 'сборы',
  'ОМ': 'мероприятия',
  'Ц': 'ЦКВР',
  'ПР': 'присутствовал',
};

class _HoursScreenState extends State<HoursScreen> {
  int _index = 0;
  String _code = 'ПН';
  Map<String, int> _values = {};
  final TextEditingController _field = TextEditingController();
  String _msg = '';
  ({String student, Map<String, int> old})? _undo;

  JournalController get _j => widget.journal;

  ThemePalette get _pal => resolveActivePalette(_j.themeId, _j.themeBrightness);

  String? get _student {
    final list = _j.students;
    if (list.isEmpty) return null;
    if (_index >= list.length) _index = 0;
    return list[_index];
  }

  @override
  void initState() {
    super.initState();
    _loadStudent();
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _loadStudent() {
    final st = _student;
    _values = st == null ? {} : Map<String, int>.of(_j.getManualHours(st));
    _syncField();
  }

  void _syncField() {
    final v = _values[_code] ?? 0;
    _field.text = v == 0 ? '' : '$v';
    _field.selection = TextSelection.collapsed(offset: _field.text.length);
  }

  void _select(int i) {
    final n = _j.students.length;
    if (n == 0) return;
    setState(() {
      _index = (i % n + n) % n;
      _msg = '';
      _loadStudent();
    });
  }

  void _setValue(int v) {
    v = v.clamp(0, 999);
    setState(() {
      if (v == 0) {
        _values.remove(_code);
      } else {
        _values[_code] = v;
      }
      _syncField();
    });
  }

  int _sum(Map<String, int> m) {
    var t = 0;
    m.forEach((c, h) {
      if (c != 'ПР') t += h;
    });
    return t;
  }

  Future<void> _save({bool next = false}) async {
    final st = _student;
    if (st == null) return;
    final old = Map<String, int>.of(_j.getManualHours(st));
    final cur = Map<String, int>.of(_values);
    await _j.saveManualHours(st, cur);
    if (!mounted) return;
    HapticFeedback.selectionClick();
    setState(() {
      _undo = (student: st, old: old);
      _msg = 'Сохранено: $st · ${_sum(cur)} ч';
    });
    if (next) {
      final saved = _msg;
      _select(_index + 1);
      setState(() => _msg = saved);
    }
  }

  Future<void> _clear() async {
    final st = _student;
    if (st == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
            'Обнулить внесённые часы у «$st»? Отметки из приложения останутся.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Обнулить')),
        ],
      ),
    );
    if (ok != true) return;
    final old = Map<String, int>.of(_j.getManualHours(st));
    await _j.saveManualHours(st, {});
    if (!mounted) return;
    setState(() {
      _undo = (student: st, old: old);
      _values = {};
      _syncField();
      _msg = 'Внесённое обнулено: $st';
    });
  }

  Future<void> _restore() async {
    final u = _undo;
    if (u == null) return;
    await _j.restoreManualHours(u.student, u.old);
    if (!mounted) return;
    setState(() {
      _undo = null;
      _msg = 'Возвращено: ${u.student}';
      if (_student == u.student) _loadStudent();
    });
  }

  Widget _card(ThemePalette pal, {required Widget child}) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: pal.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: pal.line),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _j,
      builder: (context, _) {
        final pal = _pal;
        final students = _j.students;
        final st = _student;

        Widget body;
        if (!_j.isHead) {
          body = Center(
              child: Text('Только для старост.',
                  style: TextStyle(color: pal.mute)));
        } else if (st == null) {
          body = Center(
              child: Text('Список студентов пуст.',
                  style: TextStyle(color: pal.mute)));
        } else {
          final now = _j.calculateStats()[st];
          final nowText = now == null
              ? ''
              : 'В журнале сейчас: всего ${now.total} ч' +
                  [
                    for (final c in _codes)
                      if ((now.byCode[c] ?? 0) > 0) ' · $c ${now.byCode[c]}'
                  ].join();

          final entered = [
            for (final s in students)
              if (_j.getManualHours(s).isNotEmpty) s
          ];

          body = ListView(
            padding: EdgeInsets.only(
                top: 8,
                bottom: 24 + MediaQuery.of(context).viewPadding.bottom),
            children: [
              _card(
                pal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Предыдущий студент',
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: () => _select(_index - 1),
                        ),
                        Expanded(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: st,
                            dropdownColor: pal.card,
                            style: TextStyle(color: pal.ink, fontSize: 15),
                            items: [
                              for (final s in students)
                                DropdownMenuItem(value: s, child: Text(s)),
                            ],
                            onChanged: (v) {
                              if (v != null) _select(students.indexOf(v));
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Следующий студент',
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: () => _select(_index + 1),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(nowText,
                          style: TextStyle(color: pal.mute, fontSize: 13)),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in _codes)
                          ChoiceChip(
                            selected: _code == c,
                            label: Text(
                                (_values[c] ?? 0) > 0 ? '$c · ${_values[c]}' : c),
                            onSelected: (_) => setState(() {
                              _code = c;
                              _syncField();
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$_code — ${_names[_code]}'
                      '${_code == 'ПР' ? ' (в «Всего» не входит)' : ''}',
                      style: TextStyle(color: pal.mute, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filledTonal(
                          icon: const Icon(Icons.remove_rounded),
                          onPressed: () => _setValue((_values[_code] ?? 0) - 1),
                        ),
                        SizedBox(
                          width: 90,
                          child: TextField(
                            controller: _field,
                            textAlign: TextAlign.center,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            style: TextStyle(
                                color: pal.ink,
                                fontSize: 26,
                                fontWeight: FontWeight.w800),
                            decoration: const InputDecoration(
                                hintText: '0', suffixText: 'ч'),
                            onChanged: (t) {
                              final v = int.tryParse(t) ?? 0;
                              setState(() {
                                if (v == 0) {
                                  _values.remove(_code);
                                } else {
                                  _values[_code] = v;
                                }
                              });
                            },
                          ),
                        ),
                        IconButton.filledTonal(
                          icon: const Icon(Icons.add_rounded),
                          onPressed: () => _setValue((_values[_code] ?? 0) + 1),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text.rich(TextSpan(
                      style: TextStyle(color: pal.ink, fontSize: 14),
                      children: [
                        const TextSpan(text: 'Вносится сейчас: '),
                        TextSpan(
                            text: '${_sum(_values)}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        const TextSpan(text: ' ч'),
                      ],
                    )),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                              onPressed: _save, child: const Text('Сохранить')),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                              onPressed: () => _save(next: true),
                              child: const Text('Сохранить и дальше')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (_undo != null)
                          Expanded(
                            child: OutlinedButton(
                                onPressed: _restore,
                                child: const Text('↶ Вернуть прежнее')),
                          ),
                        if (_undo != null) const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red.shade400),
                            onPressed: _clear,
                            child: const Text('Обнулить внесённое'),
                          ),
                        ),
                      ],
                    ),
                    if (_msg.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_msg,
                            style: TextStyle(color: pal.mute, fontSize: 12.5)),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Внесённые часы добавляются к отметкам из приложения. '
                        '«Всего» считается без ПР.',
                        style: TextStyle(color: pal.mute, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              _card(
                pal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Уже внесено',
                        style: TextStyle(
                            color: pal.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    if (entered.isEmpty)
                      Text('Пока ничего не внесено.',
                          style: TextStyle(color: pal.mute)),
                    for (final s in entered)
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _select(students.indexOf(s)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: s == st ? pal.soft : null,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                  child: Text(s,
                                      style: TextStyle(color: pal.ink))),
                              Text(
                                [
                                  for (final c in _codes)
                                    if ((_j.getManualHours(s)[c] ?? 0) > 0)
                                      '$c ${_j.getManualHours(s)[c]}'
                                ].join(' · '),
                                style:
                                    TextStyle(color: pal.mute, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: pal.card,
            foregroundColor: pal.ink,
            elevation: 0,
            title: const Text('Часы по видам пропусков',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ),
          body: body,
        );
      },
    );
  }
}
