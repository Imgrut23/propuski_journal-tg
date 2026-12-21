import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/theme/theme_registry.dart';

/// Полоска «План лекции / Вопросы» под парой, как на сайте.
/// assets/materials.json получен из data/diary-data.js.
Future<Map<String, dynamic>>? _cache;
Future<Map<String, dynamic>> _load() => _cache ??= rootBundle
    .loadString('assets/materials.json')
    .then((s) => jsonDecode(s) as Map<String, dynamic>);

(String, String?) _parse(String subject, String detail) {
  var name = subject;
  String? topic;
  final own = RegExp(r'^(.*?)\s+т\.\s*([\d.,\-/\s]*\d)', caseSensitive: false)
      .firstMatch(subject);
  if (own != null) {
    name = own.group(1)!;
    topic = own.group(2);
  } else {
    topic = RegExp(r'т\.\s*([\d.,\-/\s]*\d)', caseSensitive: false)
        .firstMatch(detail)
        ?.group(1);
  }
  name = name
      .replaceAll(RegExp(r'\s*\((часть\s*\d+|особенная\s*часть)\)\s*$'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return (name, topic?.replaceAll(RegExp(r'\s+'), ''));
}

(int, int)? _range(String k) {
  final m = RegExp(r'^(\d+)(?:-(\d+))?$').firstMatch(k.split('/').first.trim());
  if (m == null) return null;
  final a = int.parse(m.group(1)!);
  return (a, int.parse(m.group(2) ?? m.group(1)!));
}

List? _find(Map<String, dynamic> themes, String topic) {
  if (themes[topic] != null) return themes[topic] as List;
  List join(Iterable<String> keys) =>
      [for (final k in keys.toList()..sort()) ...themes[k] as List];
  final sub = themes.keys.where((k) => k.startsWith('$topic/'));
  if (sub.isNotEmpty) return join(sub);
  if (RegExp(r'^\d+\.\d+$').hasMatch(topic)) {
    final head = topic.split('.').first;
    if (themes[head] != null) return themes[head] as List;
    final same = themes.keys.where((k) => k.startsWith('$head.'));
    return same.isEmpty ? null : join(same);
  }
  final want = _range(topic.replaceAll(',', '-'));
  if (want == null) return null;
  for (final k in themes.keys) {
    final r = _range(k);
    if (r != null && r.$1 <= want.$1 && r.$2 >= want.$1) {
      return themes[k] as List;
    }
  }
  return null;
}

class MaterialBar extends StatelessWidget {
  const MaterialBar({
    super.key,
    required this.subject,
    required this.kind,
    required this.detail,
    required this.palette,
  });

  final String subject, kind, detail;
  final ThemePalette palette;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _load(),
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) return const SizedBox.shrink();
        final (name, topic) = _parse(subject, detail);
        List? list;
        var label = kind == 'Практика'
            ? 'Подготовка к практическому занятию'
            : 'Вопросы к семинару';
        if (kind == 'Лекция' && topic != null) {
          list = data['p'][name]?[topic.replaceAll(',', '-')] as List?;
          if (list != null) label = 'План лекции';
        }
        final themes = data['q'][name] as Map<String, dynamic>?;
        if (list == null && themes != null) {
          list = (topic == null ? null : _find(themes, topic)) ??
              themes['_default'] as List?;
        }
        if (list == null || list.isEmpty) return const SizedBox.shrink();
        final title = topic == null ? label : '$label (т. $topic)';
        final items = list;
        return GestureDetector(
          onTap: () => _open(context, name, title, items),
          child: Container(
            margin: const EdgeInsets.only(top: 5),
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: palette.soft.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${items.length} ›',
                  style: TextStyle(color: palette.mute, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _open(BuildContext context, String name, String title, List items) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: palette.page,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (_, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.all(18),
          children: [
            Text(name,
                style: TextStyle(
                    color: palette.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(color: palette.mute)),
            Align(
              alignment: Alignment.centerLeft,
              child: Builder(
                builder: (ctx) {
                  var copied = false;
                  return StatefulBuilder(
                    builder: (ctx, setSt) => TextButton.icon(
                      style: TextButton.styleFrom(
                          foregroundColor: palette.ink,
                          padding: EdgeInsets.zero),
                      icon: Icon(
                          copied ? Icons.check_rounded : Icons.copy_rounded,
                          size: 18),
                      label: Text(copied ? 'Скопировано' : 'Копировать всё'),
                      onPressed: () async {
                        final text = [
                          name,
                          title,
                          for (var i = 0; i < items.length; i++)
                            '${i + 1}. ${items[i]}',
                        ].join('\n');
                        await Clipboard.setData(ClipboardData(text: text));
                        if (ctx.mounted) setSt(() => copied = true);
                      },
                    ),
                  );
                },
              ),
            ),
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SelectableText(
                        '${i + 1}. ${items[i]}',
                        style: TextStyle(color: palette.ink, height: 1.35),
                      ),
                    ),
                    _CopyButton(text: '${items[i]}', color: palette.mute),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Копирует один вопрос; на пару секунд показывает галочку.
class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: 'Копировать вопрос',
        visualDensity: VisualDensity.compact,
        icon: Icon(
          _copied ? Icons.check_rounded : Icons.copy_rounded,
          size: 18,
          color: widget.color,
        ),
        onPressed: _copy,
      );
}
