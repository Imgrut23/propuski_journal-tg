# Журнал пропусков

PWA для группы 4501: журнал пропусков, дневник, расписание, материалы. Работает как сайт и как Telegram Mini App.

## Структура

```
├─ index.html, sw.js, manifest.webmanifest, widget.html   сайт (PWA): точка входа, офлайн-кэш, манифест
├─ css/                  base.css → main.css → late.css (порядок каскада важен)
├─ js/
│  ├─ core/              lib.js, app.js, settings-merge.js, modes.js, smooth.js, scroll-guard.js, stylepack.js
│  ├─ diary/             diary.js, diary-fit.js, diary-sheet.js, sched.js, exams.js, pairs-left.js, exam-inline.js
│  ├─ features/          вкладки и окна: login, settings, news, codes, practice, hours, island, extra, feat, report-pdf
│  ├─ library/           лекции: lib-upload.js, pdf-view.js, pptx-view.js
│  ├─ fx/                оформление: neo.js, neo2.js, anim.js, mini.js, splash-fx.js (экран загрузки)
│  ├─ dev/               stress.js — тест плавности (FPS)
│  └─ _unused/           mat-link.js — нигде не подключён, лежит на случай, если понадобится
├─ themes/               registry.js (список тем), engine.js, live.js
├─ data/                 codes.bin, prac.bin, diary-data.js, sched-groups.js (расписание 4502, 4503)
├─ icons/  vendor/pdfjs/ иконки и pdf.js
├─ lectures/             зашифрованные лекции (создаётся tools/lectures_encrypt.py или загрузкой с телефона)
├─ app/                  нативное приложение на Flutter (этап 1–2: дневник), см. app/README.md
├─ backend/
│  ├─ functions/         Firebase Functions (старый вход через Telegram, только группа 4501)
│  └─ workers/telegram-login/   Cloudflare Worker: вход через Telegram (Login Widget и OIDC — один код)
├─ tools/                sync_sw.py (пересборка sw.js), lectures_encrypt.py, make_icons.py, xls2sched.py
├─ scripts/, package.json, capacitor.config.json            сборка APK-обёртки (Capacitor)
└─ .github/workflows/    android.yml (APK-обёртка), flutter.yml (нативный APK)
```

## Сжатый код

CSS и JS в репозитории сжаты (без комментариев и отступов), поэтому править их удобнее через git-историю или исходный архив.
- Стили собраны в три файла в порядке каскада: `css/base.css`, `css/main.css`, `css/late.css`. Между ними в `index.html` остаются встроенные `<style>`, поэтому объединять все три нельзя.
- Крупные встроенные скрипты вынесены в `js/core/app.js` и `js/inl-*.js`. Скрипты с `APP_VER` (`selfUpdate`, `svcHealthJs`) остаются в `index.html`: проверка обновления ищет `APP_VER` в тексте самой страницы.
- Файлы с `?v=…` (а также всё из `js/ css/ themes/ data/ icons/ vendor/`) берутся из кэша без сети. После правки такого файла увеличьте `?v=` в `index.html` и запустите `python3 tools/sync_sw.py` — он сам перепишет `sw.js` (список предзагрузки с нужными `?v=` и новый номер кэша). Руками `sw.js` не правьте: источник — `tools/sw.template.js`.

Иконки перерисовываются командой `python3 tools/make_icons.py` (нужен Pillow).

## Отключение журнала

Сарычев Арсений: Группа → «Админ» → «Журнал отметок» → снять галочку «Показывать журнал всем». Флаг `cfg.journalOff` в базе: у всех пропадают вкладки отметок (Сегодня/Статистика/Моя/Отметка/Мои), кнопки в доке и быстрые кнопки отметок. Остаётся дневник. Данные не удаляются.

## Лекции (зашифрованы в репозитории)

Файлы лежат в `lectures/` только в зашифрованном виде (AES-256-GCM): на GitHub их не открыть без ключа. Сайт расшифровывает их у себя ключом из базы (`cfg/libKey`), который доступен только вошедшим в журнал.

