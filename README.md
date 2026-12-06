# Журнал пропусков

PWA для группы 4501: журнал пропусков, дневник, расписание, материалы. Работает как сайт и как Telegram Mini App.

## Структура

```
├─ index.html            точка входа
├─ sw.js                 service worker (офлайн-кэш)
├─ manifest.webmanifest  манифест PWA
├─ widget.html           виджет расписания
├─ css/                  стили приложения
├─ js/                   скрипты приложения
├─ themes/               система тем (см. themes/README.md)
├─ data/                 данные: codes.bin, prac.bin, diary-data.js, sched-groups.js (расписание групп 4502, 4503)
├─ tools/                xls2sched.py — конвертер расписания из xls/xlsx
├─ icons/                иконки и favicon
├─ vendor/pdfjs/         pdf.js, wasm, шрифты и их лицензии
├─ functions/            Firebase Functions (вход через Telegram)
└─ workers/              Cloudflare Workers
   ├─ tg-login/          проверка входа через Telegram
   └─ oidc-login/        вход «Продолжить с Telegram» (OIDC)
```

## Отключение журнала

Сарычев Арсений: Группа → «Админ» → «Журнал отметок» → снять галочку «Показывать журнал всем». Флаг `cfg.journalOff` в базе: у всех пропадают вкладки отметок (Сегодня/Статистика/Моя/Отметка/Мои), кнопки в доке и быстрые кнопки отметок. Остаётся дневник. Данные не удаляются.

## Деплой

- **Сайт** — корень репозитория (GitHub Pages: ветка `main`, папка `/ (root)`), либо `firebase deploy --only hosting`.
- **Functions** — `cd functions && npm install`, затем `firebase deploy --only functions`.
- **Workers** — код из `workers/*/worker.js` вставляется в Cloudflare. Секреты (`BOT_TOKEN`, `CLIENT_ID`, `CLIENT_SECRET`) задаются только в настройках Worker, в репозиторий их не кладём.

## Важно при правках

- Новый файл сайта, который должен работать офлайн, нужно добавить в список `SHELL` в `sw.js`, а при изменениях поднять версию `CACHE`.
- Пути pdf.js задаются в `js/pdf-view.js` (`BASE`).

## Расписание других групп и курсов

Дневник берёт пары из массива записей `[группа, день, неделя, [пары]]`. Группа 4501 лежит в `js/diary.js`, остальные — в `data/sched-groups.js`.
Когда в «Сервисном меню» создаётся группа с тем же номером (например, `4502`), её расписание подхватывается автоматически.

Добавить новый курс или группы из файла расписания (формат «РАСПИСАНИЕ УЧЕБНЫХ ЗАНЯТИЙ»):

```
soffice --headless --convert-to xlsx 3_fp.xls        # если файл .xls
pip install openpyxl
python3 tools/xls2sched.py 3_fp.xlsx out.json         # все группы из файла
```

Записи из `out.json` (кроме групп, которые уже есть) дописываются в массив `window.SCHED_GROUPS` в `data/sched-groups.js`.
Затем поднимите версию `CACHE` в `sw.js`.
