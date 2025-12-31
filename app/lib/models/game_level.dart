enum GameLevel {
  level1(gridSize: 2, displayName: 'レベル1'),
  level2(gridSize: 5, displayName: 'レベル2'),
  level3(gridSize: 8, displayName: 'レベル3');

  final int gridSize;
  final String displayName;

  const GameLevel({required this.gridSize, required this.displayName});

  int get totalTiles => gridSize * gridSize;
}
