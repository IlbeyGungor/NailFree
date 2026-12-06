import 'program_content.dart';

/// Uses the first language subtag so device variants such as de-AT work offline.
String programLanguage(String language) {
  final base = language.toLowerCase().split(RegExp('[-_]')).first;
  return const {'de', 'es', 'fr', 'tr'}.contains(base) ? base : 'en';
}

String _text(String language, List<String> translations) => translations[
    const ['en', 'de', 'es', 'fr', 'tr'].indexOf(programLanguage(language))];

enum ProgramFocus {
  automatic,
  stress,
  boredom,
  concentration,
  texture,
  mixed;

  String label(String language) => _text(
      language,
      switch (this) {
        automatic => [
            'Automatic movement',
            'Automatische Bewegung',
            'Movimiento automático',
            'Geste automatique',
            'Otomatik hareket'
          ],
        stress => [
            'Stressful moments',
            'Stressige Momente',
            'Momentos de estrés',
            'Moments de stress',
            'Stresli anlar'
          ],
        boredom => [
            'Boredom',
            'Langeweile',
            'Aburrimiento',
            'Ennui',
            'Sıkılma'
          ],
        concentration => [
            'Concentration',
            'Konzentration',
            'Concentración',
            'Concentration',
            'Odaklanma'
          ],
        texture => [
            'Uneven nail edges',
            'Unebene Nagelkanten',
            'Bordes irregulares',
            'Bords d’ongles irréguliers',
            'Pürüzlü tırnak kenarları'
          ],
        mixed => [
            'Explore your patterns',
            'Eigene Muster erkunden',
            'Explorar tus patrones',
            'Explorer ses habitudes',
            'Alışkanlık örüntülerini keşfet'
          ],
      });
}

class ProgramProfile {
  ProgramProfile._({
    required this.triggers,
    required this.alternatives,
    required this.trackedFingers,
    required this.challengeDays,
    required this.durationDays,
    required this.photoCheckInIntervalDays,
    required this.weeklyEpisodeRange,
    required Map<ProgramFocus, List<String>> reasons,
  }) : _reasons = Map.unmodifiable(reasons);

  factory ProgramProfile.fromAnswers(Map<String, List<String>> answers) {
    final triggers = _known(answers['triggers'], programTriggers.keys.toSet());
    final alternatives =
        _known(answers['alternatives'], programAlternatives.keys.toSet());
    final fingerIds = {
      for (final hand in ['left', 'right'])
        for (final finger in ['thumb', 'index', 'middle', 'ring', 'pinky'])
          '${hand}_$finger',
    };
    final fingerAnswers = answers['fingers'];
    final fingers = fingerAnswers?.contains('all') ?? false
        ? List<String>.unmodifiable(fingerIds)
        : _known(fingerAnswers, fingerIds);
    final awareness = answers['awareness'] ?? const [];
    final frequency = answers['frequency'] ?? const [];
    final goals = answers['goal'] ?? const [];
    final continuation = answers['continuation'] ?? const [];
    final challengeDays = switch (goals.firstOrNull) {
      '7' => 7,
      '90' => 90,
      _ => 30,
    };
    final duration = switch (continuation.firstOrNull) {
      '30' => 30,
      '60' => 60,
      '90' => 90,
      _ => challengeDays == 90 ? 90 : 30,
    };
    final automatic = [
      ...awareness.where({'after', 'others'}.contains),
      ...frequency.where({'automatic'}.contains),
    ];
    final concentration =
        triggers.where({'work', 'study', 'concentration'}.contains).toList();
    final reasons = <ProgramFocus, List<String>>{
      if (automatic.isNotEmpty)
        ProgramFocus.automatic: List.unmodifiable(automatic.toSet()),
      if (triggers.contains('edge')) ProgramFocus.texture: const ['edge'],
      if (triggers.contains('boredom')) ProgramFocus.boredom: const ['boredom'],
      if (triggers.contains('stress')) ProgramFocus.stress: const ['stress'],
      if (concentration.isNotEmpty)
        ProgramFocus.concentration: List.unmodifiable(concentration),
    };
    if (reasons.isEmpty) reasons[ProgramFocus.mixed] = const [];
    final estimates = answers['episodes'] ?? const [];
    return ProgramProfile._(
      triggers: triggers,
      alternatives: alternatives,
      trackedFingers: fingers,
      challengeDays: challengeDays,
      durationDays: duration,
      photoCheckInIntervalDays: duration == 90 ? 14 : 7,
      weeklyEpisodeRange: weeklyRange(estimates.firstOrNull),
      reasons: reasons,
    );
  }

