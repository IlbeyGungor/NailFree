import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/nailfree_logo.dart';
import '../../../l10n/app_localizations.dart';
import '../../program/program.dart';
import '../domain/quiz.dart';
import '../domain/quiz_copy.dart';
import 'hand_map.dart';

class NailFreeOnboardingScreen extends StatefulWidget {
  const NailFreeOnboardingScreen({
    required this.preferences,
    required this.onPlanReady,
    this.onBaselinePhoto,
    this.onSafety,
    this.onSettings,
    this.onEvent,
    this.previewOnly = false,
    this.educationOnly = false,
    super.key,
  });

  final SharedPreferences preferences;
  final VoidCallback onPlanReady;
  final Future<void> Function(bool camera)? onBaselinePhoto;
  final VoidCallback? onSafety;
  final VoidCallback? onSettings;
  final ValueChanged<String>? onEvent;
  final bool previewOnly;
  final bool educationOnly;

  @override
  State<NailFreeOnboardingScreen> createState() =>
      _NailFreeOnboardingScreenState();
}

class _NailFreeOnboardingScreenState extends State<NailFreeOnboardingScreen> {
  late final NailFreeQuiz quiz = NailFreeQuiz.load(widget.preferences);
  late final TextEditingController episodes = TextEditingController(
    text: quiz.estimatedDailyEpisodes == null
        ? ''
        : quiz.answers['episodes']!.first,
  );
  final scroll = ScrollController();
  static const _educationSteps = [3, 8, 13];
  var _educationIndex = 0;
  bool get _readOnly => widget.previewOnly || widget.educationOnly;

  var growthIndex = 0;
  var photoBusy = false;
  var growthInteracted = false;

  int get step {
    if (widget.educationOnly) return _educationSteps[_educationIndex];
    if (widget.previewOnly) return NailFreeQuiz.lastStep;
    final visible = quiz.visibleSteps;
    if (visible.contains(quiz.step)) return quiz.step;
    return visible.firstWhere((id) => id > quiz.step,
        orElse: () => visible.last);
  }

  String get language => Localizations.localeOf(context).languageCode;
  String t(String key, [String argument = '']) =>
      quizText(context, key, argument);

  @override
  void initState() {
    super.initState();
    if (!widget.previewOnly && step == 0) {
      widget.onEvent?.call('onboarding_started');
    }
    if (!widget.educationOnly) _recordView();
  }

