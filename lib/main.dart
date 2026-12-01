import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:provider/provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/widgets/load_error.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'state/auth_state.dart';
import 'state/dashboard_data_state.dart';
import 'state/dashboard_view_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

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
    options.tracesSampleRate = 1.0;
  }, appRunner: () => runApp(const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static final FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
    analytics: analytics,
  );

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState(AuthRepository())),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => DashboardViewState()..restoreLayout(),
        ),
      ],
      child: MaterialApp(
        title: 'Eventful',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        navigatorObservers: [observer],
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
    if (session.uid == null) return const LoginScreen();

    return ChangeNotifierProvider(
      key: ValueKey(session.uid),
      create: (_) => DashboardDataState()..load(),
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
  late final _observer = FirebaseAnalyticsObserver(analytics: MyApp.analytics);

  @override
  Widget build(BuildContext context) {
    return NavigatorPopHandler<Object?>(
      onPopWithResult: (result) => _navigatorKey.currentState!.pop(result),
      child: Navigator(
        key: _navigatorKey,
        observers: [_observer],
        onGenerateRoute: (_) =>
            MaterialPageRoute<void>(builder: (_) => const DashboardScreen()),
      ),
    );
  }
}
