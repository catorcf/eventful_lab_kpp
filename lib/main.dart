import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/app_analytics.dart';
import 'core/app_config.dart';
import 'core/widgets/load_error.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/event_repository.dart';
import 'repositories/media_repository.dart';
import 'repositories/profile_repository.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'state/auth_state.dart';
import 'state/dashboard_data_state.dart';
import 'state/dashboard_view_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: useFirebaseEmulators
        ? const FirebaseOptions(
            apiKey: 'demo-eventful',
            appId: '1:123456789:web:abcdef1234567890',
            messagingSenderId: '123456789',
            projectId: 'demo-eventful',
            authDomain: 'demo-eventful.firebaseapp.com',
            storageBucket: 'demo-eventful.appspot.com',
          )
        : DefaultFirebaseOptions.currentPlatform,
  );
  if (useFirebaseEmulators) {
    await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('127.0.0.1', 8080);
    await FirebaseStorage.instance.useStorageEmulator('127.0.0.1', 9199);
    runApp(const MyApp());
    return;
  }
  await MediaRepository.configure();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    Sentry.captureException(details.exception, stackTrace: details.stack);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    Sentry.captureException(error, stackTrace: stack);
    return true;
  };

  await SentryFlutter.init((options) {
    options.dsn = 'https://03e7a1dff4fca3bf36d47733bdfae1b0@o4512405001469952.ingest.de.sentry.io/4512405010514000';
    options.environment = AppConfig.environment;
    options.tracesSampleRate = 1.0;
  }, appRunner: () => runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthState(
            AuthRepository(),
            (uid) => ProfileRepository(
              FirebaseFirestore.instance,
              uid,
              MediaRepository(uid),
            ),
          ),
        ),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => DashboardViewState()..restoreLayout(),
        ),
      ],
      child: MaterialApp(
        title: AppConfig.name,
        builder: (context, child) => AppConfig.isDev
            ? Banner(
                message: 'DEV',
                location: BannerLocation.topEnd,
                color: Colors.deepPurple,
                child: child!,
              )
            : child!,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        navigatorObservers: [
          if (appAnalytics case final analytics?)
            FirebaseAnalyticsObserver(analytics: analytics),
        ],
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final session = context.select(
      (AuthState auth) => (
        checking: auth.checkingSession,
        error: auth.sessionError,
        uid: auth.sessionUid,
      ),
    );
    if (session.checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (session.error case final error?) {
      return Scaffold(
        body: LoadError(
          message: error,
          onRetry: context.read<AuthState>().listenForSession,
        ),
      );
    }
    final uid = session.uid;
    if (uid == null) return const LoginScreen();

    return MultiProvider(
      key: ValueKey(uid),
      providers: [
        Provider(create: (_) => MediaRepository(uid)),
        ChangeNotifierProvider(
          create: (context) => DashboardDataState(
            EventRepository(
              FirebaseFirestore.instance,
              uid,
              context.read<MediaRepository>(),
            ),
          )..load(),
        ),
      ],
      child: const _DashboardNavigator(),
    );
  }
}

class _DashboardNavigator extends StatefulWidget {
  const _DashboardNavigator();

  @override
  State<_DashboardNavigator> createState() => _DashboardNavigatorState();
}

class _DashboardNavigatorState extends State<_DashboardNavigator> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final _observers = [
    if (appAnalytics case final analytics?)
      FirebaseAnalyticsObserver(analytics: analytics),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<Object?>(
      onPopWithResult: (result) => _navigatorKey.currentState!.pop(result),
      child: Navigator(
        key: _navigatorKey,
        observers: _observers,
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      ),
    );
  }
}
