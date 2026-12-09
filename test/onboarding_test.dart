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
    bool educationOnly = false,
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
          educationOnly: educationOnly,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return preferences;
  }

  test('default onboarding has seven questions and retains the legacy flow',
      () {
    final quiz = NailFreeQuiz();
    expect(quiz.visibleSteps, [0, 1, 4, 5, 6, 7, 12, 14, 15, 17, 20]);
    expect(quiz.visibleSteps.where(quizQuestions.containsKey), hasLength(7));
    expect(quiz.legacySteps, isNot(contains(10)));
    quiz.answers['episodes'] = ['5'];
    expect(quiz.legacySteps, contains(10));
    expect(quiz.weeklyEpisodeRange, (35, 35));
  });

  testWidgets('a saved legacy step resumes at the next visible question',
      (tester) async {
    final preferences = await openQuiz(
      tester,
      quiz: NailFreeQuiz(step: 9, answers: {
        'episodes': ['5']
      }),
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(NailFreeQuiz.load(preferences).step, 14);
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
      educationOnly: true,
    );
    for (var index = 0; index < 2; index++) {
      final next = find.text('Devam et');
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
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
      final preferences = await openQuiz(tester,
          quiz: NailFreeQuiz(step: 6, answers: {
            'fingers': ['all']
          }));
      await tester.tap(find.bySemanticsLabel('Left hand, Thumb'));
      await tester.pumpAndSettle();
      final fingers = NailFreeQuiz.load(preferences).answers['fingers'];
      expect(fingers, hasLength(9));
      expect(fingers, isNot(contains('left_thumb')));
      expect(fingers, contains('right_thumb'));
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
