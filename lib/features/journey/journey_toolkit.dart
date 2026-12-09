import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/database/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/domain/quiz_copy.dart';
import '../onboarding/presentation/hand_map.dart';
import '../onboarding/presentation/onboarding_screen.dart';
import '../photos/photo_journal.dart';
import 'journey_log.dart';
import 'journey_ui.dart';

const journeyFavoritesKey = 'nailfree.journey.favorites';
const journeyGoalKey = 'nailfree.journey.goal';
const journeyContinuationKey = 'nailfree.journey.continuation';
const _ifThenKey = 'nailfree.journey.ifThen';
const _fingerTrackingKey = 'nailfree.journey.fingers';

final _fingerIds = HandMap.fingerIds.toList();

class JourneyToolkitSections extends StatefulWidget {
  const JourneyToolkitSections({
    required this.database,
    required this.preferences,
    required this.programGoal,
    required this.initialFingers,
    required this.progress,
    required this.onPhotos,
    required this.onGoalSaved,
    this.onAttachPhoto,
    super.key,
  });

  final AppDatabase database;
  final SharedPreferences preferences;
  final String programGoal;
  final List<String> initialFingers;
  final HabitProgress progress;
  final VoidCallback onPhotos;
  final VoidCallback onGoalSaved;
  final Future<String?> Function(String finger)? onAttachPhoto;

  @override
  State<JourneyToolkitSections> createState() => _JourneyToolkitSectionsState();
}

