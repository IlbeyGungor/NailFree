import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/app/theme.dart';
import 'package:flutter_ios_starter/core/alarm/alarm_service.dart';
import 'package:flutter_ios_starter/core/preferences/preferences_service.dart';
import 'package:flutter_ios_starter/features/home/presentation/home_screen.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'HomeScreen renders across all 5 locales and Dark/Light mode without overflow',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      for (final locale in AppLocalizations.supportedLocales) {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                alarmCapabilitiesProvider.overrideWith(
                  (ref) async => const AlarmCapabilities(
                    supportsAlarmKit: true,
                    iosVersion: '26.0',
                    authorizationStatus: 'authorized',
                  ),
                ),
              ],
              child: CupertinoApp(
                locale: locale,
                theme: AppTheme.cupertinoTheme(brightness),
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                home: const HomeScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