  @override
  void dispose() {
    episodes.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _recordView() {
    widget.onEvent?.call('onboarding_step_viewed');
    switch (step) {
      case 3 || 10 || 13:
        widget.onEvent?.call('evidence_card_viewed');
      case 18:
        widget.onEvent?.call('personalized_result_viewed');
    }
  }

  Future<void> _navigate(int direction, {bool skip = false}) async {
    if (widget.educationOnly) {
      if (_educationIndex == _educationSteps.length - 1) {
        Navigator.of(context).pop();
      } else {
        setState(() => _educationIndex++);
        if (scroll.hasClients) scroll.jumpTo(0);
      }
      return;
    }
    if (direction > 0) {
      widget.onEvent?.call('onboarding_step_completed');
      if (step == 6 && (quiz.answers['fingers']?.isNotEmpty ?? false)) {
        widget.onEvent?.call('hand_map_completed');
      }
    }
    if (step == NailFreeQuiz.lastStep && direction > 0) {
      widget.onEvent?.call('plan_preview_completed');
      widget.onPlanReady();
      return;
    }
    if (widget.previewOnly || step == 0 && direction < 0) return;
    final currentStep = step;
    FocusScope.of(context).unfocus();
    setState(() {
      if (skip) {
        final field = quizQuestions[step]?.field ??
            switch (step) {
              6 => 'fingers',
              9 => 'episodes',
              _ => null,
            };
        quiz.answers.remove(field);
        if (field == 'attempts') quiz.answers.remove('helped');
        if (currentStep == 9) episodes.clear();
      }
      final visible = quiz.visibleSteps;
      quiz.step = visible[visible.indexOf(currentStep) + direction];
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    _recordView();
    await quiz.save(widget.preferences);
  }

  void _select(String key, String id, {bool multiple = false}) {
    setState(() {
      final current = quiz.answers[key];
      final exclusive = (key == 'triggers' && id == 'none') ||
          (key == 'attempts' && id == 'nothing') ||
          (key == 'fingers' && ['all', 'varies', 'unsure'].contains(id));
      if (exclusive) {
        quiz.select(key, id);
        if (key == 'attempts') quiz.answers.remove('helped');
        return;
      }
      if (multiple) {
        current?.removeWhere((value) {
          if (key == 'triggers') return value == 'none';
          if (key == 'attempts') return value == 'nothing';
          if (key == 'fingers') {
            return ['all', 'varies', 'unsure'].contains(value);
          }
          return false;
        });
      }
      quiz.select(key, id, multiple: multiple);
      if (key == 'attempts' && !quiz.answers[key]!.contains(id)) {
        quiz.answers['helped']?.remove(id);
      }
    });
    unawaited(quiz.save(widget.preferences));
  }

  Future<void> _baseline(bool camera) async {
    final importPhoto = widget.onBaselinePhoto;
    if (importPhoto == null || photoBusy) return;
    setState(() => photoBusy = true);
    try {
      await importPhoto(camera);
    } on PlatformException {
      if (mounted) {
        await showCupertinoDialog<void>(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            content: Text(t('photoError')),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context),
                child: Text(t('ok')),
              ),
            ],
          ),
        );
      }
    } finally {
      if (mounted) setState(() => photoBusy = false);
    }
  }

  Future<void> _safety() async {
    final callback = widget.onSafety;
    if (callback != null) {
      callback();
      return;
    }
    await showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(t('safety')),
        content: Text(t('safetyBody')),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context),
            child: Text(t('ok')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = quizQuestions[step];
    final accent = CupertinoTheme.of(context).primaryColor;
    final canSkip =
        !_readOnly && (question != null || {6, 9, 15, 16}.contains(step));
    final number = NumberFormat.decimalPattern(language);
    final visible = quiz.visibleSteps;
    final position = visible.indexOf(step) + 1;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: _readOnly
            ? const Align(
                alignment: AlignmentDirectional.centerStart,
                child: NailFreeLogo.wordmark(),
              )
            : null,
        leading: step > 0 && !_readOnly
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _navigate(-1),
                    child: Semantics(
                      label: t('back'),
                      child: const Icon(CupertinoIcons.chevron_back),
                    ),
                  ),
                  const NailFreeLogo.wordmark(),
                ],
              )
            : _readOnly
                ? null
                : const NailFreeLogo.wordmark(),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: widget.onSettings ?? _safety,
          child: Semantics(
            label: widget.onSettings == null ? t('safety') : t('settings'),
            child: Icon(widget.onSettings == null
                ? CupertinoIcons.info_circle
                : CupertinoIcons.gear_alt),
          ),
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_readOnly)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          quizText(
                            context,
                            'step',
                            number.format(position),
                            number.format(visible.length),
                          ),
                          style: TextStyle(color: accent, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: SizedBox(
                            height: 5,
                            child: ColoredBox(
                              color: CupertinoDynamicColor.resolve(
                                CupertinoColors.systemFill,
                                context,
                              ),
                              child: FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: position / visible.length,
                                child: ColoredBox(color: accent),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: ListView(
                    controller: scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                    children: [
                      if (step == 0)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 24),
                          child: _CoverArt(),
                        ),
                      Semantics(
                        header: true,
                        child: Text(
                          t('title$step'),
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -1,
                            height: 1.08,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (question != null)
                        ..._question(question)
                      else
                        ..._content(number),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CupertinoButton.filled(
                        onPressed: photoBusy ? null : () => _navigate(1),
                        child: Text(widget.educationOnly &&
                                _educationIndex == _educationSteps.length - 1
                            ? AppLocalizations.of(context).closeAction
                            : t(step == NailFreeQuiz.lastStep
                                ? 'unlock'
                                : 'next')),
                      ),
                      if (canSkip)
                        CupertinoButton(
                          onPressed:
                              photoBusy ? null : () => _navigate(1, skip: true),
                          child: Text(t('skip')),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _question(QuizQuestion question) => [
        Text(t(question.multiple ? 'selectMany' : 'selectOne')),
        const SizedBox(height: 14),
        for (final option in question.options)
          _option(
            t(quizOptionKey(question.field, option)),
            quiz.answers[question.field]?.contains(option) ?? false,
            () => _select(question.field, option, multiple: question.multiple),
          ),
        if (step == 11 &&
            (quiz.answers['attempts'] ?? [])
                .any((answer) => answer != 'nothing')) ...[
          const SizedBox(height: 12),
          Text(t('helped')),
          const SizedBox(height: 8),
          for (final option
              in quiz.answers['attempts']!.where((id) => id != 'nothing'))
            _option(
              t(option),
              quiz.answers['helped']?.contains(option) ?? false,
              () => _select('helped', option, multiple: true),
            ),
        ],
        if (step == 12)
          CupertinoButton(onPressed: _safety, child: Text(t('safety'))),
        if (step == 17) Text(t('adjust')),
      ];

  List<Widget> _content(NumberFormat number) {
    final profile = ProgramProfile.fromAnswers(quiz.answers);
    switch (step) {
      case 0:
        return [
          Text(t('tagline'),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Text(t('intro')),
        ];
      case 3:
        return [
          _EvidenceCard(
            value: '20–30%',
            description: ProgramEvidence.prevalence.context(language),
            sourceTitle: ProgramEvidence.prevalence.title,
            sourceYear: ProgramEvidence.prevalence.year,
            sourceUrl: ProgramEvidence.prevalence.url,
            graphic: const _PrevalenceDots(),
          ),
        ];
      case 6:
        final selected = (quiz.answers['fingers'] ?? []).toSet();
        return [
          Text(t('hands')),
          const SizedBox(height: 12),
          HandMap(
            selected: selected,
            onToggle: (id) {
              if (selected.contains('all')) {
                quiz.answers['fingers'] = HandMap.fingerIds.toList();
              } else if (selected.contains('varies') ||
                  selected.contains('unsure')) {
                quiz.answers.remove('fingers');
              }
              _select('fingers', id, multiple: true);
            },
          ),
          for (final id in ['all', 'varies', 'unsure'])
            _option(t(id), selected.contains(id), () => _select('fingers', id)),
        ];
      case 8:
        return [
          const _HabitLoop(key: ValueKey('habitLoop')),
          const SizedBox(height: 12),
          Text(t('loop')),
        ];
      case 9:
        return _episodeQuestion();
      case 10:
        return [
          _EvidenceCard(
            value: _weeklyEstimate(number),
            label: t('weekLabel'),
            description: t('weekBody'),
          ),
        ];
      case 13:
        final days = nailGrowthDays[growthIndex];
        final growth = ProgramEvidence.referenceGrowthMm(days);
        return [
          _EvidenceCard(
            value: '${NumberFormat('0.00', language).format(growth)} mm',
            label: t('growthLabel'),
            description: ProgramEvidence.growth.context(language),
            sourceTitle: ProgramEvidence.growth.title,
            sourceYear: ProgramEvidence.growth.year,
            sourceUrl: ProgramEvidence.growth.url,
            graphic: _NailIllustration(progress: growth / 11),
          ),
          const SizedBox(height: 16),
          Center(
            child:
                Text(days == 0 ? t('today') : t('days', number.format(days))),
          ),
          Semantics(
            slider: true,
            label: t('growthLabel'),
            value: days == 0 ? t('today') : t('days', number.format(days)),
            child: CupertinoSlider(
              value: growthIndex.toDouble(),
              max: (nailGrowthDays.length - 1).toDouble(),
              divisions: nailGrowthDays.length - 1,
              onChanged: (value) {
                if (!growthInteracted) {
                  growthInteracted = true;
                  widget.onEvent?.call('growth_visualization_interacted');
                }
                setState(() => growthIndex = value.round());
              },
            ),
          ),
        ];
      case 15:
        return [
          _SosPreview(
            key: const ValueKey('sosPreview'),
            language: language,
            alternatives: quiz.answers['alternatives'] ?? [],
            onComplete: () =>
                widget.onEvent?.call('urge_sos_preview_completed'),
          ),
        ];
      case 16:
        return [
          const _CoverArt(icon: CupertinoIcons.camera),
          const SizedBox(height: 16),
          Text(t('photo')),
          if (widget.onBaselinePhoto != null) ...[
            CupertinoButton(
              onPressed: photoBusy ? null : () => _baseline(true),
              child: Text(t('camera')),
            ),
            CupertinoButton(
              onPressed: photoBusy ? null : () => _baseline(false),
              child: Text(t('picker')),
            ),
          ],
          if (photoBusy) const Center(child: CupertinoActivityIndicator()),
        ];
      case 18:
        return [
          Text(t('profile')),
          const SizedBox(height: 12),
          if (profile.focusAreas
              .every((focus) => profile.reasonsFor(focus).isEmpty))
            Text(t('explore')),
          for (final focus in profile.focusAreas)
            _InfoPanel(
              title: focus.label(language),
              body: profile.reasonsFor(focus).map(_reason).join(' · '),
            ),
        ];
      case 19:
        return [
          for (var week = 1; week <= 4; week++)
            _InfoPanel(title: t('week$week')),
          Text(t('extend')),
        ];
      case 20:
        final activity = ProgramActivity.forDay(1, profile, language);
        final activityCard = _InfoPanel(
          title: activity.title,
          body: [
            t(
              'durationMinutes',
              number.format(activity.durationMinutes),
            ),
            activity.objective,
            activity.description,
            activity.practice,
            activity.reflection,
          ].join('\n\n'),
        );
        return [
          if (NailFreeQuiz.activityFirst) activityCard,
          if (profile.triggers.isNotEmpty)
            _InfoPanel(
              title: t('yourTriggers'),
              body: profile.triggers.map((id) => t(id)).join(' · '),
            ),
          _InfoPanel(
            title: t('yourAlternatives'),
            body: profile.suggestedAlternatives.map((id) => t(id)).join(' · '),
          ),
          _InfoPanel(
            title: t(
              'challenge',
              number.format(profile.challengeDays),
            ),
            body: t(
              'photoSchedule',
              number.format(profile.photoCheckInIntervalDays),
            ),
          ),
          if (!NailFreeQuiz.activityFirst) activityCard,
        ];
      default:
        return [];
    }
  }

  List<Widget> _episodeQuestion() {
    final answer = quiz.answers['episodes']?.firstOrNull;
    return [
      Text(t('episode')),
      const SizedBox(height: 12),
      for (final range in ['0', '1–3', '4–6', '7–9', '10+', 'unknown'])
        _option(
          switch (range) {
            'unknown' => t('unsure'),
            '10+' => t('range4'),
            _ => range,
          },
          answer == range,
          () {
            episodes.clear();
            _select('episodes', range);
          },
        ),
      CupertinoTextField(
        controller: episodes,
        placeholder: t('exact'),
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(4),
        ],
        padding: const EdgeInsets.all(14),
        onChanged: (value) {
          if (value.isEmpty) {
            setState(() => quiz.answers.remove('episodes'));
            unawaited(quiz.save(widget.preferences));
          } else {
            _select('episodes', value);
          }
        },
      ),
    ];
  }

  String _weeklyEstimate(NumberFormat number) {
    final range = quiz.weeklyEpisodeRange;
    if (range == null) return '';
    final (first, last) = range;
    final start = number.format(first);
    if (last == null) return '$start+';
    return first == last ? start : '$start–${number.format(last)}';
  }

  String _reason(String id) {
    for (final field in ['awareness', 'frequency', 'triggers']) {
      if (quiz.answers[field]?.contains(id) ?? false) {
        return t(quizOptionKey(field, id));
      }
    }
    return t(id);
  }

  Widget _option(String label, bool active, VoidCallback onTap) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Semantics(
        selected: active,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color:
                  active ? accent.withValues(alpha: 0.14) : _surface(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? accent : CupertinoColors.transparent,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  active
                      ? CupertinoIcons.check_mark_circled_solid
                      : CupertinoIcons.circle,
                  color: accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(label,
                      style: TextStyle(
                        color: CupertinoDynamicColor.resolve(
                            CupertinoColors.label, context),
                      )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Color _surface(BuildContext context) => CupertinoDynamicColor.resolve(
      const CupertinoDynamicColor.withBrightness(
        color: Color(0xfff5e7e1),
        darkColor: Color(0xff211916),
      ),
      context,
    );

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({required this.title, this.body});

  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: _surface(context),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (body != null && body!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(body!, style: const TextStyle(height: 1.4)),
            ],
          ],
        ),
      );
}

class _EvidenceCard extends StatefulWidget {
  const _EvidenceCard({
    required this.value,
    required this.description,
    this.label,
    this.sourceTitle,
    this.sourceYear,
    this.sourceUrl,
    this.graphic,
  });

  final String value;
  final String description;
  final String? label;
  final String? sourceTitle;
  final int? sourceYear;
  final String? sourceUrl;
  final Widget? graphic;

  @override
  State<_EvidenceCard> createState() => _EvidenceCardState();
}

class _EvidenceCardState extends State<_EvidenceCard> {
  var expanded = false;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.graphic case final graphic?) graphic,
          Text(
            widget.value,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 45,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (widget.label case final label?)
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(widget.description, style: const TextStyle(height: 1.4)),
          if (widget.sourceUrl case final url?) ...[
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => setState(() => expanded = !expanded),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(child: Text(quizText(context, 'source'))),
                  const SizedBox(width: 6),
                  Icon(
                      expanded
                          ? CupertinoIcons.chevron_up
                          : CupertinoIcons.chevron_down,
                      size: 14),
                ],
              ),
            ),
            if (expanded)
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => launchUrl(Uri.parse(url),
                    mode: LaunchMode.externalApplication),
                child: Text(
                  '${widget.sourceTitle} (${widget.sourceYear})',
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _PrevalenceDots extends StatelessWidget {
  const _PrevalenceDots();

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var index = 0; index < 10; index++)
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: index < 2 ? 1 : 0.13),
                  border: index == 2 ? Border.all(color: accent) : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({this.icon});

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: _surface(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: icon == null
            ? const NailFreeLogo.mark(height: 106)
            : DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Icon(icon, size: 44, color: accent),
                ),
              ),
      ),
    );
  }
}

