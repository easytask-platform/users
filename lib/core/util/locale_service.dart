import 'dart:ui';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// P3-7 (D28): persisted language choice (en/ar). Reuses secure storage so
/// no new dependency is needed; reading one small key at startup is cheap.
class LocaleService {
  static const _key = 'easytask.lang';
  static const supported = [Locale('en'), Locale('ar')];

  final FlutterSecureStorage _storage;

  LocaleService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<Locale> readLocale() async {
    final code = await _storage.read(key: _key);
    return code == 'ar' ? const Locale('ar') : const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    await _storage.write(key: _key, value: locale.languageCode);
    await Get.updateLocale(locale);
  }
}
