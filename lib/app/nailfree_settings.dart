import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/alarm/alarm_service.dart';
import '../core/iap/storekit_service.dart';
import '../core/preferences/preferences_service.dart';
import '../features/photos/photo_journal.dart';
import '../l10n/app_localizations.dart';
import 'nailfree_native.dart';

Future<void> showNailFreeInformation(
  BuildContext context,
  String title,
  String body, {
  Future<void> Function()? confirm,
  String? confirmLabel,
}) {
  final strings = AppLocalizations.of(context);
  return showCupertinoDialog<void>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.closeAction),
        ),
        if (confirm != null)
          CupertinoDialogAction(
            onPressed: () async {
              Navigator.pop(context);
              await confirm();
            },
            child: Text(confirmLabel ?? strings.shareAction),
          ),
      ],
    ),
  );
}

class NailFreeSettings extends ConsumerStatefulWidget {
  const NailFreeSettings({
    super.key,
    required this.onDelete,
    required this.exportRecords,
    this.fullAccess = true,
  });

  final Future<void> Function() onDelete;
  final Future<Object> Function() exportRecords;
  final bool fullAccess;

  @override
  ConsumerState<NailFreeSettings> createState() => _NailFreeSettingsState();
}

class _NailFreeSettingsState extends ConsumerState<NailFreeSettings> {
  bool _busy = false;

