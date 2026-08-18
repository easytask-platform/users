import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// P4-2 (D31): persisted theme choice, device-local per FR-12. Same pattern as
/// [LocaleService]: one small secure-storage key ('light' | 'dark'), read once
/// before the first frame; an absent key means "follow the system".
class ThemeService {
  static const storageKey = 'easytask.theme';

  final FlutterSecureStorage _storage;

  /// Current choice, observable so UI (the profile tile) can react.
  final Rx<ThemeMode> mode = ThemeMode.system.obs;

  ThemeService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  /// Storage-level read: maps 'light'/'dark' to the mode, anything else
  /// (absent key, junk) to [ThemeMode.system].
  Future<ThemeMode> readThemeMode() async {
    final stored = await _storage.read(key: storageKey);
    mode.value = switch (stored) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return mode.value;
  }

  /// Storage-level write: system is stored as "no key" so a fresh install and
  /// an explicit "system" choice are the same state.
  Future<void> saveThemeMode(ThemeMode mode) async {
    if (mode == ThemeMode.system) {
      await _storage.delete(key: storageKey);
    } else {
      await _storage.write(key: storageKey, value: mode.name);
    }
  }

  /// Persist and apply (GetMaterialApp rebuilds with the new themeMode).
  Future<void> setThemeMode(ThemeMode newMode) async {
    await saveThemeMode(newMode);
    mode.value = newMode;
    Get.changeThemeMode(newMode);
  }
}
