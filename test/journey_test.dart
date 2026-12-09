import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_ios_starter/core/database/app_database.dart';
import 'package:flutter_ios_starter/core/preferences/preferences_service.dart';
import 'package:flutter_ios_starter/app/nailfree_settings.dart';
import 'package:flutter_ios_starter/app/theme.dart';
import 'package:flutter_ios_starter/features/journey/journey_progress.dart';
import 'package:flutter_ios_starter/features/journey/journey_dashboard.dart';
import 'package:flutter_ios_starter/features/journey/journey_log.dart';
import 'package:flutter_ios_starter/features/journey/journey_sos.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

class _DashboardDatabase extends AppDatabase {
  _DashboardDatabase(this.events) : super(NativeDatabase.memory());

  final List<HabitEvent> events;

  @override
  Stream<List<HabitEvent>> watchHabitEvents() => Stream.value(events);
}

void main() {
  DateTime day(int number) => DateTime(2026, 11, number, 13);

  test('confirmed streak uses only explicit confirmation and preserves history',
      () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    for (final date in [10, 11, 13, 14]) {
      await database.logHabit(HabitEventKind.biteFree, now: day(date));
    }
    await database.logHabit(HabitEventKind.noticed,
        now: day(12), context: 'phone');
    await database.logHabit(HabitEventKind.exercise,
        now: day(14), detail: 'day_1');

    var progress = HabitProgress(await database.readHabitEvents(), day(15));
    expect(progress.confirmedDays, 4);
    expect(progress.currentStreak, 2);
    expect(progress.longestStreak, 2);
    expect(progress.nextActivityDay(30), 2);

    await database.logHabit(HabitEventKind.bit,
        now: day(15), finger: 'left_thumb');
    progress = HabitProgress(await database.readHabitEvents(), day(15));
    expect(progress.currentStreak, 0);
    expect(progress.longestStreak, 2);
    expect(progress.confirmedDays, 4);
    expect(progress.fingerBites, {'left_thumb': 1});
    expect(progress.completedActivities, {'day_1'});
  });

  test('a check-in can be corrected without creating duplicate dates',
      () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.logHabit(HabitEventKind.biteFree, now: day(10));
    await database.logHabit(HabitEventKind.skipped, now: day(10));
    await database.logHabit(HabitEventKind.biteFree, now: day(11));
    await database.logHabit(HabitEventKind.bit, now: day(11));
    await database.logHabit(HabitEventKind.uncertain, now: day(12));
    await database.logHabit(HabitEventKind.fingerNote,
        now: day(10), finger: 'left_thumb', detail: 'one');
    await database.logHabit(HabitEventKind.fingerNote,
        now: day(12), finger: 'left_thumb', detail: 'two');

    final records = await database.readHabitEvents();
    final progress = HabitProgress(records, day(12));
    expect(records.length, 5);
    expect(progress.todayStatus, HabitEventKind.uncertain);
    expect(progress.confirmedDays, 0);
    expect(progress.checkInDays, 2);
    expect(progress.fingerNotes, {'left_thumb': 'two'});
  });

  test('trends show recorded contexts and count missing ones in coverage',
      () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await database.logHabit(HabitEventKind.noticed,
        now: day(6), context: 'edge');
    await database.logHabit(HabitEventKind.noticed, now: day(13));
    await database.logHabit(HabitEventKind.practiced,
        now: day(14), context: 'edge');
    await database.logHabit(HabitEventKind.exercise,
        now: day(14), detail: 'day_1');
    await database.logHabit(HabitEventKind.exercise,
        now: day(15), detail: 'day_2');

    final progress = HabitProgress(await database.readHabitEvents(), day(15));
    expect(progress.previousWeek.counts, {'edge': 1});
    expect(progress.recentWeek.counts, {'edge': 1});
    expect(progress.recentWeek.entries, 2);
    expect(progress.recentWeek.withContext, 1);
    expect(progress.weeklyPracticeDays, 2);
  });

  test('database migration preserves v1 alarms, and events can be erased',
      () async {
    final database = AppDatabase(NativeDatabase.memory(setup: (database) {
      database.execute('''
        CREATE TABLE alarms (
          id TEXT PRIMARY KEY NOT NULL,
          title TEXT NOT NULL,
          hour INTEGER NOT NULL,
          minute INTEGER NOT NULL,
          weekdays_csv TEXT NOT NULL DEFAULT '',
          is_enabled INTEGER NOT NULL DEFAULT 1,
          created_at INTEGER NOT NULL DEFAULT 0
        );
        INSERT INTO alarms (id, title, hour, minute) VALUES ('old', 'Old alarm', 8, 30);
        PRAGMA user_version = 1;
      ''');
    }));
    addTearDown(database.close);
    expect((await database.watchAlarms().first).single.id, 'old');
    await database.logHabit(HabitEventKind.noticed);
    expect(await database.clearHabitEvents(), 1);
    expect(await database.readHabitEvents(), isEmpty);
  });

  testWidgets('SOS can pause, resume and exit without requiring a log',
      (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final events = <String>[];
    await tester.pumpWidget(CupertinoApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => CupertinoButton(
          onPressed: () => Navigator.of(context).push<void>(
            CupertinoPageRoute(
              builder: (_) =>
                  JourneySosScreen(database: database, onEvent: events.add),
            ),
          ),
          child: const Text('Open SOS'),
        ),
      ),
    ));
    await tester.tap(find.text('Open SOS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    expect(events, isEmpty);
    await tester.tap(find.text('Resume'));
    await tester.pump();
    await tester.tap(find.byType(CupertinoNavigationBarBackButton));
    await tester.pumpAndSettle();
    expect(find.text('Open SOS'), findsOneWidget);
    expect(events, isEmpty);
  });
  testWidgets('bottom tabs retain the selected finger and show its own note',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final database = _DashboardDatabase([
      for (final (id, side, note) in [
        (1, 'left', 'Left sample note'),
        (2, 'right', 'Right sample note'),
      ])
        HabitEvent(
          id: id,
          kind: HabitEventKind.fingerNote.name,
          localDay: habitDayKey(day(1)),
          occurredAt: day(1),
          finger: '${side}_thumb',
          detail: note,
        ),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
      child: CupertinoApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: JourneyDashboard(
          preferences: prefs,
          onPhotos: () {},
          onSettings: () {},
        ),
      ),
    ));
    await tester.pump();
    await tester.pumpAndSettle();
    final bar = find.byType(CupertinoTabBar);
    Finder tab(String label) =>
        find.descendant(of: bar, matching: find.text(label));
    expect(tab('Today'), findsOneWidget);
    expect(tab('Progress'), findsOneWidget);
    await tester.tap(tab('Tools'));
    await tester.pumpAndSettle();
    for (final (side, note) in [
      ('left', 'Left sample note'),
      ('right', 'Right sample note'),
    ]) {
      final selector = find.byKey(ValueKey('finger-${side}_thumb'));
      await tester.scrollUntilVisible(selector, 180);
      await tester.pumpAndSettle();
      await tester.tap(selector);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(note), 100);
      expect(find.text(note), findsOneWidget);
    }
    await tester.tap(tab('Progress'));
    await tester.pumpAndSettle();
    await tester.tap(tab('Tools'));
    await tester.pumpAndSettle();
    expect(find.text('Right sample note').hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('settings and progress fit a narrow screen at large text',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    for (final locale in AppLocalizations.supportedLocales) {
      for (final brightness in Brightness.values) {
        for (final screen in [
          NailFreeSettings(
            onDelete: () async {},
            exportRecords: () async => <Object>[],
          ),
          CupertinoPageScaffold(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: JourneyProgressSections(
                progress: HabitProgress([], day(1)),
              ),
            ),
          ),
        ]) {
          await tester.pumpWidget(ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: CupertinoApp(
              locale: locale,
              theme: AppTheme.cupertinoTheme(brightness),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
              home: screen,
            ),
          ));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    }
  });
}
