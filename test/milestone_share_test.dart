import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ios_starter/core/database/app_database.dart';
import 'package:flutter_ios_starter/features/growth/milestone_share.dart';
import 'package:flutter_ios_starter/features/journey/journey_log.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a milestone uses real practice and previews before sharing',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('com.nailfree/photos');
    final messenger = tester.binding.defaultBinaryMessenger;
    var shares = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      shares++;
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final now = DateTime(2026, 12, 5);
    expect(canShareMilestone(HabitProgress(const [], now)), isFalse);
    final activity = HabitEvent(
      id: 1,
      kind: HabitEventKind.practiced.name,
      localDay: habitDayKey(now),
      occurredAt: now,
      context: 'private trigger',
      finger: 'private finger',
      detail: 'private note',
    );
    final progress = HabitProgress([activity], now);

    await tester.pumpWidget(CupertinoApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => CupertinoPageScaffold(
          child: Center(
            child: CupertinoButton(
              onPressed: () async {
                await showMilestoneShare(context, progress);
              },
              child: const Text('Preview'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Days practiced in the past 7 days'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
    expect(shares, 0);

    final choose = find.text('Choose a milestone');
    await tester.ensureVisible(choose);
    await tester.tap(choose);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alternative responses practiced'));
    await tester.pumpAndSettle();
    expect(find.text('Alternative responses practiced'), findsOneWidget);
    expect(shares, 0);
  });
}
