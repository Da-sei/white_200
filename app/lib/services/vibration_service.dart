import 'package:vibration/vibration.dart';

class VibrationService {
  /// 不正解時のバイブレーション
  Future<void> vibrateOnWrongAnswer() async {
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 100);
      }
    } catch (e) {
      // バイブレーション非対応端末でもエラーを出さない
      print('Vibration not supported: $e');
    }
  }

  /// バイブレーションキャンセル
  Future<void> cancel() async {
    try {
      await Vibration.cancel();
    } catch (e) {
      print('Vibration cancel failed: $e');
    }
  }
}
