# Журнал пропусков

Один репозиторий: сайт (PWA), нативное Android-приложение на Flutter, бэкенд входа через Telegram и вспомогательные скрипты.

## Структура

```
.                      Сайт. Лежит в корне, потому что отсюда его раздаёт хостинг (GitHub Pages / Firebase)
├── index.html, widget.html, sw.js, manifest.webmanifest
├── css/               Стили
├── js/                Код сайта: core, diary, features, library, fx, dev, _unused
├── themes/            Темы оформления (см. themes/README.md)
├── data/              Данные: diary-data.js, sched-groups.js (сайт) и codes.bin, prac.bin (сайт и приложение)
├── icons/             Иконки сайта и приложения
├── vendor/pdfjs/      PDF.js (чтение лекций)
├── lectures/          Зашифрованные лекции
│
├── app/               Нативное приложение Flutter (Android), см. app/README.md
├── backend/           functions (Firebase) и workers/telegram-login (Cloudflare)
├── tools/             Скрипты: sync_sw.py, xls2sched.py, make_icons.py, lectures_encrypt.py,
│                      build-www.mjs и android-setup.mjs (для Capacitor)
├── docs/              CHANGELOG.md
└── .github/workflows/ flutter.yml (нативный APK), android.yml (Capacitor-обёртка сайта)
```

## Частые действия

- **Правка сайта:** поднять `?v=…` у изменённого файла в `index.html`, затем `python3 tools/sync_sw.py`.
- **Расписание из .xls:** `python3 tools/xls2sched.py` (результат нужен и сайту, и `app/assets/schedule.json`).
- **Нативный APK:** пуш в `main` запускает `flutter.yml`. Он копирует `data/codes.bin` и `data/prac.bin` в `app/assets/`; если файла нет, кладёт пустую заглушку.
- **Установщик для Windows:** GitHub → Actions → **Windows build** → Run workflow. В релизе `win-vN` будут `zhurnal-setup-27.3.N.exe` и портативный zip. Скрипт установщика: `tools/windows-installer.iss`.
- **APK-обёртка сайта (Capacitor):** тег `v*` или ручной запуск `android.yml`.
