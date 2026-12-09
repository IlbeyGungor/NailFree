import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/nailfree_logo.dart';
import '../../core/database/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../growth/milestone_share.dart';
import '../onboarding/domain/quiz.dart';
import '../program/program.dart';
import 'journey_log.dart';
import 'journey_progress.dart';
import 'journey_sos.dart';
import 'journey_toolkit.dart';
import 'journey_ui.dart';

class JourneyDashboard extends ConsumerStatefulWidget {
  const JourneyDashboard({
    required this.preferences,
    required this.onPhotos,
    required this.onSettings,
    this.onAttachPhoto,
    this.onEvent,
    this.onCalmMilestone,
    this.openSos = false,
    this.onOpenSosConsumed,
    super.key,
  });

  final SharedPreferences preferences;
  final VoidCallback onPhotos;
  final VoidCallback onSettings;
  final Future<String?> Function(String finger)? onAttachPhoto;
  final ValueChanged<String>? onEvent;
  final VoidCallback? onCalmMilestone;
  final bool openSos;
  final VoidCallback? onOpenSosConsumed;

  @override
  ConsumerState<JourneyDashboard> createState() => _JourneyDashboardState();
}

enum _Tab { today, progress, toolkit }

class _JourneyDashboardState extends ConsumerState<JourneyDashboard>
    with WidgetsBindingObserver {
  late final AppDatabase _database;
  late Stream<List<HabitEvent>> _records;
  Timer? _dateTimer;
  String? _context;
  String? _statusMessage;
  String? _day;
  bool _saving = false;
  bool _sosOpen = false;
  _Tab _tab = _Tab.today;

  SharedPreferences get _preferences => widget.preferences;

  @override
  void initState() {
    super.initState();
    _database = ref.read(appDatabaseProvider);
    _records = _database.watchHabitEvents();
    _day = habitDayKey(DateTime.now());
    _dateTimer = Timer.periodic(const Duration(minutes: 1), (_) => _checkDay());
    WidgetsBinding.instance.addObserver(this);
    if (widget.openSos) _scheduleSos();
  }

  @override
  void didUpdateWidget(JourneyDashboard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.openSos && !oldWidget.openSos) _scheduleSos();
  }

  void _scheduleSos() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.openSos) return;
      widget.onOpenSosConsumed?.call();
      unawaited(_openSos(_profile()));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkDay();
  }

  void _checkDay() {
    final day = habitDayKey(DateTime.now());
    if (_day != day && mounted) {
      setState(() {
        _day = day;
        _statusMessage = null;
      });
    }
  }

  final _tabScroll = {
    for (final tab in _Tab.values) tab: ScrollController(),
  };

  @override
  void dispose() {
    for (final controller in _tabScroll.values) {
      controller.dispose();
    }
    _dateTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  ProgramProfile _profile() {
    final answers = {
      ...NailFreeQuiz.load(_preferences).answers,
      if (_preferences.getString(journeyGoalKey) case final goal?)
        'goal': [goal],
      if (_preferences.getInt(journeyContinuationKey) case final days?)
        'continuation': [days.toString()],
    };
    return ProgramProfile.fromAnswers(answers);
  }

  Future<void> _openSos(ProgramProfile profile) async {
    if (_sosOpen) return;
    _sosOpen = true;
    try {
      await Navigator.of(context).push<void>(
        CupertinoPageRoute(
          builder: (_) => JourneySosScreen(
            database: _database,
            favorites:
                _preferences.getStringList(journeyFavoritesKey) ?? const [],
            programChoices: profile.suggestedAlternatives,
            onEvent: widget.onEvent,
          ),
        ),
      );
    } finally {
      _sosOpen = false;
    }
  }

  Future<void> _log(HabitEventKind kind) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _statusMessage = null;
    });
    try {
      await _database.logHabit(
        kind,
        context: kind.isHabitObservation ? _context : null,
      );
      if (kind == HabitEventKind.practiced) {
        widget.onEvent?.call('first_alternative_response_practiced');
      }
      if (!mounted) return;
      setState(() {
        _context = null;
        _statusMessage = kind == HabitEventKind.bit
            ? l10n.journeySetback
            : l10n.journeySaved;
      });
    } catch (_) {
      if (mounted) setState(() => _statusMessage = l10n.journeyTryAgain);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _viewActivity(ProgramActivity activity,
      {required bool calm}) async {
    final didComplete = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(
        builder: (_) => _ActivityScreen(
          activity: activity,
          database: _database,
        ),
      ),
    );
    if (!mounted || didComplete != true) return;
    widget.onEvent?.call('first_daily_activity_completed');
    if (calm && activity.day >= 3) widget.onCalmMilestone?.call();
  }

  Future<void> _continue(int days) async {
    final l10n = AppLocalizations.of(context);
    try {
      final saved = await _preferences.setInt(journeyContinuationKey, days);
      if (!mounted) return;
      setState(() => _statusMessage = saved ? null : l10n.journeyTryAgain);
    } catch (_) {
      if (mounted) setState(() => _statusMessage = l10n.journeyTryAgain);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = _profile();

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        leading: const NailFreeLogo.wordmark(),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: widget.onSettings,
          child: Semantics(
            label: l10n.journeySettings,
            child: const Icon(CupertinoIcons.gear_alt, size: 23),
          ),
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: SafeArea(
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: StreamBuilder<List<HabitEvent>>(
                    stream: _records,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return CupertinoButton(
                          onPressed: () => setState(() {
                            _records = _database.watchHabitEvents();
                          }),
                          child: Text(l10n.journeyRetry),
                        );
                      }

                      final progress = snapshot.hasData
                          ? HabitProgress(snapshot.requireData, DateTime.now())
                          : null;
                      return IndexedStack(
                        index: _tab.index,
                        children: [
                          for (final tab in _Tab.values)
                            CupertinoScrollbar(
                              controller: _tabScroll[tab],
                              child: ListView(
                                controller: _tabScroll[tab],
                                key: PageStorageKey(tab),
                                primary: false,
                                padding:
                                    const EdgeInsets.fromLTRB(19, 16, 19, 26),
                                children: [
                                  _SosButton(
                                      onPressed: () => _openSos(profile)),
                                  const SizedBox(height: 20),
                                  if (progress == null)
                                    const Center(
                                        child: CupertinoActivityIndicator())
                                  else
                                    ...switch (tab) {
                                      _Tab.today =>
                                        _today(l10n, profile, progress),
                                      _Tab.progress => [
                                          JourneyProgressSections(
                                              progress: progress),
                                          if (canShareMilestone(progress))
                                            CupertinoButton(
                                              onPressed: () async {
                                                final shared =
                                                    await showMilestoneShare(
                                                  context,
                                                  progress,
                                                );
                                                if (shared && mounted) {
                                                  widget.onEvent?.call(
                                                      'milestone_shared');
                                                }
                                              },
                                              child: Text(l10n.milestoneShare),
                                            ),
                                        ],
                                      _Tab.toolkit => [
                                          JourneyToolkitSections(
                                            database: _database,
                                            preferences: _preferences,
                                            programGoal: _preferences.getString(
                                                    journeyGoalKey) ??
                                                NailFreeQuiz.load(_preferences)
                                                    .answers['goal']
                                                    ?.firstOrNull ??
                                                'urges',
                                            initialFingers:
                                                NailFreeQuiz.load(_preferences)
                                                        .answers['fingers'] ??
                                                    const [],
                                            progress: progress,
                                            onPhotos: widget.onPhotos,
                                            onAttachPhoto: widget.onAttachPhoto,
                                            onGoalSaved: () => setState(() {}),
                                          ),
                                        ],
                                    },
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          CupertinoTabBar(
            currentIndex: _tab.index,
            onTap: (index) => setState(() => _tab = _Tab.values[index]),
            items: [
              BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.today),
                  label: l10n.journeyDashboard),
              BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.chart_bar),
                  label: l10n.journeyProgress),
              BottomNavigationBarItem(
                  icon: const Icon(CupertinoIcons.square_grid_2x2),
                  label: l10n.journeyTools),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _today(
    AppLocalizations l10n,
    ProgramProfile profile,
    HabitProgress progress,
  ) {
    final total = profile.durationDays;
    final day = progress.nextActivityDay(total);
    final language = Localizations.localeOf(context).toLanguageTag();
    final activity =
        day <= total ? ProgramActivity.forDay(day, profile, language) : null;
    final done = (day - 1).clamp(0, total).toInt();
    return [
      Semantics(
        header: true,
        child: Text(l10n.journeyTitle,
            style: journeyTitleStyle(context, size: 31)),
      ),
      const SizedBox(height: 4),
      Text(l10n.journeySubtitle, style: journeyBodyStyle(context)),
      const SizedBox(height: 15),
      JourneyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Semantics(
                  label: l10n.journeyRatio(done, total),
                  excludeSemantics: true,
                  child: JourneyRing(
                    value: done / total,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('$done',
                            style: journeyTitleStyle(context, size: 26)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity == null
                            ? l10n.journeyAllDone
                            : l10n.journeyDayProgress(day, total),
                        style: journeyTitleStyle(context, size: 19),
                      ),
                      if (activity != null) ...[
                        const SizedBox(height: 4),
                        Text(activity.title, style: journeyBodyStyle(context)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (activity != null) ...[
              const SizedBox(height: 13),
              CupertinoButton.filled(
                onPressed: () => _viewActivity(
                  activity,
                  calm: progress.todayStatus != HabitEventKind.bit,
                ),
                child: Text(l10n.journeyViewActivity),
              ),
            ],
            if (activity == null && total < 90) ...[
              const SizedBox(height: 12),
              Text(l10n.journeyContinue, style: journeyBodyStyle(context)),
              if (total < 60)
                CupertinoButton(
                  onPressed: () => _continue(60),
                  child: Text(l10n.journeyMoreDays(60)),
                ),
              CupertinoButton(
                onPressed: () => _continue(90),
                child: Text(l10n.journeyMoreDays(90)),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      JourneyTile(
        label: l10n.journeyPhotos,
        subtitle: l10n.journeyPhotoSchedule(profile.photoCheckInIntervalDays),
        icon: CupertinoIcons.camera,
        onPressed: widget.onPhotos,
      ),
      const SizedBox(height: 23),
      _checkIn(l10n, progress),
      const SizedBox(height: 23),
      JourneySection(
        title: l10n.journeyChallenge,
        subtitle: l10n.journeyChallengeHint,
        children: [
          JourneyCard(
            child: Text(
              '${l10n.journeyDays(progress.weeklyPracticeDays)} · ${l10n.journeyGoalDays(profile.challengeDays == 7 ? 3 : 4)}',
              style: journeyTitleStyle(context, size: 22),
            ),
          ),
        ],
      ),
    ];
  }

  Widget _checkIn(AppLocalizations l10n, HabitProgress progress) {
    final todayStatus = progress.todayStatus;
    final currentStatus = switch (todayStatus) {
      HabitEventKind.biteFree => l10n.journeyBiteFree,
      HabitEventKind.bit => l10n.journeyBit,
      HabitEventKind.uncertain => l10n.journeyUncertain,
      HabitEventKind.skipped => l10n.journeySkipToday,
      _ => l10n.journeyMissing,
    };
    return JourneySection(
      title: l10n.journeyCheckIn,
      children: [
        Text(l10n.journeyDailyStatus, style: journeyBodyStyle(context)),
        const SizedBox(height: 3),
        Text(currentStatus, style: journeyTitleStyle(context, size: 17)),
        const SizedBox(height: 10),
        JourneyTile(
          label: '${l10n.journeyContext} · ${l10n.journeyOptional}',
          subtitle: l10n.labelForContext(_context),
          icon: CupertinoIcons.location,
          onPressed: _saving
              ? null
              : () async {
                  final choice = await chooseJourneyOption(
                    context,
                    title: l10n.journeyContext,
                    options: const ['none', ...journeyContexts],
                    label: l10n.labelForContext,
                  );
                  if (mounted && choice != null) {
                    setState(() {
                      _context = choice == 'none' ? null : choice;
                    });
                  }
                },
        ),
        const SizedBox(height: 8),
        for (final (kind, label) in [
          (HabitEventKind.biteFree, l10n.journeyBiteFree),
          (HabitEventKind.noticed, l10n.journeyNoticed),
          (HabitEventKind.practiced, l10n.journeyPracticed),
          (HabitEventKind.bit, l10n.journeyBit),
          (HabitEventKind.uncertain, l10n.journeyUncertain),
          (HabitEventKind.skipped, l10n.journeySkipToday),
        ]) ...[
          JourneyTile(
            label: label,
            selected: kind == progress.todayStatus,
            onPressed: _saving ||
                    (kind == HabitEventKind.biteFree &&
                        todayStatus == HabitEventKind.bit)
                ? null
                : () => _log(kind),
          ),
          const SizedBox(height: 7),
        ],
        if (_statusMessage case final text?)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(text, style: journeyBodyStyle(context)),
            ),
          ),
      ],
    );
  }
}

class _SosButton extends StatelessWidget {
  const _SosButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tint = const CupertinoDynamicColor.withBrightness(
      color: Color(0xFFF3DFD4),
      darkColor: Color(0xFF372821),
    ).resolveFrom(context);
    final ink = const CupertinoDynamicColor.withBrightness(
      color: Color(0xFF5F3126),
      darkColor: Color(0xFFFFDAC8),
    ).resolveFrom(context);

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: ink.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(CupertinoIcons.hand_raised, size: 23, color: ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.journeySos,
                      style: journeyTitleStyle(context, size: 19)
                          .copyWith(color: ink),
                    ),
                    const SizedBox(height: 3),
                    Text(l10n.journeySosHint,
                        style: TextStyle(color: ink, fontSize: 14)),
                  ],
                ),
              ),
              Icon(CupertinoIcons.chevron_right, size: 15, color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityScreen extends StatefulWidget {
  const _ActivityScreen({required this.activity, required this.database});

  final ProgramActivity activity;
  final AppDatabase database;

  @override
  State<_ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<_ActivityScreen> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _complete() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.database
          .logHabit(HabitEventKind.exercise, detail: widget.activity.id);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activity = widget.activity;
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(l10n.journeyActivity)),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          children: [
            Text(activity.title, style: journeyTitleStyle(context, size: 30)),
            const SizedBox(height: 6),
            Text(l10n.journeyMinutes(activity.durationMinutes),
                style: journeyBodyStyle(context)),
            const SizedBox(height: 17),
            Text(activity.description,
                style: journeyBodyStyle(context, size: 17)),
            const SizedBox(height: 18),
            for (final (title, body) in [
              (l10n.journeyObjective, activity.objective),
              (l10n.journeyPractice, activity.practice),
              (l10n.journeyReflection, activity.reflection),
            ]) ...[
              JourneySection(
                title: title,
                children: [
                  JourneyCard(
                      child: Text(body,
                          style: journeyBodyStyle(context, size: 16))),
                ],
              ),
              const SizedBox(height: 16),
            ],
            CupertinoButton.filled(
              onPressed: _saving ? null : _complete,
              child: Text(l10n.journeyMarkComplete),
            ),
            if (_failed)
              Text(l10n.journeyTryAgain, style: journeyBodyStyle(context)),
          ],
        ),
      ),
    );
  }
}
