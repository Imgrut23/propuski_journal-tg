import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../data/schedule.dart';
import '../services/journal_service.dart';
import 'admin_settings.dart';
import 'app_extras.dart';
import 'students_admin.dart';
import '../services/theme_registry.dart';
import '../services/update_service.dart';
import '../services/whats_new.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.schedule,
    required this.journal,
  });

  final Schedule schedule;
  final JournalController journal;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _versionLabel = '';
  bool _checking = false;
  int _randomCount = 1;
  bool _santaRevealed = false;
  String _selectedCat = 'all';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() {
          _versionLabel = 'v${info.version}+${info.buildNumber}';
        });
      }
    });
  }

  Future<void> _manualCheckUpdate() async {
    setState(() => _checking = true);
    final res = await UpdateService.checkDetailed();
    if (!mounted) return;
    setState(() => _checking = false);
    if (res.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.error!)),
      );
    } else if (res.update == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Установлена актуальная версия приложения')),
      );
    } else {
      UpdateService.showUpdateDialogIfAvailable(context);
    }
  }

  void _showLogsModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final logs = widget.journal.logs;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) => ListView.separated(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            itemCount: logs.isEmpty ? 1 : logs.length,
            separatorBuilder: (_, __) => const Divider(height: 12),
            itemBuilder: (_, i) {
              if (logs.isEmpty) {
                return const Center(child: Text('Лог действий пуст'));
              }
              final item = logs[i];
              final dt = DateTime.fromMillisecondsSinceEpoch(item.timestamp);
              final timeStr =
                  '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
              return ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${item.who} ${item.action}'),
                subtitle: Text(
                  item.target.isNotEmpty
                      ? '$timeStr · для ${item.target}'
                      : timeStr,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.journal,
      builder: (context, _) {
        final cs = Theme.of(context).colorScheme;
        final students = widget.journal.students;
        final santaTarget = widget.journal.mySantaTarget;
        final isDarkPref = widget.journal.themeBrightness != 'light';

        final visibleThemes = _selectedCat == 'all'
            ? appThemes
            : appThemes.where((t) => t.category == _selectedCat).toList();

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
                children: [
                  Text(
                    'Профиль и настройки',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),

                  // Выбор группы
                  Text('Группа',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    children: [
                      for (final g in widget.schedule.groups)
                        ChoiceChip(
                          label: Text(g),
                          selected: widget.journal.group == g,
                          onSelected: (_) => widget.journal.setGroup(g),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Текущий аккаунт (Telegram / QR / Гость) и кнопка выхода
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: cs.primaryContainer,
                          child: Icon(
                            widget.journal.isGuest
                                ? Icons.visibility_outlined
                                : Icons.verified_user_rounded,
                            color: cs.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.journal.isGuest
                                    ? 'Гость (только просмотр)'
                                    : widget.journal.currentUser!,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              Text(
                                widget.journal.isGuest
                                    ? 'Войдите через Telegram, чтобы ставить отметки'
                                    : '${widget.journal.isHead ? "Староста" : "Студент"} · вход: ${widget.journal.authMethod == "tg" ? "Telegram" : "QR-код"}',
                                style: TextStyle(
                                    color: cs.onSurfaceVariant, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: widget.journal.logout,
                          child: Text(
                              widget.journal.isGuest ? 'Войти' : 'Выйти'),
                        ),
                      ],
                    ),
                  ),

                  // Тайный Санта
                  if (santaTarget != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainer,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cs.primary),
                      ),
                      child: Row(
                        children: [
                          const Text('🎅 ', style: TextStyle(fontSize: 26)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Тайный Санта',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w800)),
                                Text(
                                  _santaRevealed
                                      ? 'Вы дарите подарок: $santaTarget'
                                      : 'Нажмите, чтобы узнать получателя',
                                  style: TextStyle(color: cs.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          FilledButton.tonal(
                            onPressed: () => setState(
                                () => _santaRevealed = !_santaRevealed),
                            child: Text(_santaRevealed ? 'Скрыть' : 'Открыть'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (widget.journal.isSuperAdmin)
                    SwitchListTile(
                      title: const Text('Журнал включён (для всех)'),
                      value: widget.journal.journalEnabled,
                      onChanged: widget.journal.setJournalEnabled,
                    ),
                  SwitchListTile(
                    title: const Text('Только дневник (скрыть журнал)'),
                    value: widget.journal.diaryOnly,
                    onChanged: widget.journal.setDiaryOnly,
                  ),

                  if (widget.journal.isSuperAdmin)
                    AdminSettings(journal: widget.journal),
                  if (widget.journal.isSuperAdmin)
                    StudentsAdmin(journal: widget.journal),

                  // Инструменты старосты
                  if (widget.journal.isHead && !widget.journal.journalOff) ...[
                    const SizedBox(height: 22),
                    Text('Инструменты старосты',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainer,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: cs.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text('Случайный выбор из группы',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w700)),
                              ),
                              DropdownButton<int>(
                                value: _randomCount,
                                items: [1, 2, 3, 4, 5]
                                    .map((n) => DropdownMenuItem(
                                        value: n, child: Text('$n чел.')))
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _randomCount = v);
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () =>
                                    widget.journal.runRandom(_randomCount),
                                child: const Text('Выбрать'),
                              ),
                            ],
                          ),
                          if (widget.journal.lastRandomNames.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              'Выпали: ${widget.journal.lastRandomNames.join(', ')}',
                              style: TextStyle(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w700),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(
                                  text:
                                      widget.journal.lastRandomNames.join(', '),
                                ));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Список скопирован')),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('Скопировать список'),
                            ),
                          ],
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: widget.journal.toggleSecretSanta,
                                  icon: const Icon(Icons.card_giftcard_rounded),
                                  label: Text(widget.journal.santaActive
                                      ? 'Отменить Санту'
                                      : 'Тайный Санта'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _showLogsModal,
                                  icon: const Icon(Icons.history_rounded),
                                  label: const Text('Лог действий'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) {
                                    String selected = students.isNotEmpty
                                        ? students.first
                                        : '';
                                    return StatefulBuilder(
                                      builder: (ctx, setSt) => AlertDialog(
                                        title: const Text('Доступ студента'),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            DropdownButtonFormField<String>(
                                              value: selected,
                                              isExpanded: true,
                                              items: students
                                                  .map((s) => DropdownMenuItem(
                                                      value: s, child: Text(s)))
                                                  .toList(),
                                              onChanged: (v) {
                                                if (v != null) {
                                                  setSt(() => selected = v);
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () async {
                                              final ok = await widget.journal
                                                  .unbindTelegramForStudent(
                                                      selected);
                                              if (ctx.mounted) {
                                                Navigator.pop(ctx);
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(SnackBar(
                                                  content: Text(ok
                                                      ? 'Telegram отвязан для $selected'
                                                      : 'Telegram не был привязан'),
                                                ));
                                              }
                                            },
                                            child: const Text('Отвязать TG'),
                                          ),
                                          FilledButton(
                                            onPressed: () async {
                                              final link = await widget.journal
                                                  .createQrLoginForStudent(
                                                      selected);
                                              if (ctx.mounted) {
                                                Navigator.pop(ctx);
                                                if (link != null) {
                                                  Clipboard.setData(
                                                      ClipboardData(
                                                          text: link));
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(SnackBar(
                                                    content: Text(
                                                        'Ссылка QR-входа для $selected скопирована'),
                                                  ));
                                                }
                                              }
                                            },
                                            child: const Text('Создать QR-ссылку'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                              icon: const Icon(Icons.qr_code_2_rounded),
                              label: const Text(
                                  'Создать QR-вход / Отвязать Telegram'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 22),

                  AppExtras(group: widget.journal.group),
                  const SizedBox(height: 22),

                  // Вид карточек (все 11 стилей из stylepack.js)
                  Text('Вид карточек (стиль)',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: cs.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final sp in stylePackOptions)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('${sp.icon} ${sp.name}'),
                              selected: widget.journal.stylePack == sp.id,
                              onSelected: (_) =>
                                  widget.journal.setStylePack(sp.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Темы оформления (все 47 тем + «Небо» + «Сезон» + режим День/Ночь)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Тема оформления (${appThemes.length + 1})',
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurfaceVariant),
                        ),
                      ),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'light',
                            icon: Icon(Icons.light_mode_rounded, size: 16),
                            label: Text('День'),
                          ),
                          ButtonSegment(
                            value: 'dark',
                            icon: Icon(Icons.dark_mode_rounded, size: 16),
                            label: Text('Ночь'),
                          ),
                        ],
                        selected: {widget.journal.themeBrightness},
                        onSelectionChanged: (sel) =>
                            widget.journal.setThemeBrightness(sel.first),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Категории тем
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('Все'),
                            selected: _selectedCat == 'all',
                            onSelected: (_) =>
                                setState(() => _selectedCat = 'all'),
                          ),
                        ),
                        for (final cat in themeCategories)
                          if (cat.id != 'auto')
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(cat.name),
                                selected: _selectedCat == cat.id,
                                onSelected: (_) =>
                                    setState(() => _selectedCat = cat.id),
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Авто-тема «Сезон» (меняется по датам)
                  if (_selectedCat == 'all')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => widget.journal.setTheme('season'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: widget.journal.themeId == 'season'
                                  ? cs.primary
                                  : cs.outlineVariant,
                              width:
                                  widget.journal.themeId == 'season' ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text('🗓', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Сезон (Авто)',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                      'Меняется сама по датам: Зима, Весна, Лето, Осень, Новый год, Хэллоуин',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.journal.themeId == 'season')
                                Icon(Icons.check_circle_rounded,
                                    color: cs.primary),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Авто-тема «Небо» (7 фаз суток)
                  if (_selectedCat == 'all')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => widget.journal.setTheme('sky'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: widget.journal.themeId == 'sky'
                                  ? cs.primary
                                  : cs.outlineVariant,
                              width:
                                  widget.journal.themeId == 'sky' ? 1.6 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Text('🌤', style: TextStyle(fontSize: 24)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Небо (Авто)',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                      '7 фаз за сутки: рассвет, утро, день, закат, ночь',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: cs.onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.journal.themeId == 'sky')
                                Icon(Icons.check_circle_rounded,
                                    color: cs.primary),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Сетка всех 40 тем в 2 колонки (как в веб-версии)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisExtent: 82,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: visibleThemes.length,
                    itemBuilder: (_, i) {
                      final t = visibleThemes[i];
                      final pal = isDarkPref ? t.dark : t.light;
                      final selected = widget.journal.themeId == t.id;

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => widget.journal.setTheme(t.id),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: pal.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? pal.acc
                                  : pal.mute.withOpacity(0.28),
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: pal.page,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: pal.acc, width: 2),
                                ),
                                child: Text(t.icon,
                                    style: const TextStyle(fontSize: 15)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: pal.ink,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      t.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: pal.mute,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (selected)
                                Icon(Icons.check_circle_rounded,
                                    color: pal.acc, size: 18),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // Автообновление приложения
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainer,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Автообновление приложения',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Текущая версия: $_versionLabel',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: _checking ? null : _manualCheckUpdate,
                          child: Text(_checking ? 'Проверка...' : 'Проверить'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => WhatsNew.show(context),
                      icon: const Icon(Icons.new_releases_outlined),
                      label: const Text('Что нового'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
