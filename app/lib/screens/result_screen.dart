import 'package:flutter/material.dart';
import '../models/game_level.dart';
import '../widgets/custom_button.dart';
import '../constants/colors.dart';
import '../constants/dimensions.dart';
import '../services/admob_service.dart';
import 'game_screen.dart';
import 'title_screen.dart';

class ResultScreen extends StatelessWidget {
  final Duration clearTime;
  final int missCount;
  final GameLevel level;

  const ResultScreen({
    super.key,
    required this.clearTime,
    required this.missCount,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.backgroundGradientStart,
              AppColors.backgroundGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingLg,
            ),
            child: Column(
              children: [
                const Spacer(flex: 2),
                // タイトル
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.accent, AppColors.accentLight],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.accent, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.4),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.primary,
                        size: 32,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'クリア！',
                        style: TextStyle(
                          fontSize: AppDimensions.fontSizeTitle,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                          letterSpacing: 2.0,
                          shadows: [
                            Shadow(
                              color: Colors.white,
                              offset: Offset(0, 1),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXxl),
                // 結果カード
                Container(
                  padding: const EdgeInsets.all(AppDimensions.spacingXl),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, Color(0xFFFFFBF0)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: AppColors.accent, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.3),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.1),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // クリアタイム
                      const Text(
                        'クリアタイム',
                        style: TextStyle(
                          fontSize: AppDimensions.fontSizeBody,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.1),
                              AppColors.primary.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          '${_formatTime(clearTime)}秒',
                          style: const TextStyle(
                            fontSize: 52.0,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingLg),
                      // ミス回数
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.error.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: AppColors.error,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'ミス: $missCount回',
                            style: const TextStyle(
                              fontSize: AppDimensions.fontSizeSubtitle,
                              fontWeight: FontWeight.bold,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXxl),
                // ボタン
                CustomButton(
                  text: 'もう一度プレイ',
                  onPressed: () => _playAgain(context),
                  color: AppColors.success,
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                CustomButton(
                  text: 'タイトルに戻る',
                  onPressed: () => _returnToTitle(context),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(Duration duration) {
    final seconds = duration.inMilliseconds / 1000;
    return seconds.toStringAsFixed(2);
  }

  void _playAgain(BuildContext context) {
    // 次の広告を先読み
    AdMobService().loadInterstitialAd();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => GameScreen(level: level)),
    );
  }

  void _returnToTitle(BuildContext context) {
    // 次の広告を先読み
    AdMobService().loadInterstitialAd();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const TitleScreen()),
      (route) => false,
    );
  }
}
