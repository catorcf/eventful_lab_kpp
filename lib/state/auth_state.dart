import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

enum AuthAction {
  signIn,
  signUp,
  resetPassword,
  loadProfile,
  updateProfile,
  changePassword,
  signOut,
}

class AuthState extends ChangeNotifier {
  AuthState(this._repository) {
    listenForSession();
  }

  final AuthRepository _repository;
  StreamSubscription<User?>? _sessionSubscription;
  User? _user;
  String? _loadedProfileUid;
  bool _checkingSession = true;
  String? _sessionError;
  AuthAction? _activeAction;
  final _errors = <AuthAction, String>{};
  bool _disposed = false;

  User? get user => _user;
  String? get sessionUid =>
      isRunning(AuthAction.signIn) || isRunning(AuthAction.signUp)
      ? null
      : _user?.uid;
  bool get profileLoaded =>
      _loadedProfileUid != null && _loadedProfileUid == _user?.uid;
  bool get checkingSession => _checkingSession;
  String? get sessionError => _sessionError;
  bool get isBusy => _activeAction != null;
  bool isRunning(AuthAction action) => _activeAction == action;
  String? errorFor(AuthAction action) => _errors[action];

  void listenForSession() {
    unawaited(_sessionSubscription?.cancel());
    _checkingSession = true;
    _sessionError = null;
    _sessionSubscription = _repository.authStateChanges.listen(
      (user) {
        if (user?.uid != _user?.uid) {
          _loadedProfileUid = null;
          _errors.clear();
        }
        _user = user;
        _checkingSession = false;
        _sessionError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _checkingSession = false;
        _sessionError = 'Не вдалося перевірити стан входу.';
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void clearError(AuthAction action) {
    if (_errors.remove(action) != null) notifyListeners();
  }

  Future<bool> signIn({required String email, required String password}) =>
      _run(AuthAction.signIn, () async {
        await _repository.signIn(email: email, password: password);
        _user = _repository.currentUser;
      });

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) => _run(AuthAction.signUp, () async {
    await _repository.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
    _user = _repository.currentUser;
  });

  Future<bool> resetPassword(String email) => _run(
    AuthAction.resetPassword,
    () => _repository.sendPasswordResetEmail(email: email),
  );

  Future<bool> loadProfile() => _run(AuthAction.loadProfile, () async {
    final uid = _user?.uid;
    final profile = await _repository.loadProfile();
    if (_user?.uid != uid) return;
    if (profile == null) throw 'Не вдалося завантажити профіль.';
    _user = profile;
    _loadedProfileUid = profile.uid;
  });

  Future<bool> updateProfile({
    required String displayName,
    required String photoURL,
  }) => _run(AuthAction.updateProfile, () async {
    try {
      await _repository.updateProfile(
        displayName: displayName,
        photoURL: photoURL,
      );
    } finally {
      _user = _repository.currentUser;
    }
  });

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _run(
    AuthAction.changePassword,
    () => _repository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    ),
  );

  Future<bool> signOut() => _run(AuthAction.signOut, _repository.signOut);

  Future<bool> _run(
    AuthAction action,
    Future<void> Function() operation,
  ) async {
    if (isBusy || _disposed) return false;
    _activeAction = action;
    _errors.remove(action);
    notifyListeners();

    try {
      await operation();
      return true;
    } catch (error) {
      _errors[action] = error is String
          ? error
          : 'Операція не вдалася. Спробуйте ще раз.';
      return false;
    } finally {
      _activeAction = null;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_sessionSubscription?.cancel());
    super.dispose();
  }
}