class _NailIllustration extends StatelessWidget {
  const _NailIllustration({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final accent = CupertinoTheme.of(context).primaryColor;
    return SizedBox(
      height: 116,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          width: 66,
          height: 64 + progress * 45,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.20),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(28),
              bottom: Radius.circular(14),
            ),
            border: Border.all(color: accent, width: 2),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              height: 8 + progress * 19,
              margin: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.4),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(21)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HabitLoop extends StatefulWidget {
  const _HabitLoop({super.key});

  @override
  State<_HabitLoop> createState() => _HabitLoopState();
}

class _HabitLoopState extends State<_HabitLoop> {
  Timer? timer;
  var index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    timer?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) {
      timer = Timer.periodic(const Duration(seconds: 2), (_) {
        setState(() => index = (index + 1) % 3);
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (itemIndex, item) in ['trigger', 'urge', 'bite'].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: itemIndex == index
                      ? CupertinoTheme.of(context)
                          .primaryColor
                          .withValues(alpha: 0.20)
                      : _surface(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(quizText(context, item)),
              ),
            ),
        ],
      );
}

class _SosPreview extends StatefulWidget {
  const _SosPreview({
    required this.language,
    required this.alternatives,
    required this.onComplete,
    super.key,
  });

  final String language;
  final List<String> alternatives;
  final VoidCallback onComplete;

