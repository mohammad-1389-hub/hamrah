import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../utils/formatters.dart' show normalizeDigits;

/// توابع کمکی احراز هویت محلی.
///
/// نسخه اول به صورت محلی و آفلاین کار می‌کند. در نسخه‌های بعدی همین
/// لایه به Firebase Authentication وصل می‌شود.
class AuthService {
  AuthService._();

  static const String _salt = 'hamrah::v1::';

  /// ایمیل یا شماره را یکدست می‌کند (حروف کوچک، ارقام لاتین، بدون فاصله).
  static String normalizeIdentifier(String value) =>
      normalizeDigits(value).replaceAll(' ', '').toLowerCase();

  /// هش رمز عبور با SHA-256 و نمک ثابت نسخه اول.
  /// برای انتشار واقعی از الگوریتم کندتر (bcrypt/argon2) یا Firebase استفاده شود.
  static String hashPassword(String password) =>
      sha256.convert(utf8.encode('$_salt$password')).toString();

  static bool isValidIdentifier(String value) {
    final v = normalizeIdentifier(value);
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    final isPhone = RegExp(r'^09\d{9}$').hasMatch(v);
    return isEmail || isPhone;
  }
}
