import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_account.dart';
import '../utils/formatters.dart';

class AuthResult {
  final bool success;
  final String? error;
  final String? info;
  final String? debugOtp;

  const AuthResult({
    required this.success,
    this.error,
    this.info,
    this.debugOtp,
  });

  factory AuthResult.ok({String? info, String? debugOtp}) =>
      AuthResult(success: true, info: info, debugOtp: debugOtp);

  factory AuthResult.fail(String error) =>
      AuthResult(success: false, error: error);
}

class PasswordStrength {
  final double score; // 0.0 to 1.0
  final String label;
  final bool hasMinLength;
  final bool hasUpper;
  final bool hasLower;
  final bool hasDigit;
  final bool hasSpecial;

  const PasswordStrength({
    required this.score,
    required this.label,
    required this.hasMinLength,
    required this.hasUpper,
    required this.hasLower,
    required this.hasDigit,
    required this.hasSpecial,
  });

  bool get isStrongEnough =>
      hasMinLength && hasUpper && hasLower && hasDigit && hasSpecial;
}

class AuthStore extends ChangeNotifier {
  static const _usersKey = 'donara_users_v1';
  static const _sessionUserIdKey = 'donara_session_user_id_v1';
  static const _maxFailedAttempts = 5;
  static const _lockoutDuration = Duration(seconds: 30);
  static const _otpValidity = Duration(minutes: 2);

  SharedPreferences? _prefs;
  bool _isLoaded = false;

  List<UserAccount> _users = [];
  UserAccount? _currentUser;

  int _failedAttempts = 0;
  DateTime? _lockoutUntil;

  String? _pendingOtp;
  String? _pendingOtpTarget; // normalized email or phone
  DateTime? _otpExpiresAt;

  bool get isLoaded => _isLoaded;
  UserAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  bool get isLockedOut =>
      _lockoutUntil != null && DateTime.now().isBefore(_lockoutUntil!);

