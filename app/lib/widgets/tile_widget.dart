import 'package:flutter/material.dart';
import '../models/tile_data.dart';
import '../constants/colors.dart';

class TileWidget extends StatefulWidget {
  final TileData tile;
  final VoidCallback? onTap;

  const TileWidget({super.key, required this.tile, this.onTap});

  @override
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Container(
          decoration: BoxDecoration(
            color: widget.tile.color,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withOpacity(_isPressed ? 0.1 : 0.2),
                blurRadius: _isPressed ? 4 : 8,
                offset: Offset(0, _isPressed ? 2 : 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(_isPressed ? 0.03 : 0.05),
                blurRadius: _isPressed ? 8 : 12,
                offset: Offset(0, _isPressed ? 4 : 6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
