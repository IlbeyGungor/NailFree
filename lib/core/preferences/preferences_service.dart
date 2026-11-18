import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in ProviderScope.',
  );
});

class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _localeKey = 'preferred_locale';
  static const _brightnessKey = 'preferred_brightness';
  static const _proEntitlementKey = 'cached_pro_entitlement';

  String? get preferredLocaleCode => _prefs.getString(_localeKey);

  Future<void> setPreferredLocaleCode(String? code) async {
    if (code == null || code.isEmpty) {
      await _prefs.remove(_localeKey);
    } else {
      await _prefs.setString(_localeKey, code);
    }
  }

  Brightness? get preferredBrightness {
    final value = _prefs.getString(_brightnessKey);
    return switch (value) {
      'light' => Brightness.light,
      'dark' => Brightness.dark,
      _ => null,
    };
  }

  Future<void> setPreferredBrightness(Brightness? brightness) async {
    if (brightness == null) {
      await _prefs.remove(_brightnessKey);
    } else {
      await _prefs.setString(_brightnessKey, brightness.name);
    }
  }

  bool get cachedProEntitlement => _prefs.getBool(_proEntitlementKey) ?? false;

  Future<void> setCachedProEntitlement(bool isPro) async {
    await _prefs.setBool(_proEntitlementKey, isPro);
  }
}

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  return PreferencesService(ref.watch(sharedPreferencesProvider));
});

final brightnessOverrideProvider = StateProvider<Brightness?>((ref) {
  return ref.watch(preferencesServiceProvider).preferredBrightness;
});

final localeOverrideProvider = StateProvider<Locale?>((ref) {
  final code = ref.watch(preferencesServiceProvider).preferredLocaleCode;
  return code == null ? null : Locale(code);
});