  final List<String> triggers;
  final List<String> alternatives;
  final List<String> trackedFingers;
  final int challengeDays;
  final int durationDays;
  final int photoCheckInIntervalDays;
  final (int, int?)? weeklyEpisodeRange;
  final Map<ProgramFocus, List<String>> _reasons;

  List<ProgramFocus> get focusAreas => List.unmodifiable(_reasons.keys);

  /// Keeps explicit preferences and suggests gentle contextual choices when skipped.
  List<String> get suggestedAlternatives {
    if (alternatives.isNotEmpty) return alternatives;
    return List.unmodifiable({
      if (_reasons.containsKey(ProgramFocus.texture)) 'file',
      if (_reasons.containsKey(ProgramFocus.boredom)) 'activity',
      if (_reasons.containsKey(ProgramFocus.stress)) 'relax',
      if (triggers.contains('study') || triggers.contains('work')) 'lap',
      'relax',
    });
  }

  /// Suggested reminder contexts only. Notification consent and time are UI settings.
  List<String> get reminderContexts => List.unmodifiable(
        triggers.where({'work', 'study', 'phone', 'tv'}.contains),
      );

  List<String> reasonsFor(ProgramFocus focus) => _reasons[focus] ?? const [];

  static List<String> _known(List<String>? values, Set<String> allowed) =>
      List.unmodifiable(
          (values ?? const <String>[]).where(allowed.contains).toSet());

  /// Returns weekly lower and upper bounds. An open range has no upper bound.
  static (int, int?)? weeklyRange(String? answer) {
    if (answer == null) return null;
    final lowerBound = RegExp(r'^\s*(\d{1,4})\+\s*$').firstMatch(answer);
    if (lowerBound != null) return (int.parse(lowerBound.group(1)!) * 7, null);
    final match = RegExp(r'^\s*(\d{1,4})(?:\s*[-–—]\s*(\d{1,4}))?\s*$')
        .firstMatch(answer);
    if (match == null) return null;
    final first = int.parse(match.group(1)!);
    final second = int.tryParse(match.group(2) ?? '') ?? first;
    return second < first ? null : (first * 7, second * 7);
  }
}

class ProgramActivity {
  const ProgramActivity._({
    required this.day,
    required this.title,
    required this.objective,
    required this.description,
    required this.practice,
    required this.reflection,
    required this.durationMinutes,
  });

  factory ProgramActivity.forDay(
      int day, ProgramProfile profile, String language) {
    RangeError.checkValueInInterval(day, 1, 90, 'day');
    final languageIndex =
        const ['en', 'de', 'es', 'fr', 'tr'].indexOf(programLanguage(language));
    final offset = (day - 1) % 30;
    final phase = (day - 1) ~/ 30;
    final activity = programActivities[offset];
    final continuation = programContinuations[phase];
    final adaptation = _adaptation(day, profile, language);
    return ProgramActivity._(
      day: day,
      title:
          '${continuation.titlePrefix[languageIndex]}${activity.title[languageIndex]}',
      objective: activity.objective[languageIndex],
      description: activity.description[languageIndex],
      practice: [
        activity.practice[languageIndex],
        if (adaptation.isNotEmpty) adaptation,
        if (phase > 0) continuation.practiceByWeek[offset ~/ 7][languageIndex],
      ].join('\n\n'),
      reflection: activity.reflection[languageIndex],
      durationMinutes: activity.minutes + phase,
    );
  }

  final int day;
  String get id => 'day_$day';
  final String title;
  final String objective;
  final String description;
  final String practice;
  final String reflection;
  final int durationMinutes;

