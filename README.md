# Eventful

Органайзер подій на Flutter Web, підготовлений для лабораторної роботи №5. У дашборді можна переглядати, створювати, редагувати й видаляти демонстраційні події. Зміни подій зберігаються в пам’яті сеансу, а вибір між сіткою та списком — у браузері.

## Запуск у Chrome

Потрібні Flutter SDK із Dart, сумісним із вимогою `^3.13.4` у `pubspec.yaml`, і Google Chrome. Команди запускаються з кореня проєкту.

```sh
flutter pub get
flutter run -d chrome
```

Для входу й реєстрації застосунок використовує Firebase Authentication з методом Email/Password. Клієнтську конфігурацію Web застосунок читає з `lib/firebase_options.dart`. Якщо використовуєте власний проєкт Firebase, оновіть конфігурацію Web і ввімкніть Email/Password у Firebase Authentication.

## Перевірка та збірка

```sh
flutter analyze
flutter build web
```

Результат збірки з’явиться в `build/web/`.
