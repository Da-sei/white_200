import 'dart:io';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';

class TrackingService {
  /// App Tracking Transparencyの許可をリクエスト（iOS/iPadOS専用）
  static Future<void> requestPermission() async {
    if (!Platform.isIOS) {
      print('[Tracking] Not iOS/iPadOS - skipping ATT request');
      return;
    }

    try {
      // 現在のステータスを確認
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      print('[Tracking] Current status: $status');

      // まだ尋ねていない場合のみリクエスト
      if (status == TrackingStatus.notDetermined) {
        print('[Tracking] Requesting ATT permission...');
        final result = await AppTrackingTransparency.requestTrackingAuthorization();
        print('[Tracking] ATT result: $result');
      } else {
        print('[Tracking] ATT already determined: $status');
      }
    } catch (e) {
      print('[Tracking] Error requesting permission: $e');
    }
  }

  /// トラッキング許可状態を確認
  static Future<bool> hasPermission() async {
    if (!Platform.isIOS) return true;

    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      print('[Tracking] Permission check - status: $status');
      return status == TrackingStatus.authorized;
    } catch (e) {
      print('[Tracking] Error checking permission: $e');
      return false;
    }
  }
}
