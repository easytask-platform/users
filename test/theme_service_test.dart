import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:users/core/util/theme_service.dart';

/// In-memory FlutterSecureStorage double (avoids platform-channel secure
/// storage), mirroring the FakeTokenStorage pattern in api_client_test.dart.
class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.remove(key);
  }
}

void main() {
  group('ThemeService persistence (P4-2, D31)', () {
    test('defaults to system when nothing is stored', () async {
      final service = ThemeService(FakeSecureStorage());
      expect(await service.readThemeMode(), ThemeMode.system);
      expect(service.mode.value, ThemeMode.system);
    });

    test('round-trips light and dark through storage', () async {
      final storage = FakeSecureStorage();
      final service = ThemeService(storage);

      await service.saveThemeMode(ThemeMode.dark);
      expect(storage.values[ThemeService.storageKey], 'dark');
      expect(await service.readThemeMode(), ThemeMode.dark);

      await service.saveThemeMode(ThemeMode.light);
      expect(storage.values[ThemeService.storageKey], 'light');
      expect(await service.readThemeMode(), ThemeMode.light);
    });

    test('system choice deletes the key (fresh install == system)', () async {
      final storage = FakeSecureStorage();
      final service = ThemeService(storage);

      await service.saveThemeMode(ThemeMode.dark);
      await service.saveThemeMode(ThemeMode.system);
      expect(storage.values.containsKey(ThemeService.storageKey), isFalse);
      expect(await service.readThemeMode(), ThemeMode.system);
    });

    test('junk stored value falls back to system', () async {
      final storage = FakeSecureStorage();
      storage.values[ThemeService.storageKey] = 'sepia';
      final service = ThemeService(storage);
      expect(await service.readThemeMode(), ThemeMode.system);
    });

    test('readThemeMode updates the observable mode', () async {
      final storage = FakeSecureStorage();
      storage.values[ThemeService.storageKey] = 'dark';
      final service = ThemeService(storage);
      await service.readThemeMode();
      expect(service.mode.value, ThemeMode.dark);
    });
  });
}