  @override
  State<_SosPreview> createState() => _SosPreviewState();
}

class _SosPreviewState extends State<_SosPreview> {
  Timer? timer;
  final stopwatch = Stopwatch();
  var remaining = 30;
  var haptics = false;
  var complete = false;
  String? choice;

  String t(String key) => quizText(context, key);

  void start() {
    setState(() {
      remaining = 30;
      complete = false;
    });
    stopwatch
      ..reset()
      ..start();
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final seconds = (30 - stopwatch.elapsed.inSeconds).clamp(0, 30);
      if (seconds == remaining) return;
      setState(() {
        remaining = seconds;
        complete = seconds == 0;
      });
      if (seconds == 0) {
        stop();
        if (haptics) unawaited(HapticFeedback.lightImpact());
        widget.onComplete();
      }
    });
  }

  void stop() {
    timer?.cancel();
    timer = null;
    stopwatch.stop();
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final alternatives = widget.alternatives.isEmpty
        ? const ['lap', 'relax', 'object']
        : widget.alternatives;
    final activeChoice = choice ?? alternatives.first;
    final number = NumberFormat('00', widget.language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t('sosIntro')),
        const SizedBox(height: 10),
        Text(t('sosPractice')),
        const SizedBox(height: 10),
        for (final alternative in alternatives)
          Semantics(
            selected: alternative == activeChoice,
            child: CupertinoButton(
              padding: const EdgeInsets.symmetric(vertical: 10),
              onPressed: timer == null
                  ? () => setState(() => choice = alternative)
                  : null,
              child: Row(
                children: [
                  Icon(alternative == activeChoice
                      ? CupertinoIcons.check_mark_circled_solid
                      : CupertinoIcons.circle),
                  const SizedBox(width: 8),
                  Flexible(child: Text(t(alternative))),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(child: Text(t('haptics'))),
            CupertinoSwitch(
              value: haptics,
              onChanged: (value) => setState(() => haptics = value),
            ),
          ],
        ),
        Text(
          '${number.format(0)}:${number.format(remaining)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 38,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        CupertinoButton.filled(
          onPressed: timer == null ? start : () => setState(stop),
          child: Text(t(timer == null ? 'practice' : 'stopPractice')),
        ),
        if (complete)
          Semantics(liveRegion: true, child: Text(t('donePractice'))),
      ],
    );
  }
}
