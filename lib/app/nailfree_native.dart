import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class NailFreeNative {
  static const channel = MethodChannel('dev.nailfree/app');
  static const reminderId = 'c491aef5-2d3e-45bd-a382-d39d43cf06ca';

  static bool get available =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
}
