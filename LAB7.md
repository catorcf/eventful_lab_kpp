# Eventful · Flutter Web

Flutter 3.47.5, Dart 3.13.4. Обидва середовища працюють із реальними даними Firebase `eventful-app-labkpp`. Для локальної ізоляції використовуйте емулятори з ЛР №6.

Створіть локальний файл `.secrets/eventful-web.json` (ігнорується Git) із публічними параметрами проєкту Supabase lab6kpp.

```json
{
  "EVENTFUL_STORAGE": "supabase",
  "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
}
```

У PowerShell виконайте першу команду, далі оберіть один із запусків.

```powershell
flutter pub get --enforce-lockfile
flutter run -d chrome --no-pub --dart-define=APP_ENV=dev "--dart-define=APP_NAME=Eventful DEV" --dart-define-from-file=.secrets/eventful-web.json
flutter run -d chrome --no-pub --release --dart-define=APP_ENV=prod --dart-define=APP_NAME=Eventful --dart-define-from-file=.secrets/eventful-web.json
```

Усі dart-define доступні клієнту. Для роботи з приватним бакетом eventful-media Firebase ID token повинен містити роль authenticated, як у ЛР №6. Для тестового користувача без ролі вхід та події без файлів працюють окремо.

## GitHub Actions

У Settings → Secrets and variables → Actions додайте repository variables `SUPABASE_URL` і `SUPABASE_PUBLISHABLE_KEY`. Секрет `FIREBASE_SERVICE_ACCOUNT_EVENTFUL_APP_LABKPP` створює Firebase CLI через `firebase init hosting:github` з каталогу проєкту. Не додавайте приватний JSON до Git.

Push у lab-7 запускає Eventful Web. Для кнопки Run workflow файл має також існувати в гілці за замовчуванням. Виберіть lab-7. Завдання перевіряє залежності, аналіз, тести й параметри, збирає prod, зберігає eventful-web-prod та публікує build/web у live. Перевірте https://eventful-app-labkpp.web.app/ після успішного завершення. Правила Firestore і Storage не публікуються цим процесом.