  Future<void> _perform(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await work();
    } catch (_) {
      if (!mounted) return;
      final strings = AppLocalizations.of(context);
      await showNailFreeInformation(
          context, strings.settings, strings.retryError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reminder() async {
    var time = DateTime(2026, 1, 1, 19);
    final strings = AppLocalizations.of(context);
    final prefs = ref.read(sharedPreferencesProvider);
    final saved = prefs.getInt('nailfree.reminder.minutes');
    if (saved != null) time = DateTime(2026, 1, 1, saved ~/ 60, saved % 60);
    final action = await showCupertinoModalPopup<String>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(strings.dailyReminder),
        message: SizedBox(
          height: 170,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.time,
            initialDateTime: time,
            onDateTimeChanged: (value) => time = value,
          ),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(context, 'save'),
            child: Text(strings.saveAction),
          ),
          if (saved != null)
            CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, 'disable'),
              child: Text(strings.cancelAction),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.closeAction),
        ),
      ),
    );
    if (!mounted || action == null) return;
    final alarms = ref.read(alarmServiceProvider);
    await _perform(() async {
      if (action == 'disable') {
        await alarms.cancelAlarm(NailFreeNative.reminderId);
        await prefs.remove('nailfree.reminder.minutes');
        return;
      }
      if (!await alarms.requestAuthorization()) throw StateError('permission');
      await alarms.scheduleAlarm(
        id: NailFreeNative.reminderId,
        title: strings.reminderText,
        hour: time.hour,
        minute: time.minute,
        weekdays: const [1, 2, 3, 4, 5, 6, 7],
      );
      await prefs.setInt(
          'nailfree.reminder.minutes', time.hour * 60 + time.minute);
    });
  }

  Future<T?> _choose<T>(
    String title,
    Map<T, String> options,
    T current,
  ) {
    final s = AppLocalizations.of(context);
    return showCupertinoModalPopup<T>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(title),
        actions: [
          for (final entry in options.entries)
            CupertinoActionSheetAction(
              isDefaultAction: entry.key == current,
              onPressed: () => Navigator.pop(context, entry.key),
              child: Text(entry.value),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancelAction),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final prefs = ref.watch(preferencesServiceProvider);
    final locale = ref.watch(localeOverrideProvider);
    final brightness = ref.watch(brightnessOverrideProvider);
    final languages = {
      'system': s.system,
      'en': 'English',
      'de': 'Deutsch',
      'es': 'Español',
      'fr': 'Français',
      'tr': 'Türkçe',
    };
    final modes = {
      'system': s.system,
      'light': s.lightTheme,
      'dark': s.darkTheme,
    };
    final currentLanguage = locale?.languageCode ?? 'system';
    final currentMode = brightness?.name ?? 'system';
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(largeTitle: Text(s.settings)),
          SliverSafeArea(
            top: false,
            sliver: SliverList.list(
              children: [
                CupertinoListSection.insetGrouped(
                  header: Text(s.settingsPreferences),
                  children: [
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.globe),
                      title: Text(s.language),
                      subtitle: Text(languages[currentLanguage] ?? s.system),
                      trailing: const CupertinoListTileChevron(),
                      onTap: _busy
                          ? null
                          : () async {
                              final selection = await _choose(
                                  s.language, languages, currentLanguage);
                              if (!mounted || selection == null) return;
                              await _perform(() async {
                                final code =
                                    selection == 'system' ? null : selection;
                                await prefs.setPreferredLocaleCode(code);
                                if (mounted) {
                                  ref
                                          .read(localeOverrideProvider.notifier)
                                          .state =
                                      code == null ? null : Locale(code);
                                }
                              });
                            },
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.moon),
                      title: Text(s.appearance),
                      subtitle: Text(modes[currentMode]!),
                      trailing: const CupertinoListTileChevron(),
                      onTap: _busy
                          ? null
                          : () async {
                              final selection = await _choose(
                                  s.appearance, modes, currentMode);
                              if (!mounted || selection == null) return;
                              await _perform(() async {
                                final value = switch (selection) {
                                  'light' => Brightness.light,
                                  'dark' => Brightness.dark,
                                  _ => null,
                                };
                                await prefs.setPreferredBrightness(value);
                                if (mounted) {
                                  ref
                                      .read(brightnessOverrideProvider.notifier)
                                      .state = value;
                                }
                              });
                            },
                    ),
                  ],
                ),
                if (widget.fullAccess && NailFreeNative.available)
                  CupertinoListSection.insetGrouped(
                    header: Text(s.dailyReminder),
                    children: [
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.bell),
                        title: Text(s.dailyReminder),
                        trailing: const CupertinoListTileChevron(),
                        onTap: _busy ? null : _reminder,
                      ),
                    ],
                  ),
                if (NailFreeNative.available)
                  CupertinoListSection.insetGrouped(
                    header: Text(s.settingsSubscription),
                    children: [
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.creditcard),
                        title: Text(s.paywallManage),
                        trailing: const CupertinoListTileChevron(),
                        onTap: _busy
                            ? null
                            : () =>
                                _perform(StoreKitService().manageSubscriptions),
                      ),
                    ],
                  ),
                CupertinoListSection.insetGrouped(
                  header: Text(s.settingsSupport),
                  children: [
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.heart),
                      title: Text(s.safety),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => showNailFreeInformation(
                          context, s.safety, s.safetyText),
                    ),
                    CupertinoListTile(
                      leading: const Icon(CupertinoIcons.lock),
                      title: Text(s.privacy),
                      trailing: const CupertinoListTileChevron(),
                      onTap: () => showNailFreeInformation(
                          context, s.privacy, s.privacyText),
                    ),
                    if (NailFreeNative.available)
                      CupertinoListTile(
                        leading: const Icon(CupertinoIcons.square_arrow_up),
                        title: Text(s.exportData),
                        trailing: const CupertinoListTileChevron(),
                        onTap: () => showNailFreeInformation(
                          context,
                          s.exportData,
                          s.privacyText,
                          confirm: () => _perform(() async {
                            final records = await widget.exportRecords();
                            await shareNailFreeText(
                                const JsonEncoder.withIndent('  ')
                                    .convert(records));
                          }),
                        ),
                      ),
                    if (widget.fullAccess && NailFreeNative.available)
                      for (final item in {
                        s.shareChallenge: s.challengeGuide,
                        s.shareSupport: s.supportGuide,
                      }.entries)
                        CupertinoListTile(
                          title: Text(item.key),
                          onTap: () => showNailFreeInformation(
                            context,
                            item.key,
                            item.value,
                            confirm: () => _perform(() async {
                              await shareNailFreeText(item.value);
                            }),
                          ),
                        ),
                  ],
                ),
                CupertinoListSection.insetGrouped(
                  children: [
                    CupertinoListTile(
                      title: Text(s.deleteData,
                          style: const TextStyle(
                              color: CupertinoColors.systemRed)),
                      onTap: () => showNailFreeInformation(
                        context,
                        s.deleteData,
                        s.deleteDetail,
                        confirmLabel: s.deleteData,
                        confirm: () => _perform(() async {
                          await widget.onDelete();
                          if (context.mounted) Navigator.pop(context);
                        }),
                      ),
                    ),
                  ],
                ),
                if (_busy) const CupertinoActivityIndicator(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
