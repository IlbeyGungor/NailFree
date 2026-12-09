import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../program/program.dart';

class NailFreeQuiz {
  NailFreeQuiz({this.step = 0, Map<String, List<String>>? answers})
      : answers = answers ?? {};

  static const storageKey = 'nailfree.quiz.v1';
  static const lastStep = 20;
  static const shortened =
      bool.fromEnvironment('NAILFREE_QUIZ_SHORT', defaultValue: true);
  static const growthFirst = bool.fromEnvironment('NAILFREE_QUIZ_GROWTH_FIRST');
  static const latePhoto = bool.fromEnvironment('NAILFREE_QUIZ_LATE_PHOTO');
  static const earlySos = bool.fromEnvironment('NAILFREE_QUIZ_EARLY_SOS');
  static const activityFirst =
      bool.fromEnvironment('NAILFREE_PLAN_ACTIVITY_FIRST');

  static List<int> get shortSteps => [
        0,
        1,
        4,
        5,
        6,
        7,
        if (earlySos) 15,
        12,
        14,
        if (!earlySos) 15,
        17,
        20,
      ];

  List<int> get visibleSteps => shortened ? shortSteps : legacySteps;

  List<int> get legacySteps => [
        for (var index = 0; index <= lastStep; index++)
          if (!(latePhoto && index == 16) &&
              !(index == 10 && weeklyEpisodeRange == null))
            switch (index) {
              3 when growthFirst => 13,
              13 when growthFirst => 3,
              8 when earlySos => 15,
              15 when earlySos => 8,
              _ => index,
            },
      ];

  (int, int?)? get weeklyEpisodeRange =>
      ProgramProfile.weeklyRange(answers['episodes']?.firstOrNull);

  int step;
  final Map<String, List<String>> answers;

  static NailFreeQuiz load(SharedPreferences preferences) {
    final stored = preferences.getString(storageKey);
    if (stored == null) return NailFreeQuiz();
    try {
      final state = jsonDecode(stored);
      if (state is! Map<String, Object?>) return NailFreeQuiz();
      final step = state['step'];
      final values = state['answers'];
      return NailFreeQuiz(
        step: step is int ? step.clamp(0, lastStep) : 0,
        answers: {
          if (values is Map<String, Object?>)
            for (final entry in values.entries)
              if (entry.value case final List<Object?> items)
                entry.key: items.whereType<String>().toList(),
        },
      );
    } on FormatException {
      return NailFreeQuiz();
    }
  }

  Future<void> save(SharedPreferences preferences) async {
    await preferences.setString(
      storageKey,
      jsonEncode({'step': step, 'answers': answers}),
    );
  }

  double? get estimatedDailyEpisodes {
    final answer = answers['episodes']?.firstOrNull;
    final value = double.tryParse(answer ?? '');
    if (value != null && value.isFinite && value >= 0) return value;
    return null;
  }

  void select(String field, String id, {bool multiple = false}) {
    final choices = answers.putIfAbsent(field, () => []);
    if (!multiple) {
      choices
        ..clear()
        ..add(id);
    } else if (!choices.remove(id)) {
      choices.add(id);
    }
  }
}

class QuizQuestion {
  const QuizQuestion(this.field, this.options, {this.multiple = false});

  final String field;
  final List<String> options;
  final bool multiple;
}

const quizQuestions = <int, QuizQuestion>{
  1: QuizQuestion('motivation', [
    'health',
    'confidence',
    'control',
    'comfort',
    'grow',
    'automatic',
    'other',
  ]),
  2: QuizQuestion('duration', [
    'under6',
    'month6',
    'year1',
    'year3',
    'year5',
    'over10',
    'unsure',
  ]),
  4: QuizQuestion('frequency', [
    'under_week',
    'weekly',
    'daily',
    'multi',
    'automatic',
    'unsure',
  ]),
  5: QuizQuestion(
      'awareness', ['before', 'during', 'after', 'others', 'varies']),
  7: QuizQuestion(
      'triggers',
      [
        'work',
        'study',
        'tv',
        'phone',
        'stress',
        'boredom',
        'concentration',
        'edge',
        'none',
      ],
      multiple: true),
  11: QuizQuestion(
      'attempts',
      [
        'polish',
        'trim',
        'manicure',
        'fidget',
        'tracking',
        'willpower',
        'support',
        'professional',
        'nothing',
      ],
      multiple: true),
  12: QuizQuestion('impact', [
    'appearance',
    'automatic',
    'urges',
    'comfort',
    'confidence',
    'setbacks',
  ]),
  14: QuizQuestion(
      'alternatives',
      [
        'object',
        'lap',
        'fist',
        'relax',
        'file',
        'activity',
      ],
      multiple: true),
  17: QuizQuestion('goal', ['urges', 'reduce', '7', '30', '90', 'stop']),
};

String quizOptionKey(String field, String id) {
  final specific = switch ((field, id)) {
    ('awareness', _) || ('goal', _) || ('frequency', 'automatic') => true,
    _ => false,
  };
  return specific ? '${field}_$id' : id;
}

const nailGrowthDays = [0, 7, 14, 30, 60, 90];
