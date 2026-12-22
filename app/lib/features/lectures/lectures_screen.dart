import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/journal_service.dart';
import 'lectures_service.dart';
import '../../core/theme/theme_registry.dart';
import 'pdf_view_screen.dart';
import '../../shared/ui_kit.dart';

/// Раздел «Лекции»: список папок и файлов с сайта, просмотр PDF.
/// Остальные форматы (PPTX, DOCX и т. д.) открываются во внешнем приложении.
class LecturesScreen extends StatefulWidget {
  const LecturesScreen({super.key, required this.journal});

  final JournalController journal;

  @override
  State<LecturesScreen> createState() => _LecturesScreenState();
}

class _Crumb {
  const _Crumb(this.id, this.name);
  final String id;
  final String name;
}

enum _SortKey { name, date, size, type }

const _sortLabels = {
  _SortKey.name: 'Имя',
  _SortKey.date: 'Дата',
  _SortKey.size: 'Размер',
  _SortKey.type: 'Тип',
};

class _LecturesScreenState extends State<LecturesScreen> {
  late final LecturesService _svc;
  final List<_Crumb> _stack = [const _Crumb('root', 'Лекции')];
  List<LectureNode> _items = [];
  bool _loading = true;
  String? _error;
  String? _busy;
  _SortKey _sortKey = _SortKey.name;
  int _sortDir = 1;

  @override
  void initState() {
    super.initState();
    _svc = LecturesService(widget.journal.libKey);
    _loadSort().then((_) => _load());
  }