```
pip install cryptography
python3 tools/lectures_encrypt.py ПАПКА_С_ЛЕКЦИЯМИ     # создаст lectures/ и ключ tools/.lectures.key (в .gitignore)
git add lectures && git commit && git push
```

Ключ вставляется один раз: «Админ» → «Ключ лекций». Лекции — PDF/PPTX/DOCX (Google-документы нужно сначала скачать как PDF/PPTX). Подпапки работают как папки. Ключ не терять: без него файлы не восстановить.

## APK для Android (Capacitor)

APK собирает GitHub Actions, ничего ставить на компьютер не нужно.

1. Создайте ключ подписи (один раз, храните файл и пароль — по ним потом обновляется приложение):
   `keytool -genkeypair -keystore zhurnal.jks -alias zhurnal -keyalg RSA -keysize 2048 -validity 10000`
   затем `base64 -w0 zhurnal.jks` (на Mac: `base64 -i zhurnal.jks`).
2. GitHub → Settings → Secrets and variables → Actions:
   Secrets: `KEYSTORE_BASE64` (вывод base64), `KEYSTORE_PASSWORD`, `KEY_ALIAS` (zhurnal).
   Variables: `SITE_URL` — адрес опубликованного сайта, например `https://имя.github.io/репозиторий/` (оттуда приложение берёт лекции).
3. Actions → «Android APK» → Run workflow. Через несколько минут внизу страницы запуска появится `zhurnal-apk` — внутри `zhurnal.apk`.
4. На телефоне: скачать APK, разрешить «Установку из неизвестных источников», установить.

Локально: `npm install && SITE_URL=... npm run sync`, затем открыть `android/` в Android Studio. После правок сайта новую версию собирают тем же запуском.
Вход через Telegram-редирект в APK может не работать (адрес `https://localhost`); вход по коду группы работает.

### Как APK получает обновления дневника

Если задана переменная `SITE_URL`, APK не хранит «замороженную» копию, а открывает живой сайт (`scripts/android-setup.mjs` прописывает `server.url`). Новая версия сайта приходит сама: при возврате в приложение нативная часть просит сервис-воркер проверить обновление, а `selfUpdate` в `index.html` перезагружает страницу при смене `APP_VER`. Офлайн работает из кэша сервис-воркера (после первого запуска с сетью). Пересобирать APK нужно только при изменении самой оболочки.
GPU: аппаратный слой WebView, растрирование за экраном и запрос максимальной частоты экрана (120 Гц) заданы в `MainActivity.java`, который тот же скрипт создаёт при сборке.

## Деплой

- **Сайт** — корень репозитория (GitHub Pages: ветка `main`, папка `/ (root)`), либо `firebase deploy --only hosting`.
- **Functions** — `cd backend/functions && npm install`, затем `firebase deploy --only functions`.
- **Workers** — код из `backend/workers/*/worker.js` вставляется в Cloudflare. Секреты (`BOT_TOKEN`, `CLIENT_ID`, `CLIENT_SECRET`) задаются только в настройках Worker, в репозиторий их не кладём.

## Важно при правках

- Новый файл сайта, который должен работать офлайн, нужно добавить в список `SHELL` в `sw.js`, а при изменениях поднять версию `CACHE`.
- Пути pdf.js задаются в `js/library/pdf-view.js` (`BASE`).

## Расписание других групп и курсов

Дневник берёт пары из массива записей `[группа, день, неделя, [пары]]`. Группа 4501 лежит в `js/diary/diary.js`, остальные — в `data/sched-groups.js`.
Когда в «Сервисном меню» создаётся группа с тем же номером (например, `4502`), её расписание подхватывается автоматически.

Добавить новый курс или группы из файла расписания (формат «РАСПИСАНИЕ УЧЕБНЫХ ЗАНЯТИЙ»):

```
soffice --headless --convert-to xlsx 3_fp.xls        # если файл .xls
pip install openpyxl
python3 tools/xls2sched.py 3_fp.xlsx out.json         # все группы из файла
```

Записи из `out.json` (кроме групп, которые уже есть) дописываются в массив `window.SCHED_GROUPS` в `data/sched-groups.js`.
Затем поднимите версию `CACHE` в `sw.js`.
