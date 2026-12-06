import 'package:flutter_ios_starter/features/program/program.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('automatic biting prioritizes learning from later awareness', () {
    final profile = ProgramProfile.fromAnswers({
      'awareness': ['after'],
      'frequency': ['automatic'],
    });
    expect(profile.focusAreas, [ProgramFocus.automatic]);
    expect(profile.reasonsFor(ProgramFocus.automatic), ['after', 'automatic']);
    expect(ProgramActivity.forDay(1, profile, 'en').practice,
        contains('Noticing later'));
  });

  test('rough-edge persona gets gentle maintenance and no diagnosis', () {
    final profile = ProgramProfile.fromAnswers({
      'triggers': ['edge'],
    });
    expect(profile.focusAreas, [ProgramFocus.texture]);
    expect(profile.suggestedAlternatives.first, 'file');
    expect(ProgramActivity.forDay(15, profile, 'en').practice,
        contains('Leave painful or damaged areas alone'));
  });

  test('boredom persona gets a comfortable hand activity by default', () {
    final profile = ProgramProfile.fromAnswers({
      'triggers': ['boredom', 'tv'],
    });
    expect(profile.focusAreas, [ProgramFocus.boredom]);
    expect(profile.reminderContexts, ['tv']);
    expect(profile.suggestedAlternatives.first, 'activity');
  });

  test('stress persona keeps its explicit preferences', () {
    final profile = ProgramProfile.fromAnswers({
      'triggers': ['stress'],
      'alternatives': ['object', 'object', 'lap'],
      'episodes': ['3'],
    });
    expect(profile.focusAreas, [ProgramFocus.stress]);
    expect(profile.suggestedAlternatives, ['object', 'lap']);
    expect(profile.weeklyEpisodeRange, (21, 21));
  });

  test('study persona gets an if-then exercise and range estimate', () {
    final profile = ProgramProfile.fromAnswers({
      'triggers': ['study', 'concentration'],
      'episodes': ['1–3'],
    });
    expect(profile.focusAreas, [ProgramFocus.concentration]);
    expect(profile.reasonsFor(ProgramFocus.concentration),
        ['study', 'concentration']);
    expect(profile.weeklyEpisodeRange, (7, 21));
    expect(ProgramActivity.forDay(10, profile, 'en').title,
        'Make an if–then plan');
  });

  test('mixed persona keeps all independently supported areas', () {
    final profile = ProgramProfile.fromAnswers({
      'awareness': ['others'],
      'triggers': ['none', 'edge', 'boredom', 'work', 'stress', 'invalid'],
      'fingers': ['left_thumb', 'left_thumb', 'right_ring', 'invalid'],
    });
    expect(profile.focusAreas, [
      ProgramFocus.automatic,
      ProgramFocus.texture,
      ProgramFocus.boredom,
      ProgramFocus.stress,
      ProgramFocus.concentration,
    ]);
    expect(profile.triggers, ['edge', 'boredom', 'work', 'stress']);
    expect(profile.trackedFingers, ['left_thumb', 'right_ring']);
  });

  test('uncertain persona has no inferred pattern or numeric estimate', () {
    final profile = ProgramProfile.fromAnswers({
      'awareness': ['varies'],
      'frequency': ['unsure'],
      'episodes': ['unknown'],
    });
    expect(profile.focusAreas, [ProgramFocus.mixed]);
    expect(profile.reasonsFor(ProgramFocus.mixed), isEmpty);
    expect(profile.weeklyEpisodeRange, isNull);
  });

  test('a short challenge can coexist with a 60-day continuation', () {
    final profile = ProgramProfile.fromAnswers({
      'goal': ['7'],
      'continuation': ['60'],
    });
    expect(profile.challengeDays, 7);
    expect(profile.durationDays, 60);
    expect(profile.photoCheckInIntervalDays, 7);
    expect(
        ProgramActivity.forDay(31, profile, 'en').title, startsWith('Adapt'));
  });

  test('long challenge sets a less frequent optional photo check-in', () {
    final profile = ProgramProfile.fromAnswers({
      'goal': ['90'],
      'episodes': ['8–4'],
    });
    expect(profile.challengeDays, 90);
    expect(profile.durationDays, 90);
    expect(profile.photoCheckInIntervalDays, 14);
    expect(profile.weeklyEpisodeRange, isNull);
  });

  test('open-ended daily estimate preserves its lower bound', () {
    final profile = ProgramProfile.fromAnswers({
      'episodes': ['10+'],
    });
    expect(profile.weeklyEpisodeRange, (70, null));
  });

  test('explicit all-finger selection expands to both hands', () {
    final profile = ProgramProfile.fromAnswers({
      'fingers': ['all'],
    });
    expect(profile.trackedFingers, hasLength(10));
    expect(profile.trackedFingers, containsAll(['left_pinky', 'right_thumb']));
  });

  test('changing a plan preserves activity ID and challenge preference', () {
    final original = ProgramProfile.fromAnswers({
      'goal': ['90'],
    });
    final updated = ProgramProfile.fromAnswers({
      'goal': ['90'],
      'continuation': ['30'],
    });
    expect(updated.challengeDays, 90);
    expect(updated.durationDays, 30);
    expect(ProgramActivity.forDay(14, original, 'en').id,
        ProgramActivity.forDay(14, updated, 'en').id);
  });

  test('all activities expose five complete locale variants and unique IDs',
      () {
    final profile = ProgramProfile.fromAnswers({});
    final days = List.generate(90, (index) => index + 1);
    for (final language in ['en-US', 'de-AT', 'es-MX', 'fr-CA', 'tr-TR']) {
      final activities = days
          .map((day) => ProgramActivity.forDay(day, profile, language))
          .toList();
      expect(activities.map((activity) => activity.id).toSet().length, 90);
      expect(activities.map((activity) => activity.title).toSet().length, 90);
      for (final activity in activities) {
        expect(activity.objective, isNotEmpty);
        expect(activity.description, isNotEmpty);
        expect(activity.practice, isNotEmpty);
        expect(activity.reflection, isNotEmpty);
        expect(activity.durationMinutes, inInclusiveRange(2, 7));
      }
    }
    expect(ProgramActivity.forDay(1, profile, 'de-AT').title,
        'Die Hände wahrnehmen');
    expect(ProgramActivity.forDay(1, profile, 'ja').title, 'Notice your hands');
    expect(() => ProgramActivity.forDay(91, profile, 'en'), throwsRangeError);
  });

  test('reference growth formula supports the published example intervals', () {
    expect(ProgramEvidence.referenceGrowthMm(0), 0);
    expect(ProgramEvidence.referenceGrowthMm(7), closeTo(0.7979, 0.0001));
    expect(ProgramEvidence.referenceGrowthMm(14), closeTo(1.5959, 0.0001));
    expect(ProgramEvidence.referenceGrowthMm(30), closeTo(3.4198, 0.0001));
    expect(ProgramEvidence.referenceGrowthMm(60), closeTo(6.8397, 0.0001));
    expect(ProgramEvidence.referenceGrowthMm(90), closeTo(10.2595, 0.0001));
    expect(() => ProgramEvidence.referenceGrowthMm(-1), throwsRangeError);
    for (final reference in ProgramEvidence.values) {
      expect(Uri.parse(reference.url).scheme, 'https');
      expect(reference.context('tr-TR'), isNot(reference.context('en')));
    }
  });
}
