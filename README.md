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
                       windows-installer.iss
docs/                  CHANGELOG.md
.github/workflows/     pages.yml (сайт), check.yml (проверка), flutter.yml (APK), windows.yml, schedule.yml, unzip.yml
firebase.json          конфиг Firebase CLI
```

> **Один раз после переезда:** GitHub → Settings → Pages → Source → **GitHub Actions**. Иначе Pages продолжит искать сайт в корне ветки.

## Частые действия

- **Расписание, экзамены и сессии в приложении:** правьте `app/assets/schedule.json` и `app/assets/calendar.json` (начало семестра, число недель, сессии, экзамены) и пушьте в `main`. `pages.yml` выложит их на сайт, приложение подхватит без нового APK. У сайта свои данные об экзаменах.
- **Правка сайта:** поднять `?v=…` у изменённого файла в `web/index.html`, затем `python3 tools/sync_sw.py`.
- **Расписание из .xls:** `python3 tools/xls2sched.py` (результат нужен и сайту, и `app/assets/schedule.json`).
- **Нативный APK:** пуш в `main` запускает `flutter.yml`. Он копирует `web/data/codes.bin` и `web/data/prac.bin` в `app/assets/`.
- **Установщик для Windows:** GitHub → Actions → **Windows build** → Run workflow. В релизе `win-vN` будут `zhurnal-setup-27.4.N.exe` и портативный zip. Скрипт установщика: `tools/windows-installer.iss`.
