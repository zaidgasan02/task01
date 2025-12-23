import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:io';

class BiometricService {
  final _biometric = LocalAuthentication();
  final _storage = const FlutterSecureStorage();

  /// تسجيل الدخول وحفظ الجلسة
  Future<void> login(String userId) async {
    await _storage.write(key: 'userId', value: userId);
  }

  /// تسجيل الخروج وحذف الجلسة
  Future<void> logout() async {
    await _storage.delete(key: 'userId');
  }

  /// التحقق من الجلسة وطلب المصادقة البيومترية
  Future<bool> authenticate() async {
    final userId = await _storage.read(key: 'userId');
    if (userId == null) return false; // لا توجد جلسة

    if (!Platform.isAndroid && !Platform.isIOS) return false;

    final canCheck = await _biometric.canCheckBiometrics;
    if (!canCheck) return false;

    final authenticated = await _biometric.authenticate(
      localizedReason: 'Authenticate to access PayLite',
      options: const AuthenticationOptions(biometricOnly: true),
    );

    return authenticated;
  }
}
