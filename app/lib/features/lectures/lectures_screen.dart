import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/journal_service.dart';
import 'lectures_service.dart';
import 'lectures_upload.dart';
import 'lectures_zip.dart';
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
  late LecturesService _svc;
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
      final asPdf = n.isSlides && n.pdf.isNotEmpty;
      final file = await _svc.fileFor(asPdf
          ? LectureNode(
              id: n.id,
              name: '${n.name}.pdf',
              isDir: false,
              parent: n.parent,
              blob: n.pdf,
            )
          : n);
      if (!mounted) return;
      setState(() => _busy = null);
      if (n.isPdf || asPdf) {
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
          _toast(n.isSlides
              ? 'Просмотр презентации ещё готовится. Обновите список через несколько минут.'
              : 'Нет приложения для файла «${n.ext.isEmpty ? n.name : n.ext}»');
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

  // ---- загрузка (только админ) ----

  static const _tokenKey = 'lib.ghToken';

  Future<String?> _ask(String title, String hint, {bool secret = false}) {
    var value = '';
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          autofocus: true,
          obscureText: secret,
          onChanged: (v) => value = v,
          decoration: InputDecoration(hintText: hint, hintMaxLines: 3),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, value.trim()),
              child: const Text('OK')),
        ],
      ),
    );
  }

  /// Токен и ключ. null — пользователь отменил.
  Future<LecturesUploader?> _uploader() async {
    final prefs = await SharedPreferences.getInstance();
    var token = prefs.getString(_tokenKey) ?? '';
    if (token.isEmpty) {
      if (!mounted) return null;
      token = await _ask('Токен GitHub',
              'Fine-grained токен: Contents → Read and write',
              secret: true) ??
          '';
      if (token.isEmpty) return null;
      await prefs.setString(_tokenKey, token);
    }
    var key = widget.journal.libKey;
    if (key.isEmpty) {
      if (await LecturesUploader.published(token)) {
        throw const UploadError(
            'Лекции уже есть, а ключ не задан. Вставьте его на сайте: '
            'Админ → Ключ лекций.');
      }
      key = newLecturesKey();
      await widget.journal.setLibKey(key);
      _svc = LecturesService(key);
    }
    return LecturesUploader(token: token, keyB64: key);
  }

  Future<void> _runUpload(Future<void> Function(LecturesUploader) job) async {
    if (_busy != null) return;
    try {
      final up = await _uploader();
      if (up == null || !mounted) return;
      await job(up);
    } catch (e) {
      // Неверный токен забываем, чтобы спросить заново.
      if (e is UploadError && (e.code == 401 || e.code == 403)) {
        (await SharedPreferences.getInstance()).remove(_tokenKey);
      }
      if (mounted) {
        _toast(e is UploadError ? e.message : 'Не удалось загрузить: $e');
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _show(List<Map<String, dynamic>> files, String done) async {
    _svc.useList(files);
    await _load();
    if (mounted) _toast('$done Для всех появится через 1–2 минуты.');
  }

  Future<void> _newFolder() async {
    final name = await _ask('Новая папка', 'Например: Уголовное право');
    if (name == null || name.isEmpty) return;
    if (name.contains('/') || name.startsWith('.')) {
      _toast('В названии нельзя «/» и точку в начале');
      return;
    }
    final parent = _stack.last.id;
    await _runUpload((up) async {
      setState(() => _busy = 'Создаю папку «$name»…');
      await _show(await up.createFolder(parent, name), 'Папка создана.');
    });
  }

  Future<void> _addFiles() async {
    final picked = await openFiles();
    if (picked.isEmpty || !mounted) return;
    final parent = _stack.last.id;
    await _runUpload((up) async {
      final nodes = <Map<String, dynamic>>[];
      var skipped = 0;
      for (var i = 0; i < picked.length; i++) {
        final f = picked[i];
        if (await f.length() > 50 * 1048576) {
          skipped++;
          continue;
        }
        if (!mounted) return;
        setState(() =>
            _busy = 'Отправляю ${i + 1} из ${picked.length}: ${f.name}');
        nodes.add(
            await up.uploadBlob(parent, f.name, await f.readAsBytes()));
      }
      if (nodes.isEmpty) {
        throw const UploadError('Файлы больше 50 МБ не загружаются.');
      }
      final files = await up.addFiles(nodes);
      if (!mounted) return;
      await _show(
          files,
          'Загружено: ${nodes.length}.'
          '${skipped > 0 ? ' Пропущено больше 50 МБ: $skipped.' : ''}');
    });
  }

  /// Один ZIP с папками: всё внутри переносится в открытую папку.
  Future<void> _addZip() async {
    final picked = await openFile();
    if (picked == null || !mounted) return;
    if (!picked.name.toLowerCase().endsWith('.zip')) {
      _toast('Выберите файл .zip');
      return;
    }
    final root = _stack.last.id;
    await _runUpload((up) async {
      if (await picked.length() > 300 * 1048576) {
        throw const UploadError(
            'Архив больше 300 МБ. Разделите его на несколько.');
      }
      setState(() => _busy = 'Распаковываю архив…');
      final List<ZipLecture> files;
      try {
        files = await compute(readLecturesZip, await picked.readAsBytes());
      } catch (_) {
        throw const UploadError('Не удалось распаковать этот ZIP.');
      }
      var batch = <Map<String, dynamic>>[];
      var saved = <Map<String, dynamic>>[];
      var done = 0, skipped = 0;
      for (var i = 0; i < files.length; i++) {
        final f = files[i];
        if (f.data.length > 50 * 1048576) {
          skipped++;
          continue;
        }
        if (!mounted) return;
        setState(() =>
            _busy = 'Отправляю ${i + 1} из ${files.length}: ${f.name}');
        final parent = [if (root != 'root') root, ...f.folders].join('/');
        batch.add(await up.uploadBlob(
            parent.isEmpty ? 'root' : parent, f.name, f.data));
        // Сохраняем порциями: при обрыве загруженное не пропадёт.
        if (batch.length >= 10) {
          saved = await up.addFiles(batch);
          done += batch.length;
          batch = [];
        }
      }
      if (batch.isNotEmpty) {
        saved = await up.addFiles(batch);
        done += batch.length;
      }
      if (done == 0) {
        throw const UploadError('В архиве нет файлов до 50 МБ.');
      }
      if (!mounted) return;
      await _show(
          saved,
          'Перенесено файлов: $done.'
          '${skipped > 0 ? ' Пропущено больше 50 МБ: $skipped.' : ''}');
    });
  }

  Future<void> _delete(LectureNode n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(n.isDir ? 'Удалить папку?' : 'Удалить файл?'),
        content: Text(n.isDir
            ? '«${n.name}» и всё внутри пропадёт из «Лекций» у всех.'
            : '«${n.name}» пропадёт из «Лекций» у всех.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Удалить')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _runUpload((up) async {
      setState(() => _busy = 'Удаляю «${n.name}»…');
      await _show(await up.remove(n.id), 'Удалено.');
    });
  }

  void _addMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: const Text('Новая папка'),
              onTap: () {
                Navigator.pop(ctx);
                _newFolder();
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: const Text('Добавить файлы сюда'),
              onTap: () {
                Navigator.pop(ctx);
                _addFiles();
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_zip_outlined),
              title: const Text('Загрузить ZIP с папками'),
              subtitle: const Text('Не закрывайте раздел до конца загрузки'),
              onTap: () {
                Navigator.pop(ctx);
                _addZip();
              },
            ),
            if (widget.journal.libKey.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.key_rounded),
                title: const Text('Скопировать ключ лекций'),
                subtitle: const Text('Для секрета LECTURES_KEY на GitHub'),
                onTap: () {
                  Navigator.pop(ctx);
                  Clipboard.setData(
                      ClipboardData(text: widget.journal.libKey));
                  _toast('Ключ скопирован. Никому его не отправляйте.');
                },
              ),
          ],
        ),
      ),
    );
  }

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
          onLongPress:
              widget.journal.isSuperAdmin ? () => _delete(n) : null,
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
            floatingActionButton: widget.journal.isSuperAdmin && !_loading
                ? FloatingActionButton.extended(
                    onPressed: _busy == null ? _addMenu : null,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Добавить'),
                  )
                : null,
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