  static String _adaptation(int day, ProgramProfile profile, String language) {
    final focus = profile.focusAreas;
    if ((day - 1) % 30 < 7 && focus.contains(ProgramFocus.automatic)) {
      return _text(language, [
        'If you only noticed afterward, recall where your hands were just before. Noticing later is a valid starting point.',
        'Wenn du es erst danach bemerkt hast, erinnere dich an die Position deiner Hände kurz davor. Spätes Bemerken ist ein guter Ausgangspunkt.',
        'Si solo te diste cuenta después, recuerda dónde estaban tus manos justo antes. Notarlo tarde también es un buen comienzo.',
        'Si tu l’as remarqué après coup, rappelle-toi où étaient tes mains juste avant. S’en apercevoir plus tard est un point de départ valable.',
        'Ancak sonradan fark ettiysen hemen öncesinde ellerinin nerede olduğunu hatırla. Sonradan fark etmek de geçerli bir başlangıçtır.',
      ]);
    }
    if ((day - 1) % 30 >= 14 && focus.contains(ProgramFocus.texture)) {
      return _text(language, [
        'If a rough edge is the cue, a clean, gentle nail file may help. Leave painful or damaged areas alone.',
        'Bei einer rauen Kante kann eine saubere, feine Nagelfeile helfen. Schmerzhafte oder verletzte Stellen in Ruhe lassen.',
        'Si el desencadenante es un borde áspero, puedes usar una lima limpia y suave. Deja en paz las zonas dañadas o doloridas.',
        'Si le déclencheur est un bord rugueux, utilise éventuellement une lime propre et douce. Évite les zones douloureuses ou abîmées.',
        'Tetikleyici pürüzlü bir kenarsa temiz ve ince bir törpü yardımcı olabilir. Ağrılı ya da hasarlı bölgeye dokunma.',
      ]);
    }
    final triggers = profile.triggers;
    final alternatives = profile.suggestedAlternatives;
    if (triggers.isEmpty && alternatives.isEmpty) return '';
    final situation = triggers.isEmpty
        ? null
        : programTriggers[triggers[(day - 1) % triggers.length]];
    final response = alternatives.isEmpty
        ? null
        : programAlternatives[alternatives[(day - 1) % alternatives.length]];
    return [
      if (situation != null)
        '${_text(language, [
              'Practice context',
              'Übungssituation',
              'Contexto de práctica',
              'Contexte de pratique',
              'Pratik bağlamı'
            ])} · ${_text(language, situation)}',
      if (response != null)
        '${_text(language, [
              'Try this response',
              'Diese Reaktion ausprobieren',
              'Prueba esta respuesta',
              'Réponse à essayer',
              'Bu karşılığı dene'
            ])} · ${_text(language, response)}',
    ].join('\n');
  }
}

enum ProgramEvidence {
  prevalence(
      2022,
      'Update on Diagnosis and Management of Onychophagia and Onychotillomania',
      'https://pmc.ncbi.nlm.nih.gov/articles/PMC8953487/'),
  growth(
      2010,
      'Growth Rate of Human Fingernails and Toenails in Healthy American Young Adults',
      'https://pubmed.ncbi.nlm.nih.gov/19744178/'),
  adultHabitReversal(
      2003,
      'Evaluating the Efficacy of Habit Reversal: Comparison with a Placebo Control',
      'https://pubmed.ncbi.nlm.nih.gov/12590622/'),
  habitReversalComponents(
      2022,
      'Update on Diagnosis and Management of Onychophagia and Onychotillomania',
      'https://pmc.ncbi.nlm.nih.gov/articles/PMC8953487/'),
  implementationIntentions(
      2006,
      'Implementation Intentions and Goal Achievement: A Meta-Analysis of Effects and Processes',
      'https://doi.org/10.1016/S0065-2601(06)3938002-1');

  const ProgramEvidence(this.year, this.title, this.url);

  final int year;
  final String title;
  final String url;

  String context(String language) => _text(language, evidenceContexts[name]!);

  static double referenceGrowthMm(int days) {
    RangeError.checkNotNegative(days, 'days');
    return 3.47 * days / 30.44;
  }
}
