# Журнал пропусков — нативное приложение (Flutter)

Этап 1–2: дневник и расписание групп 4501–4503 (данные из `assets/schedule.json`, сделаны из веб-версии).
Интерфейс рисуется движком Flutter (Impeller/Skia) на GPU, код компилируется в машинный (AOT).

Сборка у себя: `flutter create --platforms=android --org by.propuski .` (один раз, создаст папку android/), затем `flutter run` или `flutter build apk --release`.
Сборка на GitHub без установки чего-либо: Actions → «Flutter APK».

Дальше: журнал отметок и вход (Firebase), лекции (расшифровка AES-GCM как в `js/lib.js`), админка.
