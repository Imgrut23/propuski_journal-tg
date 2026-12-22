import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Мерцающие серые карточки вместо крутящегося кружка.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, required this.base, this.count = 5});

  /// Цвет карточек (например, цвет карточки темы).
  final Color base;
  final int count;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final hi = dark ? Colors.white : Colors.black;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(
            (_c.value < 0.5 ? _c.value * 2 : (1 - _c.value) * 2));
        final color =
            Color.lerp(widget.base, hi, dark ? 0.04 + 0.06 * t : 0.03 + 0.04 * t)!;
        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          itemCount: widget.count,
          itemBuilder: (_, i) => Container(
            height: i == 0 ? 120 : 72,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        );
      },
    );
  }
}

/// Пустой экран с иконкой и подсказкой.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.color,
    this.mute,
  });

  final String emoji;
  final String title;
  final String? subtitle;
  final Color? color;
  final Color? mute;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final muted = mute ?? cs.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color ?? cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withOpacity(0.18),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 44)),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: muted, height: 1.35),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Приветствие при первом запуске: три слайда.
class Onboarding {
  static const String _key = 'onboarding:seen';

  /// Показывает приветствие один раз. Тем, кто уже пользовался приложением
  /// (есть запись «Что нового»), оно не показывается.
  static Future<void> showIfNeeded(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_key) == true) return;
      await prefs.setBool(_key, true);
      if (prefs.getString('whatsnew:seen') != null) return;
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const _OnboardingDialog(),
      );
    } catch (_) {}
  }
}

class _Slide {
  const _Slide(this.emoji, this.title, this.text);
  final String emoji;
  final String title;
  final String text;
}

const List<_Slide> _slides = [
  _Slide('🗓', 'Расписание всегда с вами',
      'Дневник показывает пары на любой день: что идёт сейчас и что дальше.'),
  _Slide('✅', 'Отметки и пропуски',
      'Журнал, часы и статистика собраны в одном месте и совпадают с сайтом.'),
  _Slide('📆', 'Календарь и отчёты',
      'Выгружайте расписание в календарь телефона и собирайте отчёт в PDF.'),
];

class _OnboardingDialog extends StatefulWidget {
  const _OnboardingDialog();

  @override
  State<_OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<_OnboardingDialog> {
  final PageController _pc = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _next() {
    if (_page >= _slides.length - 1) {
      Navigator.of(context).pop();
    } else {
      _pc.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final last = _page == _slides.length - 1;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 230,
                child: PageView(
                  controller: _pc,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (final s in _slides)
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [cs.primary, cs.tertiary],
                              ),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child:
                                Text(s.emoji, style: const TextStyle(fontSize: 46)),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: text.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            s.text,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant, height: 1.4),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? cs.primary
                            : cs.onSurfaceVariant.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _next,
                child: Text(last ? 'Начать' : 'Далее'),
              ),
              if (!last)
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Пропустить'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
