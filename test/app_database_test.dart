import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('AppDatabase upserts, watches, and deletes alarms in memory', () async {
    await db.upsertAlarm(
      AlarmsCompanion.insert(
        id: 'alarm-1',
        title: 'Morning',
        hour: 7,
        minute: 15,
      ),
    );

    final list = await db.watchAlarms().first;
    expect(list, hasLength(1));
    expect(list.first.title, 'Morning');
    expect(list.first.hour, 7);

    final deleted = await db.deleteAlarmById('alarm-1');
    expect(deleted, 1);
    expect(await db.watchAlarms().first, isEmpty);
  });
}
