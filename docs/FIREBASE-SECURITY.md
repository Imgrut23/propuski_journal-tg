# Закрытие Realtime Database (убрать предупреждение Firebase)

Правила базы теперь `auth != null`: читать и писать могут только клиенты с токеном Firebase.
Сайт, приложение и Worker получают анонимный токен сами. Cloud Function ходит через admin SDK и правилами не ограничена.

## 1. Web API Key (уже вписан в код; при смене ключа обновить) (Firebase Console → Настройки проекта → Общие → «Ключ API для веба»)
- `web/js/core/fb-auth.js`: переменная `API_KEY`
- `app/lib/core/fb_auth.dart`: `defaultValue` у `FIREBASE_API_KEY` (или сборка с `--dart-define=FIREBASE_API_KEY=...`)
- Cloudflare Worker: Settings → Variables → `FIREBASE_API_KEY`

## 2. Порядок включения
1. Authentication → Sign-in method → включить **Anonymous**.
2. Realtime Database → ⋮ → Экспорт JSON (резервная копия).
3. Выложить сайт и Worker с новыми файлами, открыть сайт и проверить вход и журнал.
4. Только после этого вставить содержимое `database.rules.json` в Realtime Database → Правила → Опубликовать
   (или `firebase deploy --only database`).

## Откат
Вернуть в правилах `{"rules": {".read": true, ".write": true}}`.

## Важно
- Уже установленные Android и Windows версии приложения перестанут работать, пока их не обновят.
- Защита ограничена: анонимный токен может получить любой, кто откроет сайт. Предупреждение пропадёт,
  а полная закрытость потребует переноса всех запросов к базе на сервер.
