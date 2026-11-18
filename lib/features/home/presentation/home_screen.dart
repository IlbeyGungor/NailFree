import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/alarm/alarm_service.dart';
import '../../../core/iap/storekit_service.dart';
import '../../../l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final capabilitiesAsync = ref.watch(alarmCapabilitiesProvider);

    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(l10n.appTitle),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.glassSurface.resolveFrom(context),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: AppTheme.glassBorder.resolveFrom(context),
                          width: 0.5,
                        ),
                      ),
                      child: capabilitiesAsync.when(
                        data: (caps) => Row(
                          children: [
                            Icon(
                              caps.supportsAlarmKit
                                  ? CupertinoIcons.alarm_fill
                                  : CupertinoIcons.bell_fill,
                              color: CupertinoColors.systemBlue
                                  .resolveFrom(context),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                caps.supportsAlarmKit
                                    ? l10n.alarmKitReady
                                    : l10n.alarmKitFallback,
                                style: CupertinoTheme.of(context)
                                    .textTheme
                                    .textStyle,
                              ),
                            ),
                          ],
                        ),
                        loading: () => const Center(
                          child: CupertinoActivityIndicator(),
                        ),
                        error: (_, __) => Text(l10n.alarmKitFallback),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                CupertinoListSection.insetGrouped(
                  margin: EdgeInsets.zero,
                  children: [
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.alarm),
                      title: Text(l10n.alarmCount(0)),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.arrow_clockwise),
                      title: Text(l10n.restorePurchases),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () async {
                        await HapticFeedback.lightImpact();
                        await ref
                            .read(storeKitServiceProvider)
                            .restorePurchases();
                      },
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
