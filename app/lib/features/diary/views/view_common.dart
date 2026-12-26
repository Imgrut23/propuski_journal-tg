import 'package:flutter/material.dart';

import '../../../core/theme/theme_registry.dart';

/// Общий каркас экранов дневника: фон темы и шапка.
class DiaryViewScaffold extends StatelessWidget {
  const DiaryViewScaffold({
    super.key,
    required this.palette,
    required this.title,
    required this.body,
    this.actions = const [],
  });

  final ThemePalette palette;
  final String title;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      backgroundColor: palette.card,
      foregroundColor: palette.ink,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
      ),
      actions: actions,
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: body,
        ),
      ),
    ),
  );
}

BoxDecoration viewCard(ThemePalette p, {bool highlighted = false}) =>
    BoxDecoration(
      color: Color.alphaBlend(p.card.withOpacity(0.92), p.page),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: highlighted ? p.acc : p.mute.withOpacity(0.22),
        width: highlighted ? 2 : 1,
      ),
    );

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));
