import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_ios_starter/features/onboarding/domain/quiz.dart';
import 'package:flutter_ios_starter/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<SharedPreferences> openQuiz(
    WidgetTester tester, {
    required NailFreeQuiz quiz,
    Locale locale = const Locale('en'),
    ValueChanged<String>? onEvent,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    await quiz.save(preferences);
    await tester.pumpWidget(
      CupertinoApp(
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: NailFreeOnboardingScreen(
          preferences: preferences,
          onPlanReady: () {},
          onEvent: onEvent,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return preferences;
  }

  testWidgets('skipping the estimate bypasses the weekly card', (tester) async {
    final preferences = await openQuiz(tester, quiz: NailFreeQuiz(step: 9));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('What have you tried before?'), findsOneWidget);
    expect(NailFreeQuiz.load(preferences).step, 11);
  });

  testWidgets('saved daily estimate produces weekly figure', (tester) async {
    final preferences = await openQuiz(
      tester,
      quiz: NailFreeQuiz(step: 9, answers: {
        'episodes': ['5']
      }),
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('35'), findsOneWidget);
    expect(NailFreeQuiz.load(preferences).answers['episodes'], ['5']);
  });

  testWidgets('growth card uses device locale and the reference formula', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final events = <String>[];
    await openQuiz(
      tester,
      quiz: NailFreeQuiz(step: 13),
      locale: const Locale('tr'),
      onEvent: events.add,
    );
    final slider = tester.widget<CupertinoSlider>(find.byType(CupertinoSlider));
    slider.onChanged!(3);
    await tester.pumpAndSettle();

    expect(find.text('3,42 mm'), findsOneWidget);
    expect(find.text('30 gün'), findsOneWidget);
    expect(events, contains('growth_visualization_interacted'));
  });

  testWidgets('a hand-map nail choice persists independently of its label',
      (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      final preferences = await openQuiz(tester, quiz: NailFreeQuiz(step: 6));
      await tester.tap(find.bySemanticsLabel('Left hand, Thumb'));
      await tester.pumpAndSettle();
      expect(NailFreeQuiz.load(preferences).answers['fingers'], ['left_thumb']);
    } finally {
      semantics.dispose();
    }
  });

  test('malformed quiz falls back without losing default onboarding', () async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(NailFreeQuiz.storageKey, '{corrupt');
    final quiz = NailFreeQuiz.load(preferences);
    expect(quiz.step, 0);
    expect(quiz.answers, isEmpty);
  });
}
