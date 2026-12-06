import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/core/iap/storekit_service.dart';
import 'package:flutter_ios_starter/core/preferences/preferences_service.dart';
import 'package:flutter_ios_starter/features/paywall/nailfree_paywall.dart';
import 'package:flutter_ios_starter/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.app.storekit2/methods');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('purchase handles purchased, pending, cancelled and caches entitlement',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService(await SharedPreferences.getInstance());
    final service = StoreKitService(channel: channel, preferences: prefs);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'purchase') {
        final id = (call.arguments as Map)['productId'];
        if (id == 'pro_lifetime') return 'purchased';
        if (id == 'pending_id') return 'pending';
        return 'cancelled';
      }
      if (call.method == 'getActiveEntitlements') {
        return ['pro_lifetime'];
      }
      return null;
    });

    expect(await service.purchase('pending_id'), StorePurchaseStatus.pending);
    expect(prefs.cachedProEntitlement, isFalse);

    expect(await service.purchase('other_id'), StorePurchaseStatus.cancelled);
    expect(prefs.cachedProEntitlement, isFalse);

    expect(
        await service.purchase('pro_lifetime'), StorePurchaseStatus.purchased);
    expect(prefs.cachedProEntitlement, isTrue);

    final active = await service.getActiveEntitlements();
    expect(active, ['pro_lifetime']);
  });

  test('a purchase result cannot set the cache without a native entitlement',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = PreferencesService(await SharedPreferences.getInstance());
    final service = StoreKitService(channel: channel, preferences: prefs);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      return switch (call.method) {
        'purchase' => 'purchased',
        'getActiveEntitlements' => <String>[],
        _ => null,
      };
    });

    expect(
        await service.purchase('unavailable'), StorePurchaseStatus.purchased);
    expect(prefs.cachedProEntitlement, isFalse);
  });

  testWidgets('premium gate accepts only configured verified products',
      (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    var entitlements = ['starter.old.unrelated'];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      return switch (call.method) {
        'getActiveEntitlements' => entitlements,
        'fetchProducts' => [
            {
              'id': 'local.nailfree.monthly',
              'displayPrice': '€4.99',
              'productType': 'subscription',
              'periodValue': 1,
              'periodUnit': 'month',
            },
          ],
        'purchase' => 'pending',
        _ => null,
      };
    });

    await tester.pumpWidget(CupertinoApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: NailFreeAccessGate(
        onSafety: () {},
        onPrivacy: () {},
        child: const Text('Premium dashboard'),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Premium dashboard'), findsNothing);
    final purchase = find.text('€4.99 per month');
    await tester.ensureVisible(purchase);
    await tester.tap(purchase);
    await tester.pumpAndSettle();
    expect(find.textContaining('still processing'), findsOneWidget);
    expect(find.text('Premium dashboard'), findsNothing);

    entitlements = ['local.nailfree.monthly'];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Premium dashboard'), findsOneWidget);

    entitlements = [];
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Premium dashboard'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
