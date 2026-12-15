import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/codes_service.dart';

class CodesScreen extends StatefulWidget {
  const CodesScreen({super.key});

  @override
  State<CodesScreen> createState() => _CodesScreenState();
}

class _CodesScreenState extends State<CodesScreen> {
  List<LawCode> _codes = [];
  bool _loading = true;
  int _selectedCodeIdx = 0;
  String _query = '';
  final TextEditingController _searchCtrl = TextEditingController();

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
    super.dispose();
  }

  List<CodeArticle> _filterArticles(LawCode code) {
    final q = _query.trim().toLowerCase().replaceAll('ё', 'е');
    if (q.isEmpty) return code.articles;

    final numMatch = RegExp(r'^(?:ст(?:атья|\.)?\s*)?(\d+(?:-\d+)?)\.?\$')
        .firstMatch(q);
    if (numMatch != null) {
      final numStr = numMatch.group(1)!;
      final exact = code.articles.where((a) => a.number == numStr).toList();
      final prefix = code.articles
          .where((a) => a.number != numStr && a.number.startsWith(numStr))
          .toList();
      if (exact.isNotEmpty || prefix.isNotEmpty) {
        return [...exact, ...prefix];
      }
    }

    final words = q.split(RegExp(r'[^a-zа-я0-9\-]+')).where((w) => w.isNotEmpty).toList();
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

  void _openArticle(LawCode code, CodeArticle article) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.78,
          maxChildSize: 0.95,
          builder: (_, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${code.shortName} · Статья ${article.number}',
                      style: TextStyle(
                        color: cs.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    tooltip: 'Скопировать статью',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(
                        text:
                            'Статья ${article.number}. ${article.title}\n\n${article.text}',
                      ));
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(content: Text('Статья скопирована')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                article.title,
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              SelectableText(
                article.text,
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                      height: 1.5,
                      fontSize: 15,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_loading) {
      return const SafeArea(child: Center(child: CircularProgressIndicator()));
    }

    if (_codes.isEmpty) {
      return const SafeArea(child: Center(child: Text('Кодексы не найдены')));
    }

    final currentCode = _codes[_selectedCodeIdx.clamp(0, _codes.length - 1)];
    final filtered = _filterArticles(currentCode);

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
                      'Кодексы РБ',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${currentCode.name} (${currentCode.articles.length} ст.)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),

              // Выбор кодекса
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (int i = 0; i < _codes.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_codes[i].shortName.isNotEmpty
                                ? _codes[i].shortName
                                : _codes[i].topic),
                            selected: i == _selectedCodeIdx,
                            onSelected: (_) =>
                                setState(() => _selectedCodeIdx = i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Поиск по номеру статьи или словам
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Номер статьи (напр. 105) или текст...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: cs.surfaceContainer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'Ничего не найдено',
                          style: TextStyle(color: cs.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final art = filtered[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () => _openArticle(currentCode, art),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainer,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Статья ${art.number}',
                                    style: TextStyle(
                                      color: cs.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    art.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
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
  }
}
