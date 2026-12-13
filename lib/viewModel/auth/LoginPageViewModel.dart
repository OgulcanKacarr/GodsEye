import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum AuthMode { login, register }

class LoginPageViewModel extends ChangeNotifier {
  final FirebaseAuth _auth;

  LoginPageViewModel({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  AuthMode _mode = AuthMode.login;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _infoMessage;

  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  Timer? _lockoutTimer;

  static const int _maxFailedAttempts = 5;
  static const Duration _lockoutDuration = Duration(seconds: 60);

  AuthMode get mode => _mode;
  bool get isLoading => _isLoading;
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;
  bool get isRegisterMode => _mode == AuthMode.register;

  int get remainingLockoutSeconds {
    if (_lockoutUntil == null) return 0;
    final diff = _lockoutUntil!.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  bool get isLockedOut => remainingLockoutSeconds > 0;

  void setMode(AuthMode newMode) {
    if (_mode == newMode || _isLoading) return;
    _mode = newMode;
    _clearMessages();
    notifyListeners();
  }

  void toggleMode() {
    setMode(_mode == AuthMode.login ? AuthMode.register : AuthMode.login);
  }

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  void _clearMessages() {
    _errorMessage = null;
    _infoMessage = null;
  }

  String? _validateInputs({
    required String email,
    required String password,
    String? confirmPassword,
    String? displayName,
  }) {
    final trimmedEmail = email.trim();
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

    if (trimmedEmail.isEmpty) {
      return 'E-posta adresi boş bırakılamaz.';
    }
    if (!emailRegex.hasMatch(trimmedEmail)) {
      return 'Geçerli bir e-posta adresi girin.';
    }
    if (password.isEmpty) {
      return 'Şifre alanı boş bırakılamaz.';
    }

    if (isRegisterMode) {
      final cleanName = (displayName ?? '').trim();
      if (cleanName.length < 2) {
        return 'Ad soyad en az 2 karakter olmalıdır.';
      }
      if (password.length < 8) {
        return 'Yeni hesap için şifre en az 8 karakter olmalıdır.';
      }
      final hasLetter = RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]').hasMatch(password);
      final hasDigit = RegExp(r'[0-9]').hasMatch(password);
      if (!hasLetter || !hasDigit) {
        return 'Güvenlik için şifre en az bir harf ve bir rakam içermelidir.';
      }
      if (confirmPassword != password) {
        return 'Şifreler birbiriyle eşleşmiyor.';
      }
    }

    return null;
  }

  Future<UserCredential?> submit({
    required String email,
    required String password,
    String? confirmPassword,
    String? displayName,
  }) async {
    if (_isLoading) return null;

    _clearMessages();

    if (isLockedOut) {
      _errorMessage =
      'Çok fazla başarısız deneme. ${remainingLockoutSeconds} sn sonra tekrar deneyin.';
      notifyListeners();
      return null;
    }

    final validationError = _validateInputs(
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      displayName: displayName,
    );

    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return null;
    }

    _setLoading(true);
    final cleanEmail = email.trim().toLowerCase();

    try {
      if (isRegisterMode) {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );

        final cleanName = (displayName ?? '').trim();
        if (cleanName.isNotEmpty && credential.user != null) {
          await credential.user!.updateDisplayName(cleanName);
        }

        _resetFailedAttempts();
        _mode = AuthMode.login;
        _infoMessage = 'Kayıt başarılı. Sisteme giriş yapılıyor.';
        _setLoading(false);
        return credential;
      } else {
        final credential = await _auth.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );

        _resetFailedAttempts();
        _setLoading(false);
        return credential;
      }
    } on FirebaseAuthException catch (e) {
      _registerFailedAttempt();
      _errorMessage = _mapFirebaseError(e.code);
      _setLoading(false);
      return null;
    } catch (_) {
      _registerFailedAttempt();
      _errorMessage =
      'Bağlantı veya kimlik doğrulama sırasında beklenmeyen bir hata oluştu.';
      _setLoading(false);
      return null;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (_isLoading) return;
    _clearMessages();

    final cleanEmail = email.trim().toLowerCase();
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

    if (cleanEmail.isEmpty || !emailRegex.hasMatch(cleanEmail)) {
      _errorMessage = 'Şifre sıfırlama için geçerli bir e-posta adresi girin.';
      notifyListeners();
      return;
    }

    _setLoading(true);
    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);
      _infoMessage = 'Şifre sıfırlama bağlantısı $cleanEmail adresine gönderildi.';
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapFirebaseError(e.code);
    } catch (_) {
      _errorMessage = 'Şifre sıfırlama isteği gönderilemedi.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut({VoidCallback? onBeforeSignOut}) async {
    if (_isLoading) return;
    _setLoading(true);
    try {
      onBeforeSignOut?.call();
      await _auth.signOut();
      _mode = AuthMode.login;
      _clearMessages();
    } catch (_) {
      _errorMessage = 'Çıkış yapılırken bir hata oluştu.';
    } finally {
      _setLoading(false);
    }
  }

  void _registerFailedAttempt() {
    _failedAttempts += 1;
    if (_failedAttempts >= _maxFailedAttempts) {
      _lockoutUntil = DateTime.now().add(_lockoutDuration);
      _failedAttempts = 0;
      _startLockoutTicker();
    }
  }

  void _resetFailedAttempts() {
    _failedAttempts = 0;
    _lockoutUntil = null;
    _lockoutTimer?.cancel();
  }

  void _startLockoutTicker() {
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isLockedOut) {
        _lockoutUntil = null;
        timer.cancel();
        if (_errorMessage != null && _errorMessage!.contains('saniye')) {
          _errorMessage = null;
        }
      }
      notifyListeners();
    });
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'E-posta formatı geçersiz.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-posta adresi veya şifre hatalı.';
      case 'user-disabled':
        return 'Bu kullanıcı hesabı devre dışı bırakılmış.';
      case 'email-already-in-use':
        return 'Bu e-posta adresi ile zaten bir kayıt mevcut.';
      case 'weak-password':
        return 'Şifre yeterince güçlü değil.';
      case 'too-many-requests':
        return 'Çok fazla istek gönderildi. Lütfen bir süre bekleyin.';
      case 'network-request-failed':
        return 'Ağ bağlantısı kurulamadı. İnternetini kontrol et.';
      default:
        return 'Kimlik doğrulama reddedildi ($code).';
    }
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }
}