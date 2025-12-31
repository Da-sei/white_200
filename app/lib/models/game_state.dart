import 'game_level.dart';

class GameState {
  final int currentQuestion;
  final int missCount;
  final DateTime? startTime;
  final GameLevel selectedLevel;

  GameState({
    this.currentQuestion = 0,
    this.missCount = 0,
    this.startTime,
    required this.selectedLevel,
  });

  GameState copyWith({
    int? currentQuestion,
    int? missCount,
    DateTime? startTime,
    GameLevel? selectedLevel,
  }) {
    return GameState(
      currentQuestion: currentQuestion ?? this.currentQuestion,
      missCount: missCount ?? this.missCount,
      startTime: startTime ?? this.startTime,
      selectedLevel: selectedLevel ?? this.selectedLevel,
    );
  }

  bool get isGameComplete => currentQuestion >= 5;

  Duration? get elapsedTime =>
      startTime != null ? DateTime.now().difference(startTime!) : null;
}
