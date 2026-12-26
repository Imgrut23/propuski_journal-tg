import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'codes_service.dart';
import '../../core/journal_service.dart';

/// «Кодексы»: полка с книгами → содержание → статья.
class CodesScreen extends StatefulWidget {
  const CodesScreen({super.key, required this.journal});

  final JournalController journal;

  @override
  State<CodesScreen> createState() => _CodesScreenState();
}

const _bookColors = [
  Color(0xFF7D2431),
  Color(0xFF1D4A74),
  Color(0xFF7A5314),
  Color(0xFF17594A),
];
const _gold = Color(0xFFF3DC9C);
const _paper = Color(0xFFFBF3DF);
const _ink = Color(0xFF35261A);
const _muted = Color(0xFF7A6850);
const _rule = Color(0xFFBBA77C);

class _CodesScreenState extends State<CodesScreen> {
  List<LawCode> _codes = [];
  bool _loading = true;
  int? _codeIdx; // открытая книга
  int? _artIdx; // открытая статья (индекс в code.articles)
  String _query = '';
  bool _onlyFav = false;
  Set<String> _fav = {};
  double _font = 16;
  double _listOffset = 0;
  // Где начинается каждая строка оглавления (строки разной высоты).
  List<double> _tops = const [0];
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _font = p.getDouble('codes:font') ?? 16;
        _fav = (p.getStringList('codes:fav') ?? const []).toSet();
      });
    });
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

  void _resize(double d) {
    setState(() => _font = (_font + d).clamp(13.0, 24.0));
    SharedPreferences.getInstance()
        .then((p) => p.setDouble('codes:font', _font));
  }

  void _toggleFav(String key) {
    setState(() => _fav.contains(key) ? _fav.remove(key) : _fav.add(key));
    SharedPreferences.getInstance()
        .then((p) => p.setStringList('codes:fav', _fav.toList()));
  }

  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Назад в содержание, на то же место.
  void _toContents() {
    setState(() => _artIdx = null);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_listOffset);
    });
  }

  void _up() {
    if (_artIdx != null) {
      _toContents();
    } else {
      setState(() {
        _codeIdx = null;
        _query = '';
        _onlyFav = false;
        _searchCtrl.clear();
      });
    }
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
    final open = _codeIdx != null && _codes.isNotEmpty;
    final ci = open ? _codeIdx!.clamp(0, _codes.length - 1) : 0;
    final color = _bookColors[ci % _bookColors.length];
    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _up();
      },
      child: Scaffold(
        backgroundColor: open ? color : const Color(0xFFEBDAB6),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                child: !open
                    ? _shelf(context)
                    : _artIdx == null
                        ? _contents(context, _codes[ci], color)
                        : _article(context, _codes[ci], color),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Полка ----------

  Widget _shelf(BuildContext context) {
    Widget plank() => Container(
          height: 14,
          margin: const EdgeInsets.only(bottom: 26),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFB98552), Color(0xFF7A4F2B)],
            ),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black26, blurRadius: 10, offset: Offset(0, 7)),
            ],
          ),
        );
    Widget book(int i) => Expanded(
          child: i >= _codes.length
              ? const SizedBox()
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: AspectRatio(
                    aspectRatio: 0.72,
                    child: _Book(
                      color: _bookColors[i % _bookColors.length],
                      title: _codes[i].shortName.isNotEmpty
                          ? _codes[i].shortName
                          : _codes[i].topic,
                      sub: _codes[i].topic,
                      onTap: () {
                        _listOffset = 0;
                        setState(() => _codeIdx = i);
                      },
                    ),
                  ),
                ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Кодексы',
                  style: TextStyle(
                      color: _ink,
                      fontSize: 30,
                      fontFamily: 'serif',
                      fontWeight: FontWeight.w700)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              style: TextButton.styleFrom(foregroundColor: _ink),
              child: const Text('Закрыть'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: _ink))
              : _codes.isEmpty
                  ? const Center(
                      child: Text('Кодексы не найдены',
                          style: TextStyle(color: _ink)))
                  : ListView(
                      children: [
                        for (var i = 0; i < _codes.length; i += 2) ...[
                          Row(children: [book(i), book(i + 1)]),
                          plank(),
                        ],
                      ],
                    ),
        ),
      ],
    );
  }

  // ---------- Общие части открытой книги ----------

  Widget _header(LawCode code, IconData star, String tip, VoidCallback onStar) =>
      Row(
        children: [
          TextButton(
            onPressed: () {
              setState(() => _artIdx = null);
              _up();
            },
            style: TextButton.styleFrom(foregroundColor: _gold),
            child: const Text('‹ Полка'),
          ),
          Expanded(
            child: Text(code.shortName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: _gold,
                    fontSize: 20,
                    fontFamily: 'serif',
                    fontWeight: FontWeight.w700)),
          ),
          SizedBox(
            width: 72,
            child: IconButton(
              tooltip: tip,
              icon: Icon(star, color: _gold),
              onPressed: onStar,
            ),
          ),
        ],
      );

  Widget _page({required Widget child}) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.horizontal(
              left: Radius.circular(4), right: Radius.circular(14)),
          gradient: LinearGradient(
            colors: [Color(0xFFD9CFB8), _paper],
            stops: [0, 0.07],
          ),
          boxShadow: [
            BoxShadow(color: Color(0xFFCDBF9E), offset: Offset(5, 0)),
          ],
        ),
        child: child,
      );

  // ---------- Содержание ----------

  /// Номер статьи для шкалы. В данных «381-4» записано как «3814»,
  /// а статей больше 999 нет, поэтому берём первые три цифры.
  static int _num(CodeArticle a) {
    final d = RegExp(r'^\d+').stringMatch(a.number) ?? '';
    return int.tryParse(d.length > 3 ? d.substring(0, 3) : d) ?? 0;
  }

  static const _titleStyle = TextStyle(
      color: _ink, fontSize: 14.5, height: 1.2, fontFamily: 'serif');
  static const _noteStyle = TextStyle(color: _muted, fontSize: 11.5);

  /// Высота строки под полное название статьи.
  double _rowHeight(BuildContext context, CodeArticle a, double width) {
    final base = DefaultTextStyle.of(context).style;
    final scaler = MediaQuery.textScalerOf(context);
    double measure(String text, TextStyle style, int? lines) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: base.merge(style)),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
        maxLines: lines,
      )..layout(maxWidth: width);
      final h = tp.height;
      tp.dispose();
      return h;
    }

    final note = _snippet(a);
    final h = measure(a.title, _titleStyle, null) +
        (note.isEmpty ? 0 : measure(note, _noteStyle, 1)) +
        18;
    final min = scaler.scale(56);
    return (h > min ? h : min).ceilToDouble();
  }

  Widget _contents(BuildContext context, LawCode code, Color color) {
    var list = _filter(code);
    if (_onlyFav) {
      list = list.where((a) => _fav.contains('${code.id}|${a.number}')).toList();
    }
    final showScale =
        _query.trim().isEmpty && !_onlyFav && code.articles.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
            code,
            _onlyFav ? Icons.star_rounded : Icons.star_border_rounded,
            _onlyFav ? 'Все статьи' : 'Избранное', () {
          setState(() => _onlyFav = !_onlyFav);
          _toTop();
        }),
        const SizedBox(height: 6),
        TextField(
          controller: _searchCtrl,
          onChanged: (v) {
            setState(() => _query = v);
            _toTop();
          },
          style: const TextStyle(color: _ink),
          cursorColor: _ink,
          decoration: InputDecoration(
            hintText: 'Номер статьи или слово…',
            hintStyle: const TextStyle(color: _muted),
            prefixIcon: const Icon(Icons.search_rounded, color: _muted),
            filled: true,
            fillColor: _paper,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _page(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 14, 6),
                        child: Text(
                          _onlyFav
                              ? 'Избранное'
                              : _query.trim().isEmpty
                                  ? 'Содержание'
                                  : 'Найдено: ${list.length}',
                          style: TextStyle(
                              color: color,
                              fontSize: 20,
                              fontFamily: 'serif',
                              fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Divider(height: 2, thickness: 2, color: _rule),
                      Expanded(
                        child: list.isEmpty
                            ? Center(
                                child: Text(
                                  _onlyFav
                                      ? 'Нажмите ☆ в статье,\nчтобы добавить её сюда'
                                      : 'Ничего не найдено',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: _muted),
                                ),
                              )
                            : LayoutBuilder(
                                builder: (context, box) {
                                  // Минус отступы строки и колонка номера.
                                  final w = box.maxWidth - 16 - 10 - 42 - 6;
                                  final heights = [
                                    for (final a in list)
                                      _rowHeight(context, a, w)
                                  ];
                                  final tops = <double>[0];
                                  for (final h in heights) {
                                    tops.add(tops.last + h);
                                  }
                                  _tops = tops;
                                  return ListView.builder(
                                    controller: _scroll,
                                    itemExtentBuilder: (i, _) =>
                                        i < heights.length ? heights[i] : null,
                                    itemCount: list.length,
                                    itemBuilder: (_, i) =>
                                        _line(code, list[i], color),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showScale) ...[
                const SizedBox(width: 10),
                _scale(code),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _line(LawCode code, CodeArticle a, Color color) {
    final note = _snippet(a);
    return InkWell(
      onTap: () {
        FocusScope.of(context).unfocus();
        _listOffset = _scroll.hasClients ? _scroll.offset : 0;
        setState(() => _artIdx = code.articles.indexOf(a));
      },
      child: Container(
        margin: const EdgeInsets.only(left: 16, right: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0x66BBA77C))),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(a.number,
                    style: TextStyle(
                        color: color,
                        fontSize: 17,
                        fontFamily: 'serif',
                        fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.title, style: _titleStyle),
                  if (note.isNotEmpty)
                    Text(note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _noteStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Быстрый переход: статьи 1, 100, 200… до последней сотни кодекса.
  Widget _scale(LawCode code) {
    var max = 0;
    for (final a in code.articles) {
      if (_num(a) > max) max = _num(a);
    }
    final marks = [1, for (var n = 100; n <= max; n += 100) n];
    return Container(
      width: 44,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(22),
      ),
      child: AnimatedBuilder(
        animation: _scroll,
        builder: (_, __) {
          var current = 0;
          if (_scroll.hasClients) {
            // Первая строка, видимая больше чем наполовину.
            var i = 0;
            while (i < code.articles.length - 1 &&
                i + 1 < _tops.length &&
                (_tops[i] + _tops[i + 1]) / 2 < _scroll.offset) {
              i++;
            }
            final h = _num(code.articles[i]) ~/ 100 * 100;
            current = h == 0 ? 1 : h;
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: marks.length,
            itemBuilder: (_, k) {
              final n = marks[k];
              final on = n == current;
              return InkWell(
                onTap: () {
                  if (!_scroll.hasClients) return;
                  HapticFeedback.selectionClick();
                  final i = code.articles.indexWhere((a) => _num(a) >= n);
                  if (i < 0 || i >= _tops.length) return;
                  _scroll.jumpTo(_tops[i]
                      .clamp(0.0, _scroll.position.maxScrollExtent));
                },
                child: Container(
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: on ? _gold : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: FittedBox(
                    child: Text('$n',
                        style: TextStyle(
                            color: on ? _ink : _gold,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // ---------- Статья ----------

  Widget _article(BuildContext context, LawCode code, Color color) {
    final i = _artIdx!.clamp(0, code.articles.length - 1);
    final art = code.articles[i];
    final key = '${code.id}|${art.number}';
    final hasPrev = i > 0;
    final hasNext = i < code.articles.length - 1;

    Widget button(String label, VoidCallback? onTap) => Expanded(
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: _gold,
              disabledForegroundColor: _gold.withOpacity(0.35),
              side: const BorderSide(color: _gold, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.fade),
          ),
        );
    Widget tool(IconData icon, String tip, VoidCallback onTap) => IconButton(
          tooltip: tip,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon, size: 20, color: _muted),
          onPressed: onTap,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
            code,
            _fav.contains(key)
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            'В избранное',
            () => _toggleFav(key)),
        const SizedBox(height: 6),
        Expanded(
          child: GestureDetector(
            // свайп листает статьи
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v < -250 && hasNext) setState(() => _artIdx = i + 1);
              if (v > 250 && hasPrev) setState(() => _artIdx = i - 1);
            },
            child: _page(
              child: SingleChildScrollView(
                key: ValueKey(key),
                padding: const EdgeInsets.fromLTRB(20, 16, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('СТАТЬЯ ${art.number}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: color,
                            fontSize: 13,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(art.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: _ink,
                            fontSize: 21,
                            height: 1.25,
                            fontFamily: 'serif',
                            fontWeight: FontWeight.w700)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        tool(Icons.text_decrease_rounded, 'Меньше шрифт',
                            () => _resize(-1)),
                        tool(Icons.text_increase_rounded, 'Крупнее шрифт',
                            () => _resize(1)),
                        tool(Icons.copy_rounded, 'Скопировать статью', () {
                          Clipboard.setData(ClipboardData(
                              text:
                                  'Статья ${art.number}. ${art.title}\n\n${art.text}'));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Статья скопирована')),
                          );
                        }),
                      ],
                    ),
                    const Divider(thickness: 2, color: _rule),
                    const SizedBox(height: 8),
                    SelectionArea(
                      child: _ArticleText(
                          text: art.text, accent: color, size: _font),
                    ),
                    Text('— ${i + 1} из ${code.articles.length} —',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: _muted, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            button(
                hasPrev ? '‹ Ст. ${code.articles[i - 1].number}' : '‹',
                hasPrev ? () => setState(() => _artIdx = i - 1) : null),
            const SizedBox(width: 8),
            button('Оглавление', _toContents),
            const SizedBox(width: 8),
            button(
                hasNext ? 'Ст. ${code.articles[i + 1].number} ›' : '›',
                hasNext ? () => setState(() => _artIdx = i + 1) : null),
          ],
        ),
      ],
    );
  }
}

/// Книга: корешок, обрез страниц, золотая рамка и закладка.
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

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Stack(
          children: [
            const Positioned(
              right: 0,
              top: 6,
              bottom: 6,
              width: 12,
              child: ColoredBox(color: Color(0xFFEFE4C8)),
            ),
            Positioned.fill(
              right: 6,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(5), right: Radius.circular(12)),
                  gradient: LinearGradient(
                    colors: [
                      Color.lerp(color, Colors.black, 0.35)!,
                      Color.lerp(color, Colors.white, 0.15)!,
                      Color.lerp(color, Colors.black, 0.25)!,
                      color,
                    ],
                    stops: const [0, 0.08, 0.13, 0.17],
                  ),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black38,
                        blurRadius: 12,
                        offset: Offset(6, 8)),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(28, 12, 10, 12),
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: _gold, width: 2)),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: 110,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('⚖', style: TextStyle(color: _gold)),
                          Text(title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: _gold,
                                  fontSize: 32,
                                  fontFamily: 'serif',
                                  fontWeight: FontWeight.w700)),
                          Text(sub,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: _gold,
                                  fontSize: 12,
                                  fontFamily: 'serif')),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(
              right: 26,
              top: 0,
              child: Icon(Icons.bookmark_rounded,
                  color: Color(0xFFD9B44A), size: 30),
            ),
          ],
        ),
      );
}

/// Текст статьи по абзацам: номера частей и пунктов выделены,
/// пункты сдвинуты, примечания — приглушённые.
class _ArticleText extends StatelessWidget {
  const _ArticleText(
      {required this.text, required this.accent, required this.size});
  final String text;
  final Color accent;
  final double size;

  static final _number = RegExp(r'^(\d+(?:[.\-]\d+)*[.)])\s+');

  @override
  Widget build(BuildContext context) {
    final lines =
        text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final l in lines) _paragraph(l)],
    );
  }

  Widget _paragraph(String line) {
    final m = _number.firstMatch(line);
    final number = m?.group(1);
    final isItem = number != null && number.endsWith(')');
    final isNote = line.startsWith('Примечани');
    final style = TextStyle(
      color: isNote ? _muted : _ink,
      fontFamily: 'serif',
      fontSize: isNote ? size - 1.5 : size,
      height: 1.55,
    );
    return Padding(
      padding: EdgeInsets.only(left: isItem ? 14 : 0, bottom: isItem ? 6 : 12),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            if (number != null)
              TextSpan(
                text: '$number ',
                style:
                    TextStyle(color: accent, fontWeight: FontWeight.w800),
              ),
            TextSpan(text: m == null ? line : line.substring(m.end)),
          ],
        ),
      ),
    );
  }
}
