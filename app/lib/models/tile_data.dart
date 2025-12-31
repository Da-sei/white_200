import 'package:flutter/material.dart';

class TileData {
  final int index;
  final Color color;
  final bool isCorrect;

  const TileData({
    required this.index,
    required this.color,
    required this.isCorrect,
  });
}
