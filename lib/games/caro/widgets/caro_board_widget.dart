import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/caro_model.dart';
import '../providers/caro_provider.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO BOARD WIDGET — 15x15 Interactive Zoomable Grid
/// ─────────────────────────────────────────────────────────────────────────────

class CaroBoardWidget extends StatefulWidget {
  const CaroBoardWidget({super.key});

  @override
  State<CaroBoardWidget> createState() => _CaroBoardWidgetState();
}

class _CaroBoardWidgetState extends State<CaroBoardWidget> {
  final TransformationController _transformController = TransformationController();

  static const double _cellSize = 38.0;
  static const int _gridSize = CaroProvider.boardSize;
  static const double _boardDimension = _cellSize * _gridSize;

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final caro = context.watch<CaroProvider>();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3EDE2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4C5B0), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return InteractiveViewer(
            transformationController: _transformController,
            boundaryMargin: const EdgeInsets.all(40),
            minScale: 0.7,
            maxScale: 2.5,
            constrained: false,
            child: SizedBox(
              width: _boardDimension,
              height: _boardDimension,
              child: Stack(
                children: [
                  CustomPaint(
                    size: const Size(_boardDimension, _boardDimension),
                    painter: _CaroGridPainter(
                      cellSize: _cellSize,
                      gridSize: _gridSize,
                    ),
                  ),
                  Positioned.fill(
                    child: Column(
                      children: List.generate(_gridSize, (r) {
                        return Row(
                          children: List.generate(_gridSize, (c) {
                            final piece = caro.board[r][c];
                            final isLast = caro.lastMove?.row == r && caro.lastMove?.col == c;
                            final isWinning = caro.winResult?.winningLine.contains(CaroPosition(r, c)) ?? false;

                            return GestureDetector(
                              onTap: () => caro.makeMove(r, c),
                              behavior: HitTestBehavior.opaque,
                              child: Container(
                                width: _cellSize,
                                height: _cellSize,
                                alignment: Alignment.center,
                                child: _buildPiece(piece, isLast, isWinning),
                              ),
                            );
                          }),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPiece(CaroPiece piece, bool isLast, bool isWinning) {
    if (piece == CaroPiece.none) {
      return const SizedBox.shrink();
    }

    final isX = piece == CaroPiece.x;
    final primaryColor = isX ? const Color(0xFF2E66FF) : const Color(0xFFFF4838);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isWinning)
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFD700).withValues(alpha: 0.6),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              if (isLast && !isWinning)
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                ),
              isX
                  ? CustomPaint(
                      size: const Size(20, 20),
                      painter: _XPiecePainter(color: primaryColor),
                    )
                  : CustomPaint(
                      size: const Size(20, 20),
                      painter: _OPiecePainter(color: primaryColor),
                    ),
            ],
          ),
        );
      },
    );
  }
}

class _CaroGridPainter extends CustomPainter {
  final double cellSize;
  final int gridSize;

  _CaroGridPainter({required this.cellSize, required this.gridSize});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFFC4B39B)
      ..strokeWidth = 1.0;

    final borderPaint = Paint()
      ..color = const Color(0xFF9F8B70)
      ..strokeWidth = 2.0;

    final double offset = cellSize / 2;
    final double end = (gridSize - 1) * cellSize + offset;

    for (int i = 0; i < gridSize; i++) {
      final double pos = i * cellSize + offset;
      canvas.drawLine(Offset(offset, pos), Offset(end, pos), linePaint);
      canvas.drawLine(Offset(pos, offset), Offset(pos, end), linePaint);
    }

    canvas.drawRect(
      Rect.fromLTRB(offset, offset, end, end),
      borderPaint..style = PaintingStyle.stroke,
    );

    final dotPaint = Paint()
      ..color = const Color(0xFF6D5D48)
      ..style = PaintingStyle.fill;

    final starCoords = [
      const Offset(3, 3),
      const Offset(3, 11),
      const Offset(7, 7),
      const Offset(11, 3),
      const Offset(11, 11),
    ];

    for (final coord in starCoords) {
      final double cx = coord.dx * cellSize + offset;
      final double cy = coord.dy * cellSize + offset;
      canvas.drawCircle(Offset(cx, cy), 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CaroGridPainter oldDelegate) => false;
}

class _XPiecePainter extends CustomPainter {
  final Color color;
  _XPiecePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round;

    final double pad = size.width * 0.15;
    canvas.drawLine(
      Offset(pad, pad),
      Offset(size.width - pad, size.height - pad),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - pad, pad),
      Offset(pad, size.height - pad),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _XPiecePainter oldDelegate) => oldDelegate.color != color;
}

class _OPiecePainter extends CustomPainter {
  final Color color;
  _OPiecePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.6
      ..style = PaintingStyle.stroke;

    final double radius = (size.width * 0.75) / 2;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      radius,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _OPiecePainter oldDelegate) => oldDelegate.color != color;
}
