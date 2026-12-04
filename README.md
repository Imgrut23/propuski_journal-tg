# Журнал пропусков

После любой правки файлов запускай: `python3 tools/stamp.py` — он сам обновит `?v=` в index.html и кэш в sw.js.

- `js/` — скрипты, вынесенные из index.html (кэшируются отдельно)
- `themes/` — темы (registry.js — реестр, engine.js, live.js, CSS)
- `workers/` — Cloudflare Worker (на хостинг не попадает); `functions/` — Firebase-функция tgLogin
- `_archive/` — старые и дублирующие файлы, не подключены; можно удалить
- `exam-ans-data.js`, `pdf.min.js` грузятся только при открытии «Ответов на зачёт» / PDF