  int get lockoutRemainingSeconds {
    if (_lockoutUntil == null) return 0;
    final diff = _lockoutUntil!.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  Future<void> init({SharedPreferences? prefs}) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    final rawUsers = _prefs!.getString(_usersKey);
    if (rawUsers != null && rawUsers.isNotEmpty) {
      final list = jsonDecode(rawUsers) as List<dynamic>;
      _users = list
          .map((e) => UserAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final savedId = _prefs!.getString(_sessionUserIdKey);
    if (savedId != null && savedId.isNotEmpty) {
      for (final u in _users) {
        if (u.id == savedId) {
          _currentUser = u;
          break;
        }
      }
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _usersKey,
      jsonEncode(_users.map((u) => u.toJson()).toList()),
    );
    if (_currentUser != null) {
      await prefs.setString(_sessionUserIdKey, _currentUser!.id);
    } else {
      await prefs.remove(_sessionUserIdKey);
    }
  }

  // ---------- Security Helpers ----------
  static String generateSalt([int length = 16]) {
    final rng = Random.secure();
    final bytes = List<int>.generate(length, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Computes a salted, iterated SHA-256 digest (key-stretched) so raw
  /// passwords are never stored anywhere on disk.
  static String hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt:$password');
    for (int i = 0; i < 2500; i++) {
      digest = sha256.convert([...utf8.encode(salt), ...digest]).bytes;
    }
    return base64UrlEncode(digest);
  }

  static bool verifyPassword(String password, String salt, String expectedHash) {
    final computed = hashPassword(password, salt);
    if (computed.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < computed.length; i++) {
      diff |= computed.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[^\d+]'), '');

  static bool isValidEmail(String email) {
    final trimmed = email.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 && digits.length <= 15;
  }

  static PasswordStrength evaluatePassword(String password) {
    final hasMinLength = password.length >= 8;
    final hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final hasLower = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    final hasSpecial = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\\[\];]').hasMatch(
      password,
    );

    final passed = [
      hasMinLength,
      hasUpper,
      hasLower,
      hasDigit,
      hasSpecial,
    ].where((b) => b).length;

    final score = passed / 5.0;
    final label = switch (passed) {
      0 || 1 => 'Very weak',
      2 => 'Weak',
      3 => 'Fair',
      4 => 'Good',
      _ => 'Strong',
    };

    return PasswordStrength(
      score: score,
      label: label,
      hasMinLength: hasMinLength,
      hasUpper: hasUpper,
      hasLower: hasLower,
      hasDigit: hasDigit,
      hasSpecial: hasSpecial,
    );
  }

  String _generateOtp() {
    final rng = Random.secure();
    final code = 100000 + rng.nextInt(900000);
    return code.toString();
  }

  UserAccount? _findByIdentifier(String identifier) {
    final normEmail = normalizeEmail(identifier);
    final normPhone = normalizePhone(identifier);
    for (final u in _users) {
      if (u.email == normEmail) return u;
      if (normPhone.isNotEmpty &&
          u.phone.isNotEmpty &&
          normalizePhone(u.phone) == normPhone) {
        return u;
      }
    }
    return null;
  }

  void _registerFailure() {
    _failedAttempts++;
    if (_failedAttempts >= _maxFailedAttempts) {
      _lockoutUntil = DateTime.now().add(_lockoutDuration);
      _failedAttempts = 0;
    }
    notifyListeners();
  }

  void _clearFailures() {
    _failedAttempts = 0;
    _lockoutUntil = null;
  }

  // ---------- Registration ----------
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    final name = fullName.trim();
    final normEmail = normalizeEmail(email);
    final normPhone = normalizePhone(phone);

    if (name.length < 2) {
      return AuthResult.fail('Please enter your full name.');
    }
    if (!isValidEmail(normEmail)) {
      return AuthResult.fail('Please enter a valid email address.');
    }
    if (!isValidPhone(normPhone)) {
      return AuthResult.fail(
        'Please enter a valid phone number (10–15 digits).',
      );
    }
    if (!evaluatePassword(password).isStrongEnough) {
      return AuthResult.fail(
        'Password must be 8+ chars with uppercase, lowercase, number, and symbol.',
      );
    }
    if (password != confirmPassword) {
      return AuthResult.fail('Passwords do not match.');
    }

    if (_users.any((u) => u.email == normEmail)) {
      return AuthResult.fail('An account with this email already exists.');
    }
    if (_users.any((u) => normalizePhone(u.phone) == normPhone)) {
      return AuthResult.fail(
        'An account with this phone number already exists.',
      );
    }

    final salt = generateSalt();
    final hash = hashPassword(password, salt);
    final now = DateTime.now();

    final user = UserAccount(
      id: Formatters.generateId('usr'),
      fullName: name,
      email: normEmail,
      phone: normPhone,
      passwordHash: hash,
      passwordSalt: salt,
      createdAt: now,
      lastLoginAt: now,
    );

    _users.add(user);
    _currentUser = user;
    _clearFailures();
    await _persist();
    notifyListeners();
    return AuthResult.ok(info: 'Welcome to Donara, ${user.fullName}!');
  }

  // ---------- Email / Phone + Password Login ----------
  Future<AuthResult> loginWithPassword({
    required String identifier,
    required String password,
  }) async {
    if (isLockedOut) {
      return AuthResult.fail(
        'Too many failed attempts. Try again in ${lockoutRemainingSeconds}s.',
      );
    }

    final trimmed = identifier.trim();
    if (trimmed.isEmpty || password.isEmpty) {
      return AuthResult.fail('Enter your email/phone and password.');
    }

    final user = _findByIdentifier(trimmed);
    if (user == null ||
        !verifyPassword(password, user.passwordSalt, user.passwordHash)) {
      _registerFailure();
      if (isLockedOut) {
        return AuthResult.fail(
          'Account temporarily locked for ${_lockoutDuration.inSeconds}s due to failed attempts.',
        );
      }
      final left = _maxFailedAttempts - _failedAttempts;
      return AuthResult.fail(
        'Invalid credentials. $left attempt${left == 1 ? '' : 's'} remaining.',
      );
    }

    _clearFailures();
    final updated = user.copyWith(lastLoginAt: DateTime.now());
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx != -1) _users[idx] = updated;
    _currentUser = updated;
    await _persist();
    notifyListeners();
    return AuthResult.ok(info: 'Signed in as ${updated.fullName}.');
  }

  // ---------- Phone OTP Login ----------
  Future<AuthResult> requestOtp(String identifier) async {
    final normPhone = normalizePhone(identifier);
    final normEmail = normalizeEmail(identifier);
    final isEmail = isValidEmail(normEmail);
    final isPhone = isValidPhone(normPhone);

    if (!isEmail && !isPhone) {
      return AuthResult.fail('Enter a valid phone number or email address.');
    }

    final user = _findByIdentifier(identifier);
    if (user == null) {
      return AuthResult.fail(
        'No account found for that ${isPhone ? 'phone number' : 'email'}.',
      );
    }

    _pendingOtp = _generateOtp();
    _pendingOtpTarget = isEmail ? normEmail : normPhone;
    _otpExpiresAt = DateTime.now().add(_otpValidity);

    return AuthResult.ok(
      info: 'Verification code sent (demo OTP shown below).',
      debugOtp: _pendingOtp,
    );
  }

  Future<AuthResult> verifyOtpAndLogin({
    required String phone,
    required String otp,
  }) async {
    if (isLockedOut) {
      return AuthResult.fail(
        'Too many failed attempts. Try again in ${lockoutRemainingSeconds}s.',
      );
    }

    final normPhone = normalizePhone(phone);
    if (_pendingOtp == null ||
        _otpExpiresAt == null ||
        _pendingOtpTarget != normPhone) {
      return AuthResult.fail('Please request a new OTP code first.');
    }
    if (DateTime.now().isAfter(_otpExpiresAt!)) {
      _pendingOtp = null;
      return AuthResult.fail('OTP code has expired. Please resend.');
    }
    if (otp.trim() != _pendingOtp) {
      _registerFailure();
      return AuthResult.fail('Incorrect OTP code. Please try again.');
    }

    final user = _findByIdentifier(normPhone);
    if (user == null) {
      return AuthResult.fail('Account not found.');
    }

    _pendingOtp = null;
    _pendingOtpTarget = null;
    _otpExpiresAt = null;
    _clearFailures();

    final updated = user.copyWith(lastLoginAt: DateTime.now());
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx != -1) _users[idx] = updated;
    _currentUser = updated;
    await _persist();
    notifyListeners();
    return AuthResult.ok(info: 'Signed in as ${updated.fullName}.');
  }

