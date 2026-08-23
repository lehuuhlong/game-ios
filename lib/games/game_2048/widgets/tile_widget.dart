import 'package:flutter/material.dart';
import '../../../utils/constants.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// TILE WIDGET — Renders a single animated tile.
/// ─────────────────────────────────────────────────────────────────────────────

class TileWidget extends StatefulWidget {
  final int value;
  final double size;
  final bool isNew;
  final bool isMerged;

  const TileWidget({
    super.key,
    required this.value,
    required this.size,
    this.isNew = false,
    this.isMerged = false,
  });

  @override
  State<TileWidget> createState() => _TileWidgetState();
}

class _TileWidgetState extends State<TileWidget>
    with TickerProviderStateMixin {
  late AnimationController _spawnController;
  late AnimationController _mergeController;
  late Animation<double> _spawnAnimation;
  late Animation<double> _mergeAnimation;

  @override
  void initState() {
    super.initState();

    _spawnController = AnimationController(
      duration: spawnDuration,
      vsync: this,
    );
    _spawnAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _spawnController, curve: Curves.easeOutBack),
    );

    _mergeController = AnimationController(
      duration: mergeDuration,
      vsync: this,
    );
    _mergeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 50),
    ]).animate(
      CurvedAnimation(parent: _mergeController, curve: Curves.easeInOut),
    );

    if (widget.isNew) {
      _spawnController.forward();
    }
    if (widget.isMerged) {
      _mergeController.forward();
    }
  }

  @override
  void didUpdateWidget(TileWidget oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isNew && !oldWidget.isNew) {
      _spawnController.forward(from: 0.0);
    }

    if (widget.isMerged && !oldWidget.isMerged) {
      _mergeController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _spawnController.dispose();
    _mergeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_spawnController, _mergeController]),
      builder: (context, child) {
        double scale = 1.0;
        if (widget.isNew) {
          scale = _spawnAnimation.value;
        } else if (widget.isMerged) {
          scale = _mergeAnimation.value;
        }

        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: _buildTileContent(),
    );
  }

  Widget _buildTileContent() {
    final Color bgColor = getTileColor(widget.value);
    final Color textColor = getTileTextColor(widget.value);
    final double fontSize = getTileFontSize(widget.value, widget.size);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(tileBorderRadius),
        boxShadow: [
          BoxShadow(
            color: bgColor.withValues(alpha: 0.4),
            blurRadius: widget.value >= 128 ? 12 : 4,
            spreadRadius: widget.value >= 128 ? 2 : 0,
          ),
        ],
      ),
      child: Center(
        child: Text(
          '${widget.value}',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: textColor,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}
