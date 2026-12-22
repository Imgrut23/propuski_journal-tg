import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'codes_service.dart';
import '../../core/journal_service.dart';
import '../../core/theme/theme_registry.dart';
import '../../shared/material_page.dart';
import '../../shared/ui_kit.dart';

/// «⚖️ Кодексы»: карточки кодексов → список статей с поиском → статья.
/// Открывается отдельной страницей поверх приложения, как оверлей на сайте.
class CodesScreen extends StatefulWidget {
  const CodesScreen({super.key, required this.journal});

  final JournalController journal;

  @override
  State<CodesScreen> createState() => _CodesScreenState();
}

class _CodesScreenState extends State<CodesScreen> {
  List<LawCode> _codes = [];
  bool _loading = true;
  int? _codeIdx; // открытый кодекс
  int? _artIdx; // открытая статья (индекс в code.articles)
  String _query = '';
  int _shown = 40;
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scroll = ScrollController();
  double _listOffset = 0;

  @override
  void initState() {
    super.initState();
    CodesRepository.load().then((list) {
      if (mounted) {
        setState(() {
          _codes = list;
          _loading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  ThemePalette get _pal => resolveActivePalette(
    widget.journal.themeId,
    widget.journal.themeBrightness,
  );

  static String _emoji(LawCode c) {
    final t = '${c.topic} ${c.name}'.toLowerCase();
    if (RegExp(r'уголовн.*процесс').hasMatch(t)) return '🕵️';
    if (t.contains('уголовн')) return '🔨';
    if (RegExp(r'гражданск.*процесс|судопроизводств').hasMatch(t)) {
      return '🏛️';
    }
    if (t.contains('гражданск')) return '📜';
    if (t.contains('налогов')) return '💰';
    if (t.contains('таможен')) return '🛃';
    if (t.contains('админист')) return '🚔';
    if (t.contains('труд')) return '👷';
    if (RegExp(r'брак|семь').hasMatch(t)) return '👪';
    if (t.contains('жилищ')) return '🏠';
    if (t.contains('земельн')) return '🌱';
    if (t.contains('хозяйств')) return '🏢';
    return '📕';
  }

  void _up() {
    setState(() {
      if (_artIdx != null) {
        _artIdx = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) _scroll.jumpTo(_listOffset);
        });
      } else {
        _codeIdx = null;
        _query = '';
        _searchCtrl.clear();
      }
    });
  }

  List<CodeArticle> _filter(LawCode code) {
    final q = _query.trim().toLowerCase().replaceAll('ё', 'е');
    if (q.isEmpty) return code.articles;

    final numMatch = RegExp(r'^(?:ст(?:атья|\.)?\s*)?(\d+(?:-\d+)?)\.?$')
        .firstMatch(q);
    if (numMatch != null) {
      final n = numMatch.group(1)!;
      final exact = code.articles.where((a) => a.number == n).toList();
      final prefix = code.articles
          .where((a) => a.number != n && a.number.startsWith(n))
          .toList();
      if (exact.isNotEmpty || prefix.isNotEmpty) return [...exact, ...prefix];
    }

    final words = q
        .split(RegExp(r'[^a-zа-я0-9\-]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return code.articles;
    return code.articles.where((a) {
      for (final w in words) {
        if (!a.titleLower.contains(w) && !a.textLower.contains(w)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  String _snippet(CodeArticle a) {
    final q = _query.trim().toLowerCase().replaceAll('ё', 'е');
    if (q.isEmpty) return '';
    final words = q
        .split(RegExp(r'[^a-zа-я0-9\-]+'))
        .where((w) => w.length > 1)
        .toList();
    for (final w in words) {
      final p = a.textLower.indexOf(w);
      if (p >= 0) {
        final from = (p - 50).clamp(0, a.text.length);
        final to = (p + 110).clamp(0, a.text.length);
        return '${from > 0 ? '…' : ''}${a.text.substring(from, to).replaceAll('\n', ' ')}${to < a.text.length ? '…' : ''}';
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final pal = _pal;

        if (_loading || _codes.isEmpty) {
          return MatPage(
            pal: pal,
            title: '⚖️ Кодексы',
            atRoot: true,
            onUp: () {},
            body: _loading
                ? SkeletonList(base: pal.card)
                : EmptyState(
                    emoji: '⚖️',
                    title: 'Кодексы не найдены',
                    subtitle: 'Проверьте интернет и откройте раздел ещё раз',
                    color: pal.card,
                    mute: pal.mute,
                  ),
          );
        }

        // Уровень 1: карточки кодексов.
        if (_codeIdx == null) {
          return MatPage(
            pal: pal,
            title: '⚖️ Кодексы',
            atRoot: true,
            onUp: () {},
            body: matGrid([
              for (var i = 0; i < _codes.length; i++)
                _Book(
                  color: _bookColors[i % _bookColors.length],
                  title: _codes[i].shortName.isNotEmpty
                      ? _codes[i].shortName
                      : _codes[i].topic,
                  sub: _codes[i].topic,
                  onTap: () => setState(() {
                    _codeIdx = i;
                    _shown = 40;
                    _listOffset = 0;
                  }),
                ),
            ]),
          );
        }

        final code = _codes[_codeIdx!.clamp(0, _codes.length - 1)];

        // Уровень 3: статья.
        if (_artIdx != null) {
          final i = _artIdx!.clamp(0, code.articles.length - 1);
          final art = code.articles[i];
          Widget nav(String text, int? target) => Expanded(
            child: OutlinedButton(
              onPressed: target == null
                  ? null
                  : () => setState(() {
                      _artIdx = target;
                      if (_scroll.hasClients) _scroll.jumpTo(0);
                    }),
              style: OutlinedButton.styleFrom(
                foregroundColor: pal.ink,
                side: BorderSide(color: pal.mute.withOpacity(0.35)),
              ),
              child: Text(text, maxLines: 1, overflow: TextOverflow.fade),
            ),
          );
          return MatPage(
            pal: pal,
            title: '${code.shortName} · Статья ${art.number}',
            atRoot: false,
            onUp: _up,
            body: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Row(
                  children: [
                    nav(
                      i > 0 ? '‹ Ст. ${code.articles[i - 1].number}' : '‹',
                      i > 0 ? i - 1 : null,
                    ),
                    const SizedBox(width: 8),
                    nav(
                      i < code.articles.length - 1
                          ? 'Ст. ${code.articles[i + 1].number} ›'
                          : '›',
                      i < code.articles.length - 1 ? i + 1 : null,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Статья ${art.number}. ${art.title}',
                        style: TextStyle(
                          color: pal.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                          height: 1.25,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Скопировать статью',
                      icon: Icon(Icons.copy_rounded, size: 20, color: pal.mute),
                      onPressed: () {
                        Clipboard.setData(
                          ClipboardData(
                            text:
                                'Статья ${art.number}. ${art.title}\n\n${art.text}',
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Статья скопирована')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _Fade(
                  key: ValueKey(art.number),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F1E3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SelectableText(
                      art.text,
                      style: const TextStyle(
                          color: Color(0xFF33291F), height: 1.55, fontSize: 15.5),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Уровень 2: список статей кодекса.
        final list = _filter(code);
        final shown = list.length < _shown ? list.length : _shown;
        return MatPage(
          pal: pal,
          title: '${code.shortName} · ${code.topic}',
          atRoot: false,
          onUp: _up,
          top: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MatSearch(
                pal: pal,
                controller: _searchCtrl,
                hint: 'Номер статьи (напр. 105) или текст…',
                onChanged: (v) => setState(() {
                  _query = v;
                  _shown = 40;
                }),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Text(
                  '${code.topic} · ${_query.trim().isEmpty ? 'статей' : 'найдено'}: ${list.length}',
                  style: TextStyle(color: pal.mute, fontSize: 12),
                ),
              ),
            ],
          ),
          body: list.isEmpty
              ? Center(
                  child: Text(
                    'Ничего не найдено',
                    style: TextStyle(color: pal.mute),
                  ),
                )
              : ListView.separated(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                  itemCount: shown + (list.length > shown ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    if (i >= shown) {
                      return TextButton(
                        onPressed: () => setState(() => _shown += 80),
                        child: Text('Показать ещё (${list.length - shown})'),
                      );
                    }
                    final a = list[i];
                    return MatTile(
                      pal: pal,
                      label: 'Ст. ${a.number}',
                      title: a.title,
                      note: _snippet(a),
                      onTap: () => setState(() {
                        _listOffset = _scroll.hasClients ? _scroll.offset : 0;
                        _artIdx = code.articles.indexOf(a);
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (_scroll.hasClients) _scroll.jumpTo(0);
                        });
                      }),
                    );
                  },
                ),
        );
      },
    );
  }
}

const _bookColors = [
  Color(0xFF7D2431),
  Color(0xFF1D4A74),
  Color(0xFF7A5314),
  Color(0xFF17594A),
];

/// Единственная анимация: плавное появление.
class _Fade extends StatelessWidget {
  const _Fade({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        builder: (_, v, c) => Opacity(opacity: v, child: c),
        child: child,
      );
}

/// Обложка кодекса с золотой рамкой.
class _Book extends StatelessWidget {
  const _Book({
    required this.color,
    required this.title,
    required this.sub,
    required this.onTap,
  });
  final Color color;
  final String title, sub;
  final VoidCallback onTap;

  static const _gold = Color(0xFFF3DC9C);

  @override
  Widget build(BuildContext context) => _Fade(
        child: Material(
          color: color,
          elevation: 6,
          borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(6), right: Radius.circular(14)),
          child: InkWell(
            onTap: onTap,
            child: Container(
              margin: const EdgeInsets.fromLTRB(14, 8, 8, 8),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(border: Border.all(color: _gold)),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 120,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: _gold,
                              fontSize: 24,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(sub,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: _gold, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
