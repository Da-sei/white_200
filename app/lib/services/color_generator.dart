import 'dart:math';
import 'package:flutter/material.dart';
import '../models/tile_data.dart';
import '../constants/game_config.dart';

class ColorGenerator {
  final Random _random = Random();

  /// ベース白色を生成
  Color generateBaseWhite() {
    final r =
        GameConfig.baseColorMin +
        _random.nextInt(GameConfig.baseColorMax - GameConfig.baseColorMin + 1);
    final g =
        GameConfig.baseColorMin +
        _random.nextInt(GameConfig.baseColorMax - GameConfig.baseColorMin + 1);
    final b =
        GameConfig.baseColorMin +
        _random.nextInt(GameConfig.baseColorMax - GameConfig.baseColorMin + 1);
    return Color.fromRGBO(r, g, b, 1.0);
  }

  /// 異なる白色を生成
  Color generateDifferentWhite(Color baseColor) {
    final diff =
        GameConfig.colorDiffMin +
        _random.nextInt(GameConfig.colorDiffMax - GameConfig.colorDiffMin + 1);
    final direction = _random.nextBool() ? 1 : -1;

    final r = _clamp(baseColor.red + (diff * direction));
    final g = _clamp(baseColor.green + (diff * direction));
    final b = _clamp(baseColor.blue + (diff * direction));

    return Color.fromRGBO(r, g, b, 1.0);
  }

  int _clamp(int value) {
    return value.clamp(GameConfig.colorClampMin, GameConfig.colorClampMax);
  }

  /// タイルセットを生成
  List<TileData> generateTileSet(int totalTiles) {
    final baseColor = generateBaseWhite();
    final diffColor = generateDifferentWhite(baseColor);
    final correctIndex = _random.nextInt(totalTiles);

    return List.generate(totalTiles, (index) {
      return TileData(
        index: index,
        color: index == correctIndex ? diffColor : baseColor,
        isCorrect: index == correctIndex,
      );
    });
  }
}
