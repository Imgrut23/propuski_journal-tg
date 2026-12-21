# Журнал пропусков

Один репозиторий: сайт (PWA), нативное Android-приложение на Flutter, бэкенд входа через Telegram и вспомогательные скрипты.

## Структура

```
web/                   Сайт (PWA). Эту папку раздаёт хостинг (GitHub Pages через pages.yml / Firebase)
├── index.html, widget.html, sw.js, manifest.webmanifest
├── css/               Стили
├── js/                Код сайта: core, diary, features, settings, library, fx, dev
├── themes/            Темы оформления
├── data/              diary-data.js, sched-groups.js (сайт) и codes.bin, prac.bin (сайт и приложение)
├── icons/             Иконки сайта и приложения
├── vendor/pdfjs/      PDF.js (чтение лекций)
└── lectures/          Зашифрованные лекции

app/                   Нативное приложение Flutter (Android/Windows), см. app/README.md
backend/               functions (Firebase) и workers/telegram-login (Cloudflare)
tools/                 Скрипты: sync_sw.py, xls2sched.py, make_icons.py, lectures_encrypt.py,
                       build-www.mjs и android-setup.mjs (Capacitor), windows-installer.iss
docs/                  CHANGELOG.md
.github/workflows/     flutter.yml (нативный APK), windows.yml, android.yml (Capacitor), pages.yml (сайт)
package.json, capacitor.config.json, firebase.json   конфиги в корне (их ждут npm, Capacitor и Firebase CLI)
```

> **Один раз после переезда:** GitHub → Settings → Pages → Source → **GitHub Actions**. Иначе Pages продолжит искать сайт в корне ветки.

## Частые действия

- **Правка сайта:** поднять `?v=…` у изменённого файла в `web/index.html`, затем `python3 tools/sync_sw.py`.
- **Расписание из .xls:** `python3 tools/xls2sched.py` (результат нужен и сайту, и `app/assets/schedule.json`).
- **Нативный APK:** пуш в `main` запускает `flutter.yml`. Он копирует `web/data/codes.bin` и `web/data/prac.bin` в `app/assets/`; если файла нет, кладёт пустую заглушку.
- **Установщик для Windows:** GitHub → Actions → **Windows build** → Run workflow. В релизе `win-vN` будут `zhurnal-setup-27.4.N.exe` и портативный zip. Скрипт установщика: `tools/windows-installer.iss`.
- **APK-обёртка сайта (Capacitor):** тег `v*` или ручной запуск `android.yml`.
