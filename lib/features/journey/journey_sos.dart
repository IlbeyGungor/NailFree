import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../core/database/app_database.dart';
import '../../l10n/app_localizations.dart';
import 'journey_log.dart';
import 'journey_ui.dart';

class JourneySosScreen extends StatefulWidget {
  const JourneySosScreen({
    required this.database,
    this.favorites = const [],
    this.programChoices = const [],
    this.onEvent,
    super.key,
  });

  final AppDatabase database;
  final List<String> favorites;
  final List<String> programChoices;
  final ValueChanged<String>? onEvent;

  @override
  State<JourneySosScreen> createState() => _JourneySosScreenState();
}

enum _Phase { ready, active, finished }

class _JourneySosScreenState extends State<JourneySosScreen> {
  final _stopwatch = Stopwatch();
  Timer? _timer;
  String? _context;
  String? _alternative;
  String? _initialAlternative;
  int _duration = 30;
  double _progress = 0;
  bool _haptics = false;
  bool _saving = false;
  bool _failed = false;
  _Phase _phase = _Phase.ready;

  @override
  void initState() {
    super.initState();
    _initialAlternative = [...widget.favorites, ...widget.programChoices]
        .where(journeyAlternatives.contains)
        .firstOrNull;
  }

  String get _response =>
      _alternative ??
      (_context == null ? _initialAlternative : null) ??
      alternativeSuggestions(_context, widget.favorites, widget.programChoices)
          .first;

  void _start() {
    if (_haptics) unawaited(HapticFeedback.selectionClick());
    _stopwatch
      ..reset()
      ..start();
    setState(() => _phase = _Phase.active);
    _scheduleTimer();
  }

