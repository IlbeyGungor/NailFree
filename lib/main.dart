import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/local_events.dart';
import 'app/nailfree_native.dart';
import 'app/nailfree_settings.dart';
import 'app/theme.dart';
import 'core/alarm/alarm_service.dart';
import 'core/database/app_database.dart';
import 'core/iap/storekit_service.dart';
import 'core/preferences/preferences_service.dart';
import 'features/journey/journey_dashboard.dart';
import 'features/onboarding/domain/quiz.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/paywall/nailfree_paywall.dart';
import 'features/photos/photo_journal.dart';
import 'features/program/program.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const NailFreeApp(),
    ),
  );
}

class NailFreeApp extends ConsumerWidget {
  const NailFreeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = ref.watch(brightnessOverrideProvider) ??
        MediaQuery.platformBrightnessOf(context);
    return CupertinoApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: ref.watch(localeOverrideProvider),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.cupertinoTheme(brightness),
      home: const _NailFreeHome(),
    );
  }
}

class _NailFreeHome extends ConsumerStatefulWidget {
  const _NailFreeHome();

  @override
  ConsumerState<_NailFreeHome> createState() => _NailFreeHomeState();
}

class _NailFreeHomeState extends ConsumerState<_NailFreeHome> {
  static const _planKey = 'nailfree.planReady.v1';
  bool _needsSos = false;

  SharedPreferences get _preferences => ref.read(sharedPreferencesProvider);

  @override
  void initState() {
    super.initState();
    if (NailFreeNative.available) {
      NailFreeNative.channel.setMethodCallHandler((call) async {
        if (call.method == 'openSos' && mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
          setState(() => _needsSos = true);
        }
      });
      unawaited(_readInitialShortcut());
    }
  }

  Future<void> _readInitialShortcut() async {
    try {
      final needsSos =
          await NailFreeNative.channel.invokeMethod<bool>('consumeSos');
      if (mounted && needsSos == true) {
        setState(() => _needsSos = true);
      }
    } on PlatformException {
      return;
    } on MissingPluginException {
      return;
    }
  }

  @override
  void dispose() {
    if (NailFreeNative.available) {
      NailFreeNative.channel.setMethodCallHandler(null);
    }
    super.dispose();
  }

  void _open(Widget page) {
    Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => page));
  }

  void _settings({required bool fullAccess}) {
    _open(
      NailFreeSettings(
        fullAccess: fullAccess,
        onDelete: _delete,
        exportRecords: _exportRecords,
      ),
    );
  }

  Future<Object> _exportRecords() async {
    final events = await ref.read(appDatabaseProvider).readHabitEvents();
    return {
      'habitEvents': events.map((event) => event.toJson()).toList(),
      for (final key in _preferences.getKeys())
        if (key.startsWith('nailfree.') && key != LocalEvents.key)
          key: _preferences.get(key),
    };
  }

  Future<void> _delete() async {
    if (NailFreeNative.available) {
      await ref
          .read(alarmServiceProvider)
          .cancelAlarm(NailFreeNative.reminderId);
      await deleteAllProgressPhotos();
    }
    await ref.read(appDatabaseProvider).clearHabitEvents();
    for (final key in _preferences.getKeys()) {
      if (key.startsWith('nailfree.') ||
          key == 'preferred_locale' ||
          key == 'preferred_brightness') {
        await _preferences.remove(key);
      }
    }
    if (!mounted) return;
    ref.invalidate(localeOverrideProvider);
    ref.invalidate(brightnessOverrideProvider);
    setState(() => _needsSos = false);
  }

  void _safety() {
    final s = AppLocalizations.of(context);
    unawaited(showNailFreeInformation(context, s.safety, s.safetyText));
  }

  Future<void> _planReady() async {
    await _preferences.setBool(_planKey, true);
    if (mounted) setState(() {});
  }

  void _event(String name) {
    unawaited(LocalEvents(_preferences).record(name));
  }

  Future<void> _reviewAfterMilestone() async {
    const key = 'nailfree.reviewRequested.v1';
    if (!NailFreeNative.available || _preferences.getBool(key) == true) return;
    await _preferences.setBool(key, true);
    try {
      await StoreKitService().requestReview();
    } on PlatformException {
      return;
    }
  }

  void _photos() {
    _open(PhotoJournalScreen(
      onPhotoFeatureUsed: () => _event('photo_feature_used'),
      onComparisonShared: () => _event('progress_comparison_shared'),
      onVideoShared: () => _event('progress_video_shared'),
    ));
  }

  Widget _onboarding({bool previewOnly = false}) {
    return NailFreeOnboardingScreen(
      preferences: _preferences,
      onPlanReady: previewOnly ? () => Navigator.of(context).pop() : _planReady,
      previewOnly: previewOnly,
      onSettings: () => _settings(fullAccess: false),
      onEvent: _event,
      onBaselinePhoto: NailFreeNative.available
          ? (camera) => importProgressPhoto(camera: camera)
          : null,
      onSafety: _safety,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_preferences.getBool(_planKey) != true) return _onboarding();

    return NailFreeAccessGate(
      onSafety: _safety,
      onPrivacy: () => _settings(fullAccess: false),
      onPreview: () => _open(_onboarding(previewOnly: true)),
      planPreview: Builder(builder: (context) {
        final locale = Localizations.localeOf(context).languageCode;
        final profile = ProgramProfile.fromAnswers(
          NailFreeQuiz.load(_preferences).answers,
        );
        final firstDay = ProgramActivity.forDay(1, profile, locale);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(firstDay.title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text(profile.focusAreas
                .map((area) => area.label(locale))
                .join(' · ')),
          ],
        );
      }),
      onEvent: _event,
      onAccessLost: () =>
          Navigator.of(context).popUntil((route) => route.isFirst),
      child: JourneyDashboard(
        preferences: _preferences,
        onPhotos: _photos,
        onAttachPhoto: (_) => pickProgressPhoto(context),
        onEvent: _event,
        onCalmMilestone: () => unawaited(_reviewAfterMilestone()),
        onSettings: () => _settings(fullAccess: true),
        openSos: _needsSos,
        onOpenSosConsumed: () => setState(() => _needsSos = false),
      ),
    );
  }
}
