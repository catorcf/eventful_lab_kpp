import 'package:firebase_analytics/firebase_analytics.dart';

const useFirebaseEmulators = bool.fromEnvironment('EVENTFUL_EMULATORS');

FirebaseAnalytics? get appAnalytics =>
    useFirebaseEmulators ? null : FirebaseAnalytics.instance;
