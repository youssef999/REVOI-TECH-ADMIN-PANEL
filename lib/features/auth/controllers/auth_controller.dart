import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/routes/app_routes.dart';
import '../../../shared/widgets/feedback/app_snackbar.dart';

class AuthController extends GetxController {
  static const String defaultAdminEmail = 'admin@revoi.com';
  static const String defaultAdminPassword = '123456@';

  static const String updateForm = 'auth_form';
  static const String _sessionKey = 'revoi_admin_session';
  static const String _sessionEmailKey = 'revoi_admin_email';

  bool isAuthenticated = false;
  bool isLoading = false;
  bool obscurePassword = true;
  bool isRestoringSession = true;
  String adminEmail = defaultAdminEmail;
  String? errorMessage;

  @override
  void onInit() {
    super.onInit();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final current = FirebaseAuth.instance.currentUser;
      if (current?.email != null) {
        isAuthenticated = true;
        adminEmail = current!.email!;
        isRestoringSession = false;
        update([updateForm]);
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      final hasSession = prefs.getBool(_sessionKey) ?? false;
      final savedEmail = prefs.getString(_sessionEmailKey);
      if (hasSession && savedEmail != null && savedEmail.isNotEmpty) {
        isAuthenticated = true;
        adminEmail = savedEmail;
      }
    } catch (_) {
      // Keep logged out on restore failure.
    } finally {
      isRestoringSession = false;
      update([updateForm]);
    }
  }

  void togglePasswordVisibility() {
    obscurePassword = !obscurePassword;
    update([updateForm]);
  }

  String _normalizeEmail(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF\u202A-\u202E]'), '');
  }

  String _normalizePassword(String value) {
    return value
        .trim()
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF\u202A-\u202E]'), '');
  }

  bool _isDefaultAdmin(String email, String password) {
    return email == defaultAdminEmail && password == defaultAdminPassword;
  }

  Future<void> _persistSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_sessionKey, true);
    await prefs.setString(_sessionEmailKey, email);
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_sessionEmailKey);
  }

  Future<void> _ensureFirebaseAdminSession({
    required String email,
    required String password,
  }) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return;
    } on FirebaseAuthException catch (e) {
      if (e.code != 'user-not-found' &&
          e.code != 'invalid-credential' &&
          e.code != 'wrong-password' &&
          e.code != 'invalid-email') {
        // Email/password may be disabled or rate-limited; local admin still OK.
        return;
      }
    } catch (_) {
      return;
    }

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        try {
          await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        } catch (_) {}
      }
    } catch (_) {}
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = _normalizeEmail(email);
    final trimmedPassword = _normalizePassword(password);

    isLoading = true;
    errorMessage = null;
    update([updateForm]);

    final isConfiguredAdmin = _isDefaultAdmin(trimmedEmail, trimmedPassword);

    try {
      if (isConfiguredAdmin) {
        await _ensureFirebaseAdminSession(
          email: trimmedEmail,
          password: trimmedPassword,
        );
        isAuthenticated = true;
        adminEmail = defaultAdminEmail;
      } else {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: trimmedEmail,
          password: trimmedPassword,
        );
        isAuthenticated = true;
        adminEmail = cred.user?.email ?? trimmedEmail;
      }

      await _persistSession(adminEmail);
    } on FirebaseAuthException catch (_) {
      isLoading = false;
      errorMessage = 'invalid_credentials'.tr;
      update([updateForm]);
      AppSnackbar.error('invalid_credentials'.tr);
      return;
    } catch (_) {
      if (!isConfiguredAdmin) {
        isLoading = false;
        errorMessage = 'invalid_credentials'.tr;
        update([updateForm]);
        AppSnackbar.error('invalid_credentials'.tr);
        return;
      }
      // Default admin credentials are verified locally even if Firebase fails.
      isAuthenticated = true;
      adminEmail = defaultAdminEmail;
      await _persistSession(adminEmail);
    }

    isLoading = false;
    update([updateForm]);

    // Navigation stays outside auth error handling so routing issues never
    // masquerade as invalid credentials.
    Get.offAllNamed<void>(AppRoutes.dashboard);
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    await _clearSession();
    isAuthenticated = false;
    errorMessage = null;
    update([updateForm]);
    Get.offAllNamed<void>(AppRoutes.login);
  }
}
