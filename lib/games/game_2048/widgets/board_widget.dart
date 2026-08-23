import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../utils/constants.dart';
import '../providers/game_provider.dart';
import 'tile_widget.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// BOARD WIDGET — 2048 4×4 Grid & Gestures
/// ─────────────────────────────────────────────────────────────────────────────

class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double boardSize =
            constraints.maxWidth < constraints.maxHeight
                ? constraints.maxWidth
                : constraints.maxHeight;

        final double totalSpacing =
            gridPadding * 2 + tileSpacing * (gridSize - 1);
        final double tileSize = (boardSize - totalSpacing) / gridSize;

        return _SwipeDetector(
          child: Container(
            width: boardSize,
            height: boardSize,
            padding: const EdgeInsets.all(gridPadding),
            decoration: BoxDecoration(
              color: boardBackgroundColor,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Stack(
              children: [
                _buildBackgroundGrid(tileSize),
                ..._buildAnimatedTiles(context, tileSize),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackgroundGrid(double tileSize) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(gridSize, (row) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: row < gridSize - 1 ? tileSpacing : 0,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(gridSize, (col) {
              return Padding(
                padding: EdgeInsets.only(
                  right: col < gridSize - 1 ? tileSpacing : 0,
                ),
                child: Container(
                  width: tileSize,
                  height: tileSize,
                  decoration: BoxDecoration(
                    color: emptyTileColor,
                    borderRadius: BorderRadius.circular(tileBorderRadius),
                  ),
                ),
              );
            }),
          ),
        );
      }),
    );
  }

  List<Widget> _buildAnimatedTiles(BuildContext context, double tileSize) {
    final game = context.watch<GameProvider>();
    final tiles = game.tiles;

    return tiles.map((tile) {
      final double left = tile.col * (tileSize + tileSpacing);
      final double top = tile.row * (tileSize + tileSpacing);

      return AnimatedPositioned(
        key: ValueKey(tile.id),
        duration: moveDuration,
        curve: Curves.easeInOut,
        left: left,
        top: top,
        child: TileWidget(
          value: tile.value,
          size: tileSize,
          isNew: tile.isNew,
          isMerged: tile.isMerged,
        ),
      );
    }).toList();
  }
}

class _SwipeDetector extends StatefulWidget {
  final Widget child;

  const _SwipeDetector({required this.child});

  @override
  State<_SwipeDetector> createState() => _SwipeDetectorState();
}

class _SwipeDetectorState extends State<_SwipeDetector> {
  Offset? _startPosition;
  Offset? _lastPosition;

  static const double _swipeThreshold = 20.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) {
        _startPosition = details.localPosition;
        _lastPosition = details.localPosition;
      },
      onPanUpdate: (details) {
        _lastPosition = details.localPosition;
      },
      onPanEnd: (details) {
        if (_startPosition == null || _lastPosition == null) return;

        final Offset delta = _lastPosition! - _startPosition!;
        final double dx = delta.dx;
        final double dy = delta.dy;

        if (dx.abs() < _swipeThreshold && dy.abs() < _swipeThreshold) {
          _startPosition = null;
          _lastPosition = null;
          return;
        }

        final game = context.read<GameProvider>();

        if (dx.abs() > dy.abs()) {
          game.move(dx > 0 ? Direction.right : Direction.left);
        } else {
          game.move(dy > 0 ? Direction.down : Direction.up);
        }

        _startPosition = null;
        _lastPosition = null;
      },
      behavior: HitTestBehavior.opaque,
      child: widget.child,
    );
  }
}
