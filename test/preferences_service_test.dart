import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/core/preferences/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PreferencesService persists locale, brightness, and pro entitlement',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService(await SharedPreferences.getInstance());

    expect(prefs.preferredLocaleCode, isNull);
    expect(prefs.preferredBrightness, isNull);
    expect(prefs.cachedProEntitlement, isFalse);

    await prefs.setPreferredLocaleCode('tr');
    await prefs.setPreferredBrightness(Brightness.dark);
    await prefs.setCachedProEntitlement(true);

    expect(prefs.preferredLocaleCode, 'tr');
    expect(prefs.preferredBrightness, Brightness.dark);
    expect(prefs.cachedProEntitlement, isTrue);
  });
}
