import 'package:flutter/material.dart';
import '../models/tile_data.dart';
import '../constants/dimensions.dart';
import 'tile_widget.dart';

class TileGrid extends StatelessWidget {
  final List<TileData> tiles;
  final int gridSize;
  final Function(int) onTileTap;
  final bool enabled;

  const TileGrid({
    super.key,
    required this.tiles,
    required this.gridSize,
    required this.onTileTap,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.0,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingLg),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gridSize,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
          ),
          itemCount: tiles.length,
          itemBuilder: (context, index) {
            return TileWidget(
              tile: tiles[index],
              onTap: enabled ? () => onTileTap(index) : null,
            );
          },
        ),
      ),
    );
  }
}
