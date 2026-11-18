import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ios_starter/core/iap/storekit_service.dart';
import 'package:flutter_ios_starter/core/preferences/preferences_service.dart';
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
}
