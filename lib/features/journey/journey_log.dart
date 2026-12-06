import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

enum HabitEventKind {
  biteFree,
  noticed,
  practiced,
  bit,
  uncertain,
  skipped,
  exercise,
  fingerNote,
  fingerPhoto;

  bool get isCheckIn => switch (this) {
        biteFree || uncertain || skipped => true,
        _ => false,
      };

  bool get isHabitObservation => switch (this) {
        noticed || practiced || bit => true,
        _ => false,
      };
}

String habitDayKey(DateTime instant) {
  final local = instant.toLocal();
  final year = local.year.toString().padLeft(4, '0');
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

// UTC midnight represents a calendar label. Subtracting days from a local
// midnight can land on the wrong date when the offset changes at DST.
DateTime _calendarDate(String localDay) =>
    DateTime.parse('${localDay}T00:00:00Z');

extension HabitLogging on AppDatabase {
  Future<void> logHabit(
    HabitEventKind kind, {
    DateTime? now,
    String? context,
    String? finger,
    String? detail,
  }) {
    final instant = now ?? DateTime.now();
    final day = habitDayKey(instant);
    final replacementKey = switch (kind) {
      HabitEventKind.biteFree ||
      HabitEventKind.uncertain ||
      HabitEventKind.skipped =>
        'checkin:$day',
      HabitEventKind.exercise => 'exercise:$detail',
      HabitEventKind.fingerNote => 'note:$finger',
      HabitEventKind.fingerPhoto => 'photo:$finger:$detail',
      _ => null,
    };
    return recordHabitEvent(
      HabitEventsCompanion.insert(
        kind: kind.name,
        localDay: day,
        occurredAt: instant,
        context: Value(context),
        finger: Value(finger),
        detail: Value(detail),
        replacementKey: Value(replacementKey),
      ),
    );
  }
}

class HabitProgress {
  HabitProgress(Iterable<HabitEvent> records, DateTime now)
      : _today = _calendarDate(habitDayKey(now)) {
    final end = _today.add(const Duration(days: 1));
    final recent = _today.subtract(const Duration(days: 6));
    final earlier = recent.subtract(const Duration(days: 7));

    for (final record in records) {
      final kind = HabitEventKind.values.asNameMap()[record.kind];
      final day = _calendarDate(record.localDay);
      final context = record.context;
      if (kind == null) continue;
      switch (kind) {
        case HabitEventKind.biteFree:
        case HabitEventKind.uncertain:
        case HabitEventKind.skipped:
          _dailyCheckIns[day] = kind;
        case HabitEventKind.noticed:
          noticed++;
        case HabitEventKind.practiced:
          practiced++;
        case HabitEventKind.bit:
          _bitingDays.add(day);
          if (record.finger case final finger?) {
            fingerBites.update(finger, (count) => count + 1, ifAbsent: () => 1);
          }
        case HabitEventKind.exercise:
          if (record.detail case final activity?) {
            completedActivities.add(activity);
          }
        case HabitEventKind.fingerNote:
          if (record.finger case final finger?) {
            fingerNotes[finger] = record.detail ?? '';
          }
        case HabitEventKind.fingerPhoto:
          if ((record.finger, record.detail)
              case (final String finger, final String photoId)) {
            fingerPhotos.putIfAbsent(finger, () => <String>{}).add(photoId);
          }
      }

      if ((kind == HabitEventKind.practiced ||
              kind == HabitEventKind.exercise) &&
          !day.isBefore(recent) &&
          day.isBefore(end)) {
        _practiceDays.add(day);
      }
      if (!kind.isHabitObservation ||
          day.isBefore(earlier) ||
          !day.isBefore(end)) {
        continue;
      }

      final week = day.isBefore(recent) ? previousWeek : recentWeek;
      week.log(context);
    }
  }

  final DateTime _today;
  final _dailyCheckIns = <DateTime, HabitEventKind>{};
  final _bitingDays = <DateTime>{};
  final _practiceDays = <DateTime>{};
  final _confirmed = <DateTime>{};
  int noticed = 0;
  int practiced = 0;
  final completedActivities = <String>{};
  final fingerBites = <String, int>{};
  final fingerNotes = <String, String>{};
  final fingerPhotos = <String, Set<String>>{};
  final recentWeek = TriggerWindow();
  final previousWeek = TriggerWindow();

  int get weeklyPracticeDays => _practiceDays.length;
  int get checkInDays => _dailyCheckIns.values.where((kind) {
        return kind != HabitEventKind.skipped;
      }).length;

  HabitEventKind? get todayStatus => _bitingDays.contains(_today)
      ? HabitEventKind.bit
      : _dailyCheckIns[_today];

  Set<DateTime> get _confirmedDays {
    _confirmed
      ..clear()
      ..addAll(_dailyCheckIns.entries.where((entry) {
        return entry.value == HabitEventKind.biteFree &&
            !_bitingDays.contains(entry.key) &&
            !entry.key.isAfter(_today);
      }).map((entry) => entry.key));
    return _confirmed;
  }

  int get confirmedDays => _confirmedDays.length;

  int get currentStreak {
    final confirmed = _confirmedDays;
    if (todayStatus != null && !confirmed.contains(_today)) return 0;
    var day = confirmed.contains(_today)
        ? _today
        : _today.subtract(const Duration(days: 1));
    var count = 0;
    while (confirmed.contains(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get longestStreak {
    final days = _confirmedDays.toList()..sort();
    var longest = 0;
    var length = 0;
    DateTime? previous;
    for (final day in days) {
      length = previous != null && day.difference(previous).inDays == 1
          ? length + 1
          : 1;
      if (length > longest) longest = length;
      previous = day;
    }
    return longest;
  }

  int nextActivityDay(int programDays) {
    for (var day = 1; day <= programDays; day++) {
      if (!completedActivities.contains('day_$day')) return day;
    }
    return programDays + 1;
  }
}

class TriggerWindow {
  int entries = 0;
  int withContext = 0;
  final counts = <String, int>{};

  void log(String? context) {
    entries++;
    if (context == null) return;
    withContext++;
    counts.update(context, (count) => count + 1, ifAbsent: () => 1);
  }
}
