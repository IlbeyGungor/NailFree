import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StoreKitService {
  StoreKitService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('com.app.storekit2/methods');

  final MethodChannel _channel;

  Future<List<Map<String, dynamic>>> fetchProducts(List<String> ids) async {
    final result = await _channel.invokeListMethod<Map<Object?, Object?>>(
      'fetchProducts',
      {'productIds': ids},
    );
    return (result ?? const [])
        .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
        .toList();
  }

  Future<bool> purchase(String productId) async {
    final ok = await _channel.invokeMethod<bool>(
      'purchase',
      {'productId': productId},
    );
    return ok ?? false;
  }

  Future<List<String>> restorePurchases() async {
    final result =
        await _channel.invokeListMethod<String>('restorePurchases');
    return result ?? const [];
  }
}

final storeKitServiceProvider =
    Provider<StoreKitService>((ref) => StoreKitService());