  void _scheduleTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
  }

  void _tick() {
    final progress = (_stopwatch.elapsedMilliseconds / (_duration * 1000))
        .clamp(0, 1)
        .toDouble();
    if (progress < 1) {
      setState(() => _progress = progress);
      return;
    }

    _timer?.cancel();
    _stopwatch.stop();
    setState(() {
      _progress = 1;
      _phase = _Phase.finished;
    });
    if (_haptics) unawaited(HapticFeedback.lightImpact());
    widget.onEvent?.call('first_urge_sos_completed');
  }

  void _togglePause() {
    if (_stopwatch.isRunning) {
      _stopwatch.stop();
      _timer?.cancel();
    } else {
      _stopwatch.start();
      _scheduleTimer();
    }
    setState(() {});
  }

  Future<void> _record(HabitEventKind kind) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await widget.database.logHabit(
        kind,
        context: _context,
        detail: kind == HabitEventKind.practiced ? _response : null,
      );
    } catch (_) {
      if (mounted) setState(() => _failed = true);
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }

    if (kind == HabitEventKind.practiced) {
      widget.onEvent?.call('first_alternative_response_practiced');
    }
    if (!mounted) return;
    if (kind == HabitEventKind.bit) {
      final l10n = AppLocalizations.of(context);
      await showCupertinoDialog<void>(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          content: Text(l10n.journeySetback),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.journeyDone),
            ),
          ],
        ),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(middle: Text(l10n.journeySos)),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
          children: switch (_phase) {
            _Phase.ready => _setup(l10n),
            _Phase.active => _practice(l10n),
            _Phase.finished => _completion(l10n),
          },
        ),
      ),
    );
  }

  List<Widget> _setup(AppLocalizations l10n) {
    final options = alternativeSuggestions(
        _context, widget.favorites, widget.programChoices);
    return [
      Text(l10n.journeySosIntroduce,
          style: journeyTitleStyle(context, size: 25)),
      const SizedBox(height: 18),
      JourneyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.labelForAlternative(_response),
                style: journeyTitleStyle(context, size: 19)),
            const SizedBox(height: 6),
            Text(l10n.instructionsForAlternative(_response),
                style: journeyBodyStyle(context)),
            const SizedBox(height: 14),
            CupertinoButton.filled(
                onPressed: _start, child: Text(l10n.journeyStart)),
          ],
        ),
      ),
      const SizedBox(height: 14),
      JourneyTile(
        label: l10n.journeyToolkit,
        subtitle: l10n.labelForAlternative(_response),
        icon: CupertinoIcons.hand_raised,
        onPressed: () async {
          final choice = await chooseJourneyOption(
            context,
            title: l10n.journeyToolkit,
            options: options,
            label: l10n.labelForAlternative,
          );
          if (mounted && choice != null) setState(() => _alternative = choice);
        },
      ),
      const SizedBox(height: 7),
      JourneyTile(
        label: '${l10n.journeyContext} · ${l10n.journeyOptional}',
        subtitle: l10n.labelForContext(_context),
        icon: CupertinoIcons.location,
        onPressed: () async {
          final choice = await chooseJourneyOption(
            context,
            title: l10n.journeyContext,
            options: const ['none', ...journeyContexts],
            label: l10n.labelForContext,
          );
          if (mounted && choice != null) {
            setState(() {
              _context = choice == 'none' ? null : choice;
              _alternative = null;
            });
          }
        },
      ),
      const SizedBox(height: 7),
      JourneyTile(
        label: l10n.journeyDuration,
        subtitle: _durationLabel(l10n, _duration),
        icon: CupertinoIcons.timer,
        onPressed: () async {
          final choice = await chooseJourneyOption(
            context,
            title: l10n.journeyDuration,
            options: const ['30', '60', '120'],
            label: (id) => _durationLabel(l10n, int.parse(id)),
          );
          if (mounted && choice != null) {
            setState(() => _duration = int.parse(choice));
          }
        },
      ),
      const SizedBox(height: 10),
      JourneyCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(l10n.journeyHaptics)),
            Semantics(
              label: l10n.journeyHaptics,
              child: CupertinoSwitch(
                value: _haptics,
                onChanged: (value) => setState(() => _haptics = value),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  String _durationLabel(AppLocalizations l10n, int seconds) => seconds < 60
      ? l10n.journeySeconds(seconds)
      : l10n.journeyMinutes(seconds ~/ 60);

  List<Widget> _practice(AppLocalizations l10n) {
    final seconds = (_duration * (1 - _progress)).ceil();
    final reduceMotion = MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return [
      const SizedBox(height: 20),
      Center(
        child: Semantics(
          label: l10n.journeySeconds(seconds),
          excludeSemantics: true,
          child: JourneyRing(
            value: reduceMotion ? 0 : 1 - _progress,
            size: 184,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
                  style: journeyTitleStyle(context, size: 48).copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 24),
      Text(
        l10n.labelForAlternative(_response),
        textAlign: TextAlign.center,
        style: journeyTitleStyle(context),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.instructionsForAlternative(_response),
        textAlign: TextAlign.center,
        style: journeyBodyStyle(context),
      ),
      const SizedBox(height: 12),
      Text(
        l10n.journeySosPractice,
        textAlign: TextAlign.center,
        style: journeyBodyStyle(context),
      ),
      const SizedBox(height: 16),
      CupertinoButton(
        onPressed: _togglePause,
        child:
            Text(_stopwatch.isRunning ? l10n.journeyPause : l10n.journeyResume),
      ),
    ];
  }

  List<Widget> _completion(AppLocalizations l10n) {
    return [
      Semantics(
        liveRegion: true,
        child: Text(l10n.journeySosComplete,
            style: journeyTitleStyle(context, size: 25)),
      ),
      const SizedBox(height: 18),
      JourneyTile(
        label: l10n.journeyPracticed,
        icon: CupertinoIcons.check_mark_circled,
        onPressed: _saving ? null : () => _record(HabitEventKind.practiced),
      ),
      const SizedBox(height: 8),
      JourneyTile(
        label: l10n.journeyBit,
        onPressed: _saving ? null : () => _record(HabitEventKind.bit),
      ),
      const SizedBox(height: 8),
      if (_failed)
        Semantics(
          liveRegion: true,
          child: Text(l10n.journeyTryAgain, style: journeyBodyStyle(context)),
        ),
      CupertinoButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: Text(l10n.journeyDone),
      ),
    ];
  }
}
