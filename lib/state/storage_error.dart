import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String storageError(Object error, String fallback) => switch (error) {
  String message => message,
  FormatException(:final message) => message,
  StateError(:final message) => message.toString(),
  StorageException() => 'Supabase Storage відхилив запит. Перевірте доступ до сховища та повторіть спробу.',
  FirebaseException(code: 'permission-denied' || 'unauthorized') =>
    'Доступ відхилено. Перевірте вхід та опубліковані правила Firebase.',
  FirebaseException(code: 'unavailable' || 'deadline-exceeded') =>
    'Firebase недоступний. Перевірте з’єднання і повторіть спробу.',
  FirebaseException(code: 'not-found' || 'bucket-not-found') => 'Запис або сховище не знайдено. Оновіть список або перевірте налаштування Firebase.',
  FirebaseException(code: 'quota-exceeded') =>
    'Перевірте тариф і ліміт файлового сховища Firebase.',
  _ => fallback,
};
