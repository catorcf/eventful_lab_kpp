import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  Future<User?> loadProfile() async {
    try {
      await currentUser?.reload();
      return currentUser;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(displayName.trim());
      await credential.user?.reload();
      await _analytics.logSignUp(signUpMethod: 'email_password');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _analytics.logLogin(loginMethod: 'email_password');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      await _analytics.logEvent(name: 'password_reset_requested');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> updateProfile({String? displayName, String? photoURL}) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) throw 'Користувач не авторизований';

      if (displayName != null && displayName.trim().isNotEmpty) {
        await user.updateDisplayName(displayName.trim());
      }
      if (photoURL != null && photoURL.trim().isNotEmpty) {
        await user.updatePhotoURL(photoURL.trim());
      }
      await user.reload();
      await _analytics.logEvent(name: 'profile_updated');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw 'Користувач не авторизований';
      }

      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      await _analytics.logEvent(name: 'password_changed');
    } on FirebaseAuthException catch (e) {
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() async {
    await _analytics.logEvent(name: 'user_logout');
    await _firebaseAuth.signOut();
  }

  String _handleAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Користувача з таким email не знайдено.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Неправильний email або пароль.';
      case 'email-already-in-use':
        return 'Ця електронна пошта вже використовується іншим акаунтом.';
      case 'weak-password':
        return 'Пароль занадто слабкий (мінімум 6 символів).';
      case 'invalid-email':
        return 'Некоректний формат електронної пошти.';
      case 'requires-recent-login':
        return 'Для зміни пароля необхідно повторно увійти в систему.';
      case 'too-many-requests':
        return 'Забагато спроб. Спробуйте пізніше.';
      default:
        return 'Помилка автентифікації: ${e.message ?? e.code}';
    }
  }
}