  Future<void> _loadSort() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString('lib.sort');
      if (raw == null) return;
      final o = jsonDecode(raw) as Map<String, dynamic>;
      _sortKey = _SortKey.values.firstWhere(
        (k) => k.name == o['k'],
        orElse: () => _SortKey.name,
      );
      _sortDir = o['d'] == -1 ? -1 : 1;
    } catch (_) {}
  }

  Future<void> _saveSort() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(
          'lib.sort', jsonEncode({'k': _sortKey.name, 'd': _sortDir}));
    } catch (_) {}
  }

  Future<void> _load({bool force = false}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (force) await _svc.manifest(force: true);
      final list = await _svc.children(_stack.last.id);
      if (!mounted) return;
      setState(() {
        _items = _sorted(list);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _explain(e);
        _loading = false;
      });
    }
  }

  String _explain(Object e) {
    if (e is LecturesKeyError) {
      return e.missing
          ? 'Ключ лекций не задан. Попросите админа вставить его на сайте: '
              'Админ → Ключ лекций. После этого обновите список.'
          : 'Ключ лекций не подходит. Проверьте его на сайте: '
              'Админ → Ключ лекций.';
    }
    if (e is LecturesHttpError && e.code == 404) {
      return 'Лекции пока не опубликованы.';
    }
    return 'Не удалось загрузить: нет сети или сервер недоступен.';
  }

  // ---- сортировка, как на сайте ----

  static String _norm(String s) => s.toLowerCase().replaceAll('ё', 'е');

  static int _nat(String a, String b) {
    final re = RegExp(r'\d+|\D+');
    final x = re.allMatches(_norm(a)).map((m) => m.group(0)!).toList();
    final y = re.allMatches(_norm(b)).map((m) => m.group(0)!).toList();
    final n = x.length < y.length ? x.length : y.length;
    for (var i = 0; i < n; i++) {
      final p = x[i], q = y[i];
      final pd = RegExp(r'^\d').hasMatch(p), qd = RegExp(r'^\d').hasMatch(q);
      int c;
      if (pd && qd) {
        final pa = p.replaceFirst(RegExp(r'^0+(?=\d)'), '');
        final qa = q.replaceFirst(RegExp(r'^0+(?=\d)'), '');
        c = pa.length != qa.length
            ? pa.length.compareTo(qa.length)
            : pa.compareTo(qa);
      } else {
        c = p.compareTo(q);
      }
      if (c != 0) return c;
    }
    return x.length.compareTo(y.length);
  }

  int _cmpFiles(LectureNode a, LectureNode b) {
    int r;
    switch (_sortKey) {
      case _SortKey.name:
        r = _nat(a.name, b.name);
        break;
      case _SortKey.date:
        r = a.time.compareTo(b.time);
        break;
      case _SortKey.size:
        r = a.size.compareTo(b.size);
        break;
      case _SortKey.type:
        r = a.ext.compareTo(b.ext);
        break;
    }
    return r != 0 ? r * _sortDir : _nat(a.name, b.name);
  }

  List<LectureNode> _sorted(List<LectureNode> src) {
    final dirs = src.where((n) => n.isDir).toList()
      ..sort((a, b) => _sortKey == _SortKey.name
          ? _nat(a.name, b.name) * _sortDir
          : _nat(a.name, b.name));
    final files = src.where((n) => !n.isDir).toList()..sort(_cmpFiles);
    return [...dirs, ...files];
  }

  void _setSort(_SortKey k) {
    setState(() {
      if (_sortKey == k) {
        _sortDir = -_sortDir;
      } else {
        _sortKey = k;
        _sortDir = (k == _SortKey.date || k == _SortKey.size) ? -1 : 1;
      }
      _items = _sorted(_items);
    });
    _saveSort();
  }

  // ---- действия ----

  void _up() {
    if (_stack.length <= 1) return;
    setState(() => _stack.removeLast());
    _load();
  }

  Future<void> _open(LectureNode n) async {
    if (_busy != null) return;
    if (n.isDir) {
      setState(() => _stack.add(_Crumb(n.id, n.name)));
      await _load();
      return;
    }
    setState(() => _busy = 'Расшифровка «${n.name}»…');
    try {
      final file = await _svc.fileFor(n);
      if (!mounted) return;
      setState(() => _busy = null);
      if (n.isPdf) {
        await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => PdfViewScreen(
            file: file,
            title: n.name,
            palette: _palette,
          ),
        ));
      } else {
        final res = await OpenFilex.open(file.path);
        if (res.type != ResultType.done && mounted) {
          _toast('Нет приложения для файла «${n.ext.isEmpty ? n.name : n.ext}»');
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = null);
      _toast(_explain(e));
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _clearCache() async {
    final size = await LecturesService.cacheSize();
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Очистить кэш лекций?'),
        content: Text(
            'Расшифрованные файлы на телефоне (${_fmtSize(size)}) будут удалены. '
            'При следующем открытии они скачаются заново.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Очистить')),
        ],
      ),
    );
    if (ok != true) return;
    await LecturesService.clearCache();
    if (mounted) _toast('Кэш очищен');
  }

  ThemePalette get _palette => resolveActivePalette(
      widget.journal.themeId, widget.journal.themeBrightness);

  // ---- вид ----

  static String _fmtSize(int n) {
    if (n < 1024) return '$n Б';
    if (n < 1048576) return '${(n / 1024).round()} КБ';
    if (n < 1073741824) {
      return '${(n / 1048576).toStringAsFixed(n < 10485760 ? 1 : 0)} МБ';
    }
    return '${(n / 1073741824).toStringAsFixed(2)} ГБ';
  }

  static String _fmtDate(int ms) {
    if (ms <= 0) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    const m = [
      'янв.', 'февр.', 'мар.', 'апр.', 'мая', 'июн.',
      'июл.', 'авг.', 'сент.', 'окт.', 'нояб.', 'дек.'
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  static String _icon(LectureNode n) {
    if (n.isDir) return '📁';
    final m = n.mime;
    if (m.contains('pdf')) return '📕';
    if (m.contains('word') || m.contains('document')) return '📄';
    if (m.contains('presentation') || m.contains('powerpoint')) return '📊';
    if (m.contains('sheet') || m.contains('excel')) return '📗';
    if (m.startsWith('image')) return '🖼️';
    if (m.startsWith('video')) return '🎞️';
    if (m.startsWith('audio')) return '🎧';
    return '📎';
  }

  Widget _sortBar(ThemePalette pal) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final k in _SortKey.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: _sortKey == k,
                label: Text(
                  _sortLabels[k]! +
                      (_sortKey == k
                          ? (((k == _SortKey.date || k == _SortKey.size)
                                  ? _sortDir == -1
                                  : _sortDir == 1)
                              ? ' ↓'
                              : ' ↑')
                          : ''),
                ),
                onSelected: (_) => _setSort(k),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(LectureNode n, ThemePalette pal) {
    final sub = n.isDir
        ? null
        : [_fmtSize(n.size), _fmtDate(n.time)]
            .where((s) => s.isNotEmpty)
            .join(' · ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Material(
        color: pal.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _open(n),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: pal.line),
            ),
            child: Row(
              children: [
                Text(_icon(n), style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: pal.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w600),
                      ),
                      if (sub != null && sub.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(sub,
                              style: TextStyle(color: pal.mute, fontSize: 12.5)),
                        ),
                    ],
                  ),
                ),
                if (n.isDir) Icon(Icons.chevron_right_rounded, color: pal.mute),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(String text, ThemePalette pal, {bool retry = true}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text,
                textAlign: TextAlign.center,
                style: TextStyle(color: pal.mute, fontSize: 15, height: 1.35)),
            if (retry) ...[
              const SizedBox(height: 14),
              FilledButton.tonal(
                onPressed: () => _load(force: true),
                child: const Text('Обновить'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final pal = _palette;
        final atRoot = _stack.length <= 1;
        return PopScope(
          canPop: atRoot,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _up();
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: pal.card,
              foregroundColor: pal.ink,
              elevation: 0,
              leading: IconButton(
                icon: Icon(
                    atRoot ? Icons.close_rounded : Icons.arrow_back_rounded),
                onPressed: () =>
                    atRoot ? Navigator.of(context).pop() : _up(),
              ),
              title: Text(
                _stack.last.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              actions: [
                IconButton(
                  tooltip: 'Обновить',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => _load(force: true),
                ),
                IconButton(
                  tooltip: 'Очистить кэш',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: _clearCache,
                ),
              ],
            ),
            body: Column(
              children: [
                if (_busy != null) ...[
                  const LinearProgressIndicator(minHeight: 3),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(_busy!,
                        style: TextStyle(color: pal.mute, fontSize: 13)),
                  ),
                ],
                if (!_loading && _error == null && _items.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _sortBar(pal),
                  const SizedBox(height: 4),
                ],
                Expanded(
                  child: _loading
                      ? SkeletonList(base: pal.card)
                      : _error != null
                          ? _message(_error!, pal)
                          : _items.isEmpty
                              ? EmptyState(
                                  emoji: '📚',
                                  title: 'Здесь пока пусто',
                                  subtitle: 'Потяните вниз, чтобы обновить',
                                  color: pal.card,
                                  mute: pal.mute,
                                )
                              : RefreshIndicator(
                                  onRefresh: () => _load(force: true),
                                  child: ListView.builder(
                                    padding: EdgeInsets.only(
                                        top: 4,
                                        bottom: 16 +
                                            MediaQuery.of(context)
                                                .viewPadding
                                                .bottom),
                                    itemCount: _items.length,
                                    itemBuilder: (_, i) => _row(_items[i], pal),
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
