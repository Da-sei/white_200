import 'package:flutter/material.dart';
import '../models/game_level.dart';
import '../widgets/custom_button.dart';
import '../constants/colors.dart';
import '../constants/dimensions.dart';
import '../services/tracking_service.dart';
import '../services/admob_service.dart';
import 'game_screen.dart';
import 'rules_screen.dart';

class TitleScreen extends StatefulWidget {
  const TitleScreen({super.key});

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _hasRequestedTracking = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
          ),
        );

    _animationController.forward();

    // ATTリクエストを確実に実行（iPadOS対応）
    _requestTrackingPermission();
  }

  Future<void> _requestTrackingPermission() async {
    if (_hasRequestedTracking) return;

    // UIが完全に表示されるまで待機（iPadOSで確実に動作させるため）
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;
    _hasRequestedTracking = true;

    print('[TitleScreen] Requesting tracking permission...');
    await TrackingService.requestPermission();
    print('[TitleScreen] Tracking permission request completed');

    // 広告の初期化
    if (mounted) {
      print('[TitleScreen] Initializing ads...');
      AdMobService().loadInterstitialAd();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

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
                // ゲームタイトル
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        // 装飾ライン（上）
                        Container(
                          width: 80,
                          height: 3,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppColors.accent,
                                Colors.transparent,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 32),
                        // タイトル画像
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white,
                                AppColors.backgroundGradientStart,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.accent,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.accent.withOpacity(0.3),
                                blurRadius: 24,
                                spreadRadius: 0,
                                offset: const Offset(0, 8),
                              ),
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.1),
                                blurRadius: 40,
                                spreadRadius: 0,
                                offset: const Offset(0, 16),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // タイトル画像
                              Image.asset(
                                'assets/images/title.png',
                                width: 200,
                                height: 200,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 16),
                              // タイトルテキスト
                              Text(
                                '白は200色あるらしい',
                                style: TextStyle(
                                  fontSize: AppDimensions.fontSizeSubtitle,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                  letterSpacing: 3.0,
                                  height: 1.5,
                                  shadows: [
                                    Shadow(
                                      color: AppColors.accent.withOpacity(0.3),
                                      offset: const Offset(0, 2),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        // 装飾ライン（下）
                        Container(
                          width: 60,
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppColors.accent,
                                Colors.transparent,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '微妙な色の違いを見つけよう',
                          style: TextStyle(
                            fontSize: AppDimensions.fontSizeSmall,
                            color: AppColors.primary.withOpacity(0.7),
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingXxl),
                // レベル選択ボタン
                CustomButton(
                  text: 'レベル1 (2×2)',
                  onPressed: () => _startGame(context, GameLevel.level1),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                CustomButton(
                  text: 'レベル2 (5×5)',
                  onPressed: () => _startGame(context, GameLevel.level2),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                CustomButton(
                  text: 'レベル3 (8×8)',
                  onPressed: () => _startGame(context, GameLevel.level3),
                ),
                const SizedBox(height: AppDimensions.spacingXl),
                // ルール説明ボタン
                TextButton(
                  onPressed: () => _showRules(context),
                  child: const Text(
                    'ルール説明',
                    style: TextStyle(
                      fontSize: AppDimensions.fontSizeBody,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _startGame(BuildContext context, GameLevel level) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => GameScreen(level: level)));
  }

  void _showRules(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const RulesScreen()));
  }
}
