import 'package:flutter/cupertino.dart';

import '../../l10n/app_localizations.dart';
import 'journey_log.dart';
import 'journey_ui.dart';

class JourneyProgressSections extends StatelessWidget {
  const JourneyProgressSections({required this.progress, super.key});

  final HabitProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneySection(
          title: l10n.journeyProgress,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final metrics = [
                  (
                    l10n.journeyStreak,
                    l10n.journeyDays(progress.currentStreak)
                  ),
                  (
                    l10n.journeyLongest,
                    l10n.journeyDays(progress.longestStreak)
                  ),
                  (
                    l10n.journeyBiteFreeDays,
                    l10n.journeyDays(progress.confirmedDays)
                  ),
                  (l10n.journeyUrges, progress.noticed.toString()),
                  (l10n.journeyAlternatives, progress.practiced.toString()),
                  (
                    l10n.journeyExercises,
                    progress.completedActivities.length.toString()
                  ),
                  (
                    l10n.journeyCheckIns,
                    l10n.journeyDays(progress.checkInDays)
                  ),
                ];
                final textScale =
                    MediaQuery.textScalerOf(context).scale(16) / 16;
                final singleColumn =
                    constraints.maxWidth < 320 || textScale > 1.25;

                return Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    for (final (label, value) in metrics)
                      SizedBox(
                        width: singleColumn
                            ? constraints.maxWidth
                            : (constraints.maxWidth - 9) / 2,
                        child: JourneyCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(value,
                                  style: journeyTitleStyle(context, size: 23)),
                              const SizedBox(height: 4),
                              Text(label,
                                  style: journeyBodyStyle(context, size: 14)),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 23),
        _TriggerInsights(progress: progress),
      ],
    );
  }
}

class _TriggerInsights extends StatelessWidget {
  const _TriggerInsights({required this.progress});

  final HabitProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final recent = progress.recentWeek;
    final previous = progress.previousWeek;
    final contexts = {...recent.counts.keys, ...previous.counts.keys}.toList()
      ..sort((a, b) {
        final aTotal = (recent.counts[a] ?? 0) + (previous.counts[a] ?? 0);
        final bTotal = (recent.counts[b] ?? 0) + (previous.counts[b] ?? 0);
        return bTotal.compareTo(aTotal);
      });
    return JourneySection(
      title: l10n.journeyInsights,
      subtitle: l10n.journeyInsightsHint,
      children: [
        JourneyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.journeyDataCoverage,
                  style: journeyTitleStyle(context, size: 16)),
              const SizedBox(height: 5),
              Text(
                '${l10n.journeyRecentWeek} · ${l10n.journeyRatio(recent.withContext, recent.entries)}',
                style: journeyBodyStyle(context),
              ),
              Text(
                '${l10n.journeyPreviousWeek} · ${l10n.journeyRatio(previous.withContext, previous.entries)}',
                style: journeyBodyStyle(context),
              ),
              if (contexts.isEmpty) ...[
                const SizedBox(height: 10),
                Text(l10n.journeyInsightsEmpty,
                    style: journeyBodyStyle(context)),
              ],
            ],
          ),
        ),
        for (final situation in contexts) ...[
          const SizedBox(height: 8),
          JourneyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.labelForContext(situation),
                    style: journeyTitleStyle(context, size: 17)),
                const SizedBox(height: 8),
                _CountBar(
                  count: recent.counts[situation] ?? 0,
                  total: recent.withContext,
                  label: l10n.journeyRecentWeek,
                  color: journeyAccent(context),
                ),
                const SizedBox(height: 7),
                _CountBar(
                  count: previous.counts[situation] ?? 0,
                  total: previous.withContext,
                  label: l10n.journeyPreviousWeek,
                  color: journeyMuted(context),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _CountBar extends StatelessWidget {
  const _CountBar({
    required this.count,
    required this.total,
    required this.label,
    required this.color,
  });

  final int count;
  final int total;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$label · $count', style: journeyBodyStyle(context, size: 13)),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 5, color: journeyLine(context)),
                FractionallySizedBox(
                  widthFactor: total == 0 ? 0 : count / total,
                  child: Container(height: 5, color: color),
                ),
              ],
            ),
          ),
        ],
      );
}