class _JourneyToolkitSectionsState extends State<JourneyToolkitSections> {
  late Set<String> _trackedFingers;
  late Set<String> _favorites;
  late List<String> _plans;
  late String _goal;
  String? _finger;
  String? _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final preferences = widget.preferences;
    final tracked =
        preferences.getStringList(_fingerTrackingKey) ?? widget.initialFingers;
    _trackedFingers = tracked.contains('all')
        ? _fingerIds.toSet()
        : tracked.where(_fingerIds.contains).toSet();
    _favorites = (preferences.getStringList(journeyFavoritesKey) ?? [])
        .where(journeyAlternatives.contains)
        .toSet();
    _plans = (preferences.getStringList(_ifThenKey) ?? []).where((item) {
      final parts = item.split(':');
      return parts.length == 2 &&
          journeyContexts.contains(parts[0]) &&
          journeyAlternatives.contains(parts[1]);
    }).toList();
    _goal = widget.programGoal;
  }

  String _fingerLabel(String id) {
    final parts = id.split('_');
    return '${quizText(context, parts[0])}, ${quizText(context, parts[1])}';
  }

  Future<void> _perform(
    Future<void> Function() save, {
    VoidCallback? after,
    String? message,
  }) async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _status = null;
      _saving = true;
    });
    try {
      await save();
      if (mounted) {
        setState(() {
          after?.call();
          _status = message ?? l10n.journeySaved;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _status = l10n.journeyTryAgain);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveList(String key, Iterable<String> entries) async {
    if (!await widget.preferences.setStringList(key, entries.toList())) {
      throw StateError('Preference could not be saved');
    }
  }

  Future<void> _chooseGoal(AppLocalizations l10n) async {
    final chosen = await chooseJourneyOption(
      context,
      title: l10n.journeyReduceGoal,
      options: const ['urges', 'reduce', '7', '30', '90', 'stop'],
      label: l10n.labelForGoal,
    );
    if (!mounted || chosen == null) return;
    await _perform(
      () async {
        if (!await widget.preferences.setString(journeyGoalKey, chosen)) {
          throw StateError('Goal could not be saved');
        }
      },
      after: () => _goal = chosen,
    );
    if (mounted) widget.onGoalSaved();
  }

  Future<void> _addPlan(AppLocalizations l10n) async {
    final situation = await chooseJourneyOption(
      context,
      title: l10n.journeyContext,
      options: journeyContexts,
      label: l10n.labelForContext,
    );
    if (!mounted || situation == null) return;
    final alternative = await chooseJourneyOption(
      context,
      title: l10n.journeyToolkit,
      options: alternativeSuggestions(situation, _favorites, const []),
      label: l10n.labelForAlternative,
    );
    if (!mounted || alternative == null) return;

    final next = {..._plans, '$situation:$alternative'}.toList();
    await _perform(() => _saveList(_ifThenKey, next),
        after: () => _plans = next);
  }

  Future<void> _editNote(String finger) async {
    final saved = await Navigator.of(context).push<String>(
      CupertinoPageRoute(
        builder: (_) => _FingerNoteScreen(
          fingerLabel: _fingerLabel(finger),
          initialNote: widget.progress.fingerNotes[finger] ?? '',
        ),
      ),
    );
    if (!mounted || saved == null) return;
    final l10n = AppLocalizations.of(context);
    await _perform(
      () => widget.database
          .logHabit(HabitEventKind.fingerNote, finger: finger, detail: saved),
      message: l10n.journeyNoteSaved,
    );
  }

  Future<void> _attachPhoto(String finger) async {
    final choosePhoto = widget.onAttachPhoto;
    if (choosePhoto == null) {
      widget.onPhotos();
      return;
    }
    final l10n = AppLocalizations.of(context);
    try {
      final photoId = await choosePhoto(finger);
      if (!mounted || photoId == null) return;
      await _perform(() => widget.database.logHabit(
            HabitEventKind.fingerPhoto,
            finger: finger,
            detail: photoId,
          ));
    } catch (_) {
      if (mounted) setState(() => _status = l10n.journeyTryAgain);
    }
  }

  Future<void> _viewPhoto(String finger, String photo) async {
    final l10n = AppLocalizations.of(context);
    try {
      final displayed = await viewProgressPhoto(context, photo);
      if (displayed || !mounted) return;
      await _perform(
        () async => widget.database.deleteFingerPhotoLink(finger, photo),
        message: l10n.journeyLinkedPhotoMissing,
      );
    } catch (_) {
      if (mounted) setState(() => _status = l10n.journeyTryAgain);
    }
  }

  Future<void> _recordBite(String finger, AppLocalizations l10n) async {
    final situation = await chooseJourneyOption(
      context,
      title: l10n.journeyContext,
      options: const ['none', ...journeyContexts],
      label: l10n.labelForContext,
    );
    if (!mounted || situation == null) return;
    await _perform(
      () => widget.database.logHabit(
        HabitEventKind.bit,
        finger: finger,
        context: situation == 'none' ? null : situation,
      ),
      message: l10n.journeySetback,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_status case final status?) ...[
          Semantics(
            liveRegion: true,
            child: JourneyCard(
                child: Text(status, style: journeyBodyStyle(context))),
          ),
          const SizedBox(height: 13),
        ],
        JourneyTile(
          label: l10n.journeyReduceGoal,
          subtitle: l10n.labelForGoal(_goal),
          onPressed: _saving ? null : () => _chooseGoal(l10n),
        ),
        const SizedBox(height: 19),
        _handMap(l10n),
        const SizedBox(height: 22),
        _toolkit(l10n),
        const SizedBox(height: 22),
        _ifThenPlans(l10n),
        const SizedBox(height: 22),
        JourneySection(
          title: l10n.journeyCare,
          children: [
            JourneyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.journeyCareTip, style: journeyBodyStyle(context)),
                  const SizedBox(height: 9),
                  Text(l10n.journeyCareHelp, style: journeyBodyStyle(context)),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).push(
                      CupertinoPageRoute<void>(
                        builder: (_) => NailFreeOnboardingScreen(
                          preferences: widget.preferences,
                          onPlanReady: () {},
                          educationOnly: true,
                        ),
                      ),
                    ),
                    child: Text(l10n.journeyLearnMore),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _handMap(AppLocalizations l10n) {
    final finger = _finger;
    final bites = widget.progress.fingerBites[finger] ?? 0;
    final note = widget.progress.fingerNotes[finger];
    final photos =
        widget.progress.fingerPhotos[finger]?.toList() ?? const <String>[];
    return JourneySection(
      title: l10n.journeyHandMap,
      subtitle: l10n.journeyHandMapHint,
      children: [
        JourneyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HandMap(
                selected: _trackedFingers,
                activeFinger: finger,
                onToggle: (id) => setState(() => _finger = id),
              ),
              const SizedBox(height: 12),
              for (final side in ['left', 'right']) ...[
                Text(quizText(context, side),
                    style: journeyTitleStyle(context, size: 15)),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final digit in HandMap.fingers)
                      CupertinoButton(
                        key: ValueKey('finger-${side}_$digit'),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        onPressed: () =>
                            setState(() => _finger = '${side}_$digit'),
                        child: Semantics(
                          selected: finger == '${side}_$digit',
                          child: Text(
                            quizText(context, digit),
                            style: TextStyle(
                              fontWeight: finger == '${side}_$digit'
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (finger != null)
                Row(
                  children: [
                    Expanded(child: Text(l10n.journeyTrackFinger)),
                    CupertinoSwitch(
                      value: _trackedFingers.contains(finger),
                      onChanged: _saving
                          ? null
                          : (tracked) => _perform(
                                () async {
                                  final updated = {..._trackedFingers};
                                  if (tracked) {
                                    updated.add(finger);
                                  } else {
                                    updated.remove(finger);
                                  }
                                  await _saveList(_fingerTrackingKey, updated);
                                  if (mounted) {
                                    setState(() => _trackedFingers = updated);
                                  }
                                },
                              ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        if (finger != null) ...[
          const SizedBox(height: 12),
          Text(_fingerLabel(finger),
              style: journeyTitleStyle(context, size: 17)),
          const SizedBox(height: 8),
          Text(
            bites == 0
                ? l10n.journeyNoFingerEvents
                : l10n.journeyFingerBites(bites),
            style: journeyBodyStyle(context),
          ),
          const SizedBox(height: 8),
          JourneyTile(
            label: l10n.journeyAddBite,
            onPressed: _saving ? null : () => _recordBite(finger, l10n),
          ),
          const SizedBox(height: 7),
          JourneyTile(
            label: l10n.journeyFingerNote,
            subtitle: note?.isEmpty == true ? null : note,
            onPressed: _saving ? null : () => _editNote(finger),
          ),
          const SizedBox(height: 7),
          JourneyTile(
            label: widget.onAttachPhoto == null
                ? l10n.journeyFingerPhoto
                : l10n.journeyAttachPhoto,
            onPressed: _saving ? null : () => _attachPhoto(finger),
          ),
          for (var index = 0; index < photos.length; index++) ...[
            const SizedBox(height: 7),
            JourneyTile(
              label: l10n.journeyLinkedPhoto(index + 1),
              onPressed:
                  _saving ? null : () => _viewPhoto(finger, photos[index]),
            ),
          ],
        ],
      ],
    );
  }

  Widget _toolkit(AppLocalizations l10n) => JourneySection(
        title: l10n.journeyToolkit,
        children: [
          for (final id in {..._favorites, ...journeyAlternatives}) ...[
            JourneyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.labelForAlternative(id),
                      style: journeyTitleStyle(context, size: 17)),
                  const SizedBox(height: 5),
                  Text(l10n.instructionsForAlternative(id),
                      style: journeyBodyStyle(context)),
                  CupertinoButton(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    alignment: AlignmentDirectional.centerStart,
                    onPressed: _saving
                        ? null
                        : () async {
                            final next = {..._favorites};
                            if (!next.remove(id)) next.add(id);
                            await _perform(
                              () => _saveList(journeyFavoritesKey, next),
                              after: () => _favorites = next,
                            );
                          },
                    child: Text(_favorites.contains(id)
                        ? l10n.journeyRemoveFavorite
                        : l10n.journeyFavorite),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );

  Widget _ifThenPlans(AppLocalizations l10n) => JourneySection(
        title: l10n.journeyIfThen,
        subtitle: l10n.journeyIfThenHint,
        children: [
          for (final plan in _plans) ...[
            JourneyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.journeyPlanText(
                      l10n.labelForContext(plan.split(':')[0]),
                      l10n.labelForAlternative(plan.split(':')[1]),
                    ),
                    style: journeyBodyStyle(context, size: 16),
                  ),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _saving
                        ? null
                        : () async {
                            final next =
                                _plans.where((item) => item != plan).toList();
                            await _perform(
                              () => _saveList(_ifThenKey, next),
                              after: () => _plans = next,
                            );
                          },
                    child: Text(l10n.journeyRemovePlan),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 7),
          ],
          CupertinoButton.filled(
            onPressed: _saving ? null : () => _addPlan(l10n),
            child: Text(l10n.journeyMakePlan),
          ),
        ],
      );
}

class _FingerNoteScreen extends StatefulWidget {
  const _FingerNoteScreen(
      {required this.fingerLabel, required this.initialNote});

  final String fingerLabel;
  final String initialNote;

  @override
  State<_FingerNoteScreen> createState() => _FingerNoteScreenState();
}

class _FingerNoteScreenState extends State<_FingerNoteScreen> {
  late final _controller = TextEditingController(text: widget.initialNote);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CupertinoPageScaffold(
      navigationBar:
          CupertinoNavigationBar(middle: Text(l10n.journeyFingerNote)),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(widget.fingerLabel, style: journeyTitleStyle(context)),
            const SizedBox(height: 12),
            Semantics(
              label: l10n.journeyFingerNote,
              child: CupertinoTextField(
                controller: _controller,
                placeholder: l10n.journeyFingerNote,
                maxLength: 400,
                minLines: 5,
                maxLines: 8,
              ),
            ),
            const SizedBox(height: 14),
            CupertinoButton.filled(
              onPressed: () => Navigator.pop(context, _controller.text.trim()),
              child: Text(l10n.journeySave),
            ),
          ],
        ),
      ),
    );
  }
}
