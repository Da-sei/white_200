import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdMobService {
  static final AdMobService _instance = AdMobService._internal();
  factory AdMobService() => _instance;
  AdMobService._internal();

  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdReady = false;

  // 広告ユニットID
  static String get interstitialAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-2196054972001278/4247744413';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-2196054972001278/4247744413';
    }
    return '';
  }

  /// AdMobを初期化
  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  /// インタースティシャル広告を読み込む
  void loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialAdReady = true;

          // 広告が閉じられた時の処理
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _isInterstitialAdReady = false;
              // 次の広告を先読み
              loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              print('広告表示エラー: $error');
              ad.dispose();
              _isInterstitialAdReady = false;
              loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          print('広告読み込みエラー: $error');
          _isInterstitialAdReady = false;
          // 再試行
          Future.delayed(const Duration(seconds: 5), () {
            loadInterstitialAd();
          });
        },
      ),
    );
  }

  /// インタースティシャル広告を表示
  Future<void> showInterstitialAd() async {
    if (_isInterstitialAdReady && _interstitialAd != null) {
      await _interstitialAd!.show();
    } else {
      print('広告がまだ準備できていません');
    }
  }

  /// 広告が準備完了しているか
  bool get isInterstitialAdReady => _isInterstitialAdReady;

  /// クリーンアップ
  void dispose() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
    _isInterstitialAdReady = false;
  }
}
