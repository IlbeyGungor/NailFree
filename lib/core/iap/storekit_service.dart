import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/preferences_service.dart';

enum StorePurchaseStatus {
  purchased,
  pending,
  cancelled,
  unverified,
  failed,
}

class StoreProductInfo {
  const StoreProductInfo({
    required this.id,
    required this.displayName,
    required this.description,
    required this.displayPrice,
    this.periodUnit,
    this.periodValue,
    this.productType,
  });

  factory StoreProductInfo.fromMap(Map<Object?, Object?> map) {
    return StoreProductInfo(
      id: (map['id'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      displayPrice: (map['displayPrice'] as String?) ?? '',
      periodUnit: map['periodUnit'] as String?,
      periodValue: map['periodValue'] as int?,
      productType: map['productType'] as String?,
    );
  }

  final String id;
  final String displayName;
  final String description;
  final String displayPrice;
  final String? periodUnit;
  final int? periodValue;
  final String? productType;
}

class StoreKitService {
  StoreKitService({
    MethodChannel? channel,
    PreferencesService? preferences,
  })  : _channel = channel ?? const MethodChannel('com.app.storekit2/methods'),
        _preferences = preferences;

  final MethodChannel _channel;
  final PreferencesService? _preferences;

  Future<List<StoreProductInfo>> fetchProducts(List<String> ids) async {
    final result = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'fetchProducts',
      {'productIds': ids},
    );
    return (result ?? const []).map(StoreProductInfo.fromMap).toList();
  }

  Future<StorePurchaseStatus> purchase(String productId) async {
    final status = await _channel.invokeMethod<String>(
      'purchase',
      {'productId': productId},
    );
    final parsed = switch (status) {
      'purchased' => StorePurchaseStatus.purchased,
      'pending' => StorePurchaseStatus.pending,
      'cancelled' => StorePurchaseStatus.cancelled,
      'unverified' => StorePurchaseStatus.unverified,
      _ => StorePurchaseStatus.failed,
    };
    if (parsed == StorePurchaseStatus.purchased) {
      if (_preferences != null) await getActiveEntitlements();
    }
    return parsed;
  }

  Future<List<String>> getActiveEntitlements() async {
    final result =
        await _channel.invokeListMethod<String>('getActiveEntitlements');
    final ids = result ?? const [];
    await _preferences?.setCachedProEntitlement(ids.isNotEmpty);
    return ids;
  }

  void observeEntitlementChanges(void Function()? listener) {
    _channel.setMethodCallHandler(
      listener == null
          ? null
          : (call) async {
              if (call.method == 'entitlementsChanged') listener();
            },
    );
  }

  Future<void> manageSubscriptions() =>
      _channel.invokeMethod<void>('manageSubscriptions');

  Future<void> requestReview() => _channel.invokeMethod<void>('requestReview');

  Future<void> openStandardTerms() =>
      _channel.invokeMethod<void>('openStandardTerms');

  Future<List<String>> restorePurchases() async {
    final result = await _channel.invokeListMethod<String>('restorePurchases');
    final ids = result ?? const [];
    await _preferences?.setCachedProEntitlement(ids.isNotEmpty);
    return ids;
  }
}

final storeKitServiceProvider = Provider<StoreKitService>((ref) {
  return StoreKitService(
    preferences: ref.watch(preferencesServiceProvider),
  );
});