  // ---------- Password Reset ----------
  Future<AuthResult> resetPasswordWithOtp({
    required String identifier,
    required String otp,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final normEmail = normalizeEmail(identifier);
    final normPhone = normalizePhone(identifier);
    final matchesTarget =
        _pendingOtpTarget == normEmail || _pendingOtpTarget == normPhone;

    if (_pendingOtp == null || _otpExpiresAt == null || !matchesTarget) {
      return AuthResult.fail('Please request a reset code first.');
    }
    if (DateTime.now().isAfter(_otpExpiresAt!)) {
      _pendingOtp = null;
      return AuthResult.fail('Reset code expired. Request a new one.');
    }
    if (otp.trim() != _pendingOtp) {
      return AuthResult.fail('Invalid reset code.');
    }
    if (!evaluatePassword(newPassword).isStrongEnough) {
      return AuthResult.fail(
        'Password must be 8+ chars with uppercase, lowercase, number, and symbol.',
      );
    }
    if (newPassword != confirmPassword) {
      return AuthResult.fail('Passwords do not match.');
    }

    final user = _findByIdentifier(identifier);
    if (user == null) {
      return AuthResult.fail('Account not found.');
    }

    final newSalt = generateSalt();
    final newHash = hashPassword(newPassword, newSalt);
    final updated = user.copyWith(passwordSalt: newSalt, passwordHash: newHash);
    final idx = _users.indexWhere((u) => u.id == user.id);
    if (idx != -1) _users[idx] = updated;

    _pendingOtp = null;
    _pendingOtpTarget = null;
    _otpExpiresAt = null;
    _clearFailures();
    await _persist();
    notifyListeners();
    return AuthResult.ok(info: 'Password updated! You can now sign in.');
  }

  // ---------- Sign Out ----------
  Future<void> signOut() async {
    _currentUser = null;
    await _persist();
    notifyListeners();
  }
}
