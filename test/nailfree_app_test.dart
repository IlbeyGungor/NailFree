import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/core/preferences/preferences_service.dart';
import 'package:flutter_ios_starter/features/journey/journey_dashboard.dart';
import 'package:flutter_ios_starter/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter_ios_starter/features/paywall/nailfree_paywall.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';
import 'package:flutter_ios_starter/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> mountApp(WidgetTester tester, Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: const NailFreeApp(),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('resolves System mode against the supported device locales',
      (tester) async {
    tester.binding.platformDispatcher.localesTestValue = const [
      Locale('ja', 'JP'),
      Locale('tr', 'TR'),
    ];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    await mountApp(tester, {});
    final onboarding = tester.element(find.byType(NailFreeOnboardingScreen));
    expect(Localizations.localeOf(onboarding).languageCode, 'tr');
    expect(AppLocalizations.of(onboarding).localeName, 'tr');
  });

  testWidgets('a saved plan opens the hard gate with safety available',
      (tester) async {
    await mountApp(
        tester, {'nailfree.planReady.v1': true, 'preferred_locale': 'de'});
    final gate = find.byType(NailFreeAccessGate);
    final strings = AppLocalizations.of(tester.element(gate));
    expect(strings.localeName, 'de');
    expect(find.byType(JourneyDashboard), findsNothing);
    final safety = find.text(strings.paywallSafety);
    await tester.scrollUntilVisible(safety, 200);
    await tester.pumpAndSettle();
    await tester.tap(safety);
    await tester.pumpAndSettle();
    expect(find.text(strings.safetyText), findsOneWidget);
  });
}
