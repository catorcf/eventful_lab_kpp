# Eventful

Органайзер невеликих подій, варіант 14, Flutter Web. Гілка `lab-6` продовжує ЛР №5 від коміту `7e5bffd`.

## Локальна перевірка у Chrome

Потрібні Flutter із Dart 3.13.4 або новішим сумісним SDK, Chrome, Node.js і JDK 21 для емулятора Firestore. Запустіть емулятори й застосунок у різних терміналах.

```powershell
npx --yes firebase-tools emulators:start --project demo-eventful --only auth,firestore,storage
```

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run -d chrome --no-pub --dart-define=EVENTFUL_EMULATORS=true
```

Панель емуляторів відкривається на `http://127.0.0.1:4000`. Створіть два різні тестові облікові записи у вкладці Authentication або через форму реєстрації. Дані ізольовано від робочого проєкту Firebase.

Для наскрізної перевірки використовують відлагоджувальний режим `flutter run`. Firebase Auth Web у цьому режимі відновлює адресу емулятора після перезавантаження вкладки. Якщо на Windows `flutter pub get` завантажив пакети, але наприкінці повідомив про відсутність підтримки symlink для плагінів, команди Web з `--no-pub` можуть використовувати вже підготовлені залежності.

## Firestore у робочому проєкті

1. У [Firebase Console](https://console.firebase.google.com/project/eventful-app-labkpp/overview) відкрийте проєкт `eventful-app-labkpp`.
2. У **Authentication → Sign-in method** перевірте, що ввімкнено **Email/Password**. Створіть два тестові облікові записи або зареєструйте їх у застосунку.
3. У **Firestore Database** відкрийте базу `(default)`. Якщо бази ще немає, натисніть **Create database**, виберіть **Standard** і режим **Production**. У **Rules** вставте [firestore.rules](firestore.rules) і натисніть **Publish**. Для цього застосунку достатньо стандартних індексів.
4. Події та профіль створюються під час першого запису застосунком. Для перевірки вкладок **Guests** і **Tasks** створіть у **Data** документи `users/{UID_A}/guests/{id}` та `users/{UID_A}/tasks/{id}`. Додайте по три рядкові поля: `eventId` з ID події користувача A, `title` з іменем гостя або назвою завдання, `status` зі статусом. Після видалення події пов’язані рядки приховуються. Керування цими записами виконується в консолі.

На рівні `users/{uid}` Firestore зберігає контактний email і шлях до аватара. Firebase Auth зберігає адресу входу, ім’я, пароль та старе посилання на фото, якщо воно було задане раніше. Контактний email не змінює адресу входу. До того, як його збережено, форма показує адресу входу як початкове значення.

## Файлове сховище

Якщо в наявному Firebase-проєкті вже доступна вкладка **Storage → Files** і відкривається бакет `eventful-app-labkpp.firebasestorage.app`, опублікуйте [storage.rules](storage.rules) через **Storage → Rules → Publish**. Запуск для цього варіанта:

```powershell
flutter run -d chrome --no-pub
```

Для проєкту зі Spark або недоступним бакетом використайте **Supabase Storage Free**. Налаштуйте:

1. Створіть проєкт Free у Supabase. У **Authentication → Third-Party Auth → Add integration** виберіть **Firebase Auth** і вкажіть Firebase Project ID `eventful-app-labkpp`.
2. У **SQL Editor → New query** виконайте [supabase/storage.sql](supabase/storage.sql). У **Storage → Buckets** перевірте приватний bucket `eventful-media`, ліміт **5 МіБ** і MIME-типи `image/jpeg` та `image/png`. У **Storage → Policies** перевірте чотири політики Eventful.
3. Власник проєкту додає claim `role: authenticated` для кожного тестового Firebase UID через Firebase Admin SDK. UID береться з **Firebase Console → Authentication → Users**. Скрипт зберігає інші наявні custom claims. Для безключового запуску використовуйте Google Cloud CLI з ADC від імені service account з правом **Firebase Authentication Admin** (`roles/firebaseauth.admin`). Ваш Google-акаунт має мати **Service Account Token Creator** для цього service account, а у проєкті має бути ввімкнений **IAM Service Account Credentials API**.

   ```powershell
   gcloud auth application-default login --impersonate-service-account="SERVICE_ACCOUNT_EMAIL"
   $eventfulAdmin = Join-Path ([IO.Path]::GetTempPath()) 'eventful-admin'
   npm install --prefix $eventfulAdmin firebase-admin
   Copy-Item scripts/grant-storage-role.cjs $eventfulAdmin
   node (Join-Path $eventfulAdmin 'grant-storage-role.cjs') UID_A UID_B
   ```

4. У **Supabase → Connect** або **Project Settings → API Keys** скопіюйте **Project URL** і **Publishable key** (`sb_publishable_...`). Заповніть значення в команді. Після призначення claim повторно увійдіть в Eventful, щоб отримати новий Firebase ID token.

   ```powershell
   flutter run -d chrome --no-pub --dart-define=EVENTFUL_STORAGE=supabase --dart-define=SUPABASE_URL=https://PROJECT_REF.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_REPLACE
   ```

Supabase SDK надсилає Firebase ID token через callback `accessToken`. Інтеграція перевіряє підпис JWT, а політики Storage обмежують доступ за роллю, Firebase-проєктом і UID у шляху. Для нових Firebase-акаунтів у цьому варіанті потрібно так само призначити claim. У Firestore міститься шлях до файлу. Посилання для показу створюється під час відкриття екрана. Підписане посилання Supabase чинне 300 секунд, посилання Firebase із download token залишається чинним до видалення об’єкта або відкликання токена.

Документація: [вимоги Firebase Storage](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024), [Firebase Auth у Supabase](https://supabase.com/docs/guides/auth/third-party/firebase-auth), [доступ до об’єктів Supabase](https://supabase.com/docs/guides/storage/security/access-control), [ADC з impersonation](https://cloud.google.com/docs/authentication/set-up-adc-local-dev-environment#service-account-impersonation).

## Сценарій хмарної перевірки

1. У Chrome увійдіть як A. Перевірте порожній дашборд, створіть подію з JPG або PNG, відкрийте картку. Після перезавантаження повторно відкрийте подію та перевірте зображення.
2. Відредагуйте поля й обкладинку, збережіть. У **Settings** змініть контактний email і виберіть аватар, оновіть сторінку. Спробуйте завантажити файл іншого формату та файл понад 5 МіБ.
3. У другому профілі Chrome увійдіть як B. Переконайтеся, що список A відсутній. У **Firebase Console → Firestore Database → Rules → Rules Playground** перевірте `get`, `update` і `delete` для `/users/UID_A/events/EVENT_ID` з Auth UID B. Очікується **denied**. Повторіть `get` з UID A, очікується **allowed**. Для Firebase Storage аналогічно перевірте **Storage → Rules** з фактичним шляхом. Для Supabase перевірте запит на підписане посилання як B для об’єкта A, очікується відмова RLS.
4. Під A видаліть подію та переконайтеся, що її немає після повторного входу. Зафіксуйте вкладки **Firestore Rules**, **Firestore Data**, **Storage Files / Buckets** та **Storage Rules / Policies** для звіту.
