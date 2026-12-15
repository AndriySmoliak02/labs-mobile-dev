import 'package:flutter/services.dart';

class NativeFlashlightService {
  static const MethodChannel _channel = MethodChannel(
    'home.security/flashlight',
  );

  Future<bool> setEnabled(bool enabled) async {
    final result = await _channel.invokeMethod<bool>(
      'setFlashlight',
      <String, Object?>{'enabled': enabled},
    );
    return result ?? false;
  }
}
