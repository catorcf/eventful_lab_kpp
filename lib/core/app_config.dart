abstract final class AppConfig {
  static const environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'prod',
  );
  static const isDev = environment == 'dev';
  static const name = String.fromEnvironment(
    'APP_NAME',
    defaultValue: isDev ? 'Eventful DEV' : 'Eventful',
  );
}
