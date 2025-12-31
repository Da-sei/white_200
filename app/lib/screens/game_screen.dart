import 'package:flutter/material.dart';
import '../models/game_level.dart';
import '../models/game_state.dart';
import '../models/tile_data.dart';
import '../services/game_manager.dart';
import '../services/vibration_service.dart';
import '../services/admob_service.dart';
import '../widgets/tile_grid.dart';
import '../widgets/feedback_overlay.dart';
import '../constants/colors.dart';
import '../constants/dimensions.dart';
import '../constants/game_config.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final GameLevel level;

  const GameScreen({super.key, required this.level});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _gameState;
  late List<TileData> _currentTiles;
  bool _isShowingFeedback = false;
  bool _isTapEnabled = true;
  bool _isCorrectAnswer = false;

  final GameManager _gameManager = GameManager();
  final VibrationService _vibrationService = VibrationService();

  @override
  void initState() {
    super.initState();
    _gameState = GameState(
      selectedLevel: widget.level,
      startTime: DateTime.now(),
    );
    _generateNewQuestion();
  }

  void _generateNewQuestion() {
    setState(() {
      _currentTiles = _gameManager.generateNewQuestion(
        _gameState.selectedLevel,
      );
    });
  }

  Future<void> _onTileTap(int index) async {
    if (!_isTapEnabled || _isShowingFeedback) return;

    setState(() => _isTapEnabled = false);

    final isCorrect = _gameManager.checkAnswer(_currentTiles, index);

    if (isCorrect) {
      await _handleCorrectAnswer();
    } else {
      await _handleWrongAnswer();
    }

    setState(() => _isTapEnabled = true);
  }

  Future<void> _handleCorrectAnswer() async {
    setState(() {
      _isShowingFeedback = true;
      _isCorrectAnswer = true;
    });

    // ○マークを1秒表示
    await Future.delayed(Duration(milliseconds: GameConfig.feedbackDurationMs));

    setState(() => _isShowingFeedback = false);

    // 次の問題へ or 結果画面へ
    if (_gameManager.shouldProceedToNext(_gameState.currentQuestion)) {
      setState(() {
        _gameState = _gameState.copyWith(
          currentQuestion: _gameState.currentQuestion + 1,
        );
      });
      _generateNewQuestion();
    } else {
      _navigateToResult();
    }
  }

  Future<void> _handleWrongAnswer() async {
    setState(() {
      _isShowingFeedback = true;
      _isCorrectAnswer = false;
      _gameState = _gameState.copyWith(missCount: _gameState.missCount + 1);
    });

    // バイブレーション
    await _vibrationService.vibrateOnWrongAnswer();

    // ×マークを1秒表示
    await Future.delayed(Duration(milliseconds: GameConfig.feedbackDurationMs));

    setState(() => _isShowingFeedback = false);
  }

  void _navigateToResult() async {
    // 広告を表示
    await AdMobService().showInterstitialAd();

    // 広告表示後、少し待ってから結果画面へ
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          clearTime: _gameState.elapsedTime!,
          missCount: _gameState.missCount,
          level: _gameState.selectedLevel,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _vibrationService.cancel();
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
          child: Stack(
            children: [
              Column(
                children: [
                  // ヘッダー情報
                  Container(
                    margin: const EdgeInsets.all(AppDimensions.spacingMd),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingMd,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.white, Color(0xFFFFFBF0)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.accent, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.2),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.primary,
                                        AppColors.primaryLight,
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(
                                          0.3,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.star_rounded,
                                    color: AppColors.accent,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '${_gameState.currentQuestion + 1}/${GameConfig.totalQuestions}',
                                  style: const TextStyle(
                                    fontSize: AppDimensions.fontSizeHeading,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.error,
                                        AppColors.error.withOpacity(0.8),
                                      ],
                                    ),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.error.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${_gameState.missCount}',
                                  style: const TextStyle(
                                    fontSize: AppDimensions.fontSizeHeading,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.error,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // エレガントなプログレスバー
                        Stack(
                          children: [
                            Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: AppColors.accent.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value:
                                    (_gameState.currentQuestion + 1) /
                                    GameConfig.totalQuestions,
                                minHeight: 8,
                                backgroundColor: Colors.transparent,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // タイルグリッド
                  Expanded(
                    child: Center(
                      child: TileGrid(
                        tiles: _currentTiles,
                        gridSize: _gameState.selectedLevel.gridSize,
                        onTileTap: _onTileTap,
                        enabled: _isTapEnabled && !_isShowingFeedback,
                      ),
                    ),
                  ),
                ],
              ),
              // フィードバックオーバーレイ
              FeedbackOverlay(
                isVisible: _isShowingFeedback,
                isCorrect: _isCorrectAnswer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
