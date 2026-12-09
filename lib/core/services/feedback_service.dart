import 'package:flutter/services.dart';

/// Provides offline haptic/vibration feedback for scan events.
abstract final class FeedbackService {
  static const MethodChannel _channel = MethodChannel(
    'com.lumencode.qrscanner/feedback',
  );

  static Future<void> triggerScanFeedback({required bool vibrate}) async {
    if (!vibrate) return;
    try {
      await _channel.invokeMethod<void>('vibrate');
    } catch (_) {
      await HapticFeedback.heavyImpact();
    }
  }
}
