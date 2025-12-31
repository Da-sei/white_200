import '../models/game_level.dart';
import '../models/tile_data.dart';
import '../constants/game_config.dart';
import 'color_generator.dart';

class GameManager {
  final ColorGenerator _colorGenerator = ColorGenerator();

  /// 新しい問題を生成
  List<TileData> generateNewQuestion(GameLevel level) {
    return _colorGenerator.generateTileSet(level.totalTiles);
  }

  /// 正解判定
  bool checkAnswer(List<TileData> tiles, int selectedIndex) {
    return tiles[selectedIndex].isCorrect;
  }

  /// 次の問題へ進むべきか判定
  bool shouldProceedToNext(int currentQuestion) {
    return currentQuestion < GameConfig.totalQuestions - 1;
  }

  /// ゲーム完了判定
  bool isGameComplete(int currentQuestion) {
    return currentQuestion >= GameConfig.totalQuestions - 1;
  }
}
