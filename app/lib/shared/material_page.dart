import 'package:flutter/material.dart';

import '../core/theme/claude_snow.dart';
import '../core/theme/theme_registry.dart';

/// Общая оболочка «Кодексов» и «Практикумов»: как оверлей на сайте —
/// заголовок с эмодзи, справа «Закрыть», слева «назад» на вложенных уровнях.
class MatPage extends StatelessWidget {
  const MatPage({
    super.key,
    required this.pal,
    required this.title,
    required this.atRoot,
    required this.onUp,
    required this.body,
    this.top,
  });

  final ThemePalette pal;
  final String title;
  final bool atRoot;
  final VoidCallback onUp;
  final Widget body;

  /// Закреплённый блок над содержимым (поиск и т.п.).
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: atRoot,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onUp();
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: pal.card,
          foregroundColor: pal.ink,
          elevation: 0,
          automaticallyImplyLeading: false,
          leading: atRoot
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: onUp,
                ),
          titleSpacing: atRoot ? 16 : 0,
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Material(
                  color: pal.soft,
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 9,
                      ),
                      child: Text(
                        'Закрыть',
                        style: TextStyle(
                          color: pal.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              children: [
                if (top != null) top!,
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Карточка раздела (кодекс / предмет практикума): эмодзи, название
/// акцентом, подпись, счётчик.
class MatCard extends StatelessWidget {
  const MatCard({
    super.key,
    required this.pal,
    required this.emoji,
    required this.title,
    required this.sub,
    required this.count,
    required this.onTap,
  });

  final ThemePalette pal;
  final String emoji;
  final String title;
  final String sub;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SnowCap(
      seed: title.hashCode % 97,
      child: Material(
        color: pal.soft,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 30)),
                const SizedBox(height: 6),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: pal.acc,
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                  ),
                ),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: pal.ink,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(count, style: TextStyle(color: pal.mute, fontSize: 11.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Строка списка (статья / тема): мелкая акцентная метка, заголовок, пояснение.
class MatTile extends StatelessWidget {
  const MatTile({
    super.key,
    required this.pal,
    required this.label,
    required this.title,
    this.note,
    required this.onTap,
  });

  final ThemePalette pal;
  final String label;
  final String title;
  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: pal.soft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: pal.acc,
                  fontWeight: FontWeight.w800,
                  fontSize: 11.5,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  color: pal.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              if (note != null && note!.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  note!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: pal.mute, fontSize: 12.5),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Поле поиска в стиле сайта.
class MatSearch extends StatelessWidget {
  const MatSearch({
    super.key,
    required this.pal,
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  final ThemePalette pal;
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(color: pal.ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: pal.mute),
          prefixIcon: Icon(Icons.search_rounded, color: pal.mute),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.clear_rounded, color: pal.mute),
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
          filled: true,
          fillColor: pal.soft,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

/// Сетка карточек верхнего уровня.
/// Высота карточки растёт вместе с системным размером шрифта,
/// иначе подписи вылезают за её края.
Widget matGrid(List<Widget> children) => Builder(
  builder: (context) {
    final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    return GridView(
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 170,
        mainAxisExtent: 44 + 144 * scale,
        mainAxisSpacing: 14,
        crossAxisSpacing: 10,
      ),
      padding: const EdgeInsets.all(14),
      children: children,
    );
  },
);
