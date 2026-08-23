import 'dart:math';
import '../models/caro_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO SMART AI — Heuristic Pattern Evaluation Engine
/// ─────────────────────────────────────────────────────────────────────────────

class CaroAI {
  static const int _boardSize = 15;
  final Random _random = Random();

  static const List<List<int>> _directions = [
    [0, 1], // Horizontal
    [1, 0], // Vertical
    [1, 1], // Diagonal ↘
    [1, -1], // Diagonal ↗
  ];

  static const List<int> _attackScores = [0, 4, 30, 400, 5000, 100000];
  static const List<int> _defenseScores = [0, 2, 20, 250, 3500, 80000];

  CaroPosition? findBestMove({
    required List<List<CaroPiece>> board,
    required CaroPiece aiPiece,
    required CaroDifficulty difficulty,
  }) {
    final humanPiece = aiPiece == CaroPiece.o ? CaroPiece.x : CaroPiece.o;

    final candidates = _getCandidates(board);
    if (candidates.isEmpty) {
      return const CaroPosition(_boardSize ~/ 2, _boardSize ~/ 2);
    }

    CaroPosition? bestMove;
    int maxScore = -1;

    for (final pos in candidates) {
      int attackScore = _evaluatePosition(board, pos, aiPiece, _attackScores);
      int defenseScore = _evaluatePosition(board, pos, humanPiece, _defenseScores);

      int totalScore = 0;
      switch (difficulty) {
        case CaroDifficulty.easy:
          totalScore = (attackScore * 0.7 + defenseScore * 0.5).toInt() +
              _random.nextInt(30);
          break;
        case CaroDifficulty.medium:
          totalScore = (attackScore * 1.0 + defenseScore * 1.1).toInt() +
              _random.nextInt(10);
          break;
        case CaroDifficulty.hard:
          if (attackScore >= _attackScores[5]) {
            return pos;
          }
          if (defenseScore >= _defenseScores[5] || defenseScore >= _defenseScores[4]) {
            defenseScore = (defenseScore * 1.5).toInt();
          }
          totalScore = attackScore + (defenseScore * 1.2).toInt();
          break;
      }

      if (totalScore > maxScore) {
        maxScore = totalScore;
        bestMove = pos;
      }
    }

    return bestMove ?? candidates[_random.nextInt(candidates.length)];
  }

  List<CaroPosition> _getCandidates(List<List<CaroPiece>> board) {
    final Set<CaroPosition> candidates = {};

    for (int r = 0; r < _boardSize; r++) {
      for (int c = 0; c < _boardSize; c++) {
        if (board[r][c] != CaroPiece.none) {
          for (int dr = -2; dr <= 2; dr++) {
            for (int dc = -2; dc <= 2; dc++) {
              int nr = r + dr;
              int nc = c + dc;
              if (nr >= 0 && nr < _boardSize && nc >= 0 && nc < _boardSize) {
                if (board[nr][nc] == CaroPiece.none) {
                  candidates.add(CaroPosition(nr, nc));
                }
              }
            }
          }
        }
      }
    }

    return candidates.toList();
  }

  int _evaluatePosition(
    List<List<CaroPiece>> board,
    CaroPosition pos,
    CaroPiece piece,
    List<int> scoreTable,
  ) {
    int totalScore = 0;

    for (final dir in _directions) {
      int dr = dir[0];
      int dc = dir[1];

      int count = 1;
      int openEnds = 0;

      int r = pos.row + dr;
      int c = pos.col + dc;
      while (r >= 0 && r < _boardSize && c >= 0 && c < _boardSize && board[r][c] == piece) {
        count++;
        r += dr;
        c += dc;
      }
      if (r >= 0 && r < _boardSize && c >= 0 && c < _boardSize && board[r][c] == CaroPiece.none) {
        openEnds++;
      }

      r = pos.row - dr;
      c = pos.col - dc;
      while (r >= 0 && r < _boardSize && c >= 0 && c < _boardSize && board[r][c] == piece) {
        count++;
        r -= dr;
        c -= dc;
      }
      if (r >= 0 && r < _boardSize && c >= 0 && c < _boardSize && board[r][c] == CaroPiece.none) {
        openEnds++;
      }

      if (count >= 5) {
        totalScore += scoreTable[5];
      } else if (count == 4) {
        if (openEnds == 2) {
          totalScore += scoreTable[4] * 2;
        } else if (openEnds == 1) {
          totalScore += scoreTable[4];
        }
      } else if (count == 3) {
        if (openEnds == 2) {
          totalScore += scoreTable[3] * 2;
        } else if (openEnds == 1) {
          totalScore += scoreTable[3];
        }
      } else if (count == 2) {
        if (openEnds == 2) {
          totalScore += scoreTable[2] * 2;
        } else if (openEnds == 1) {
          totalScore += scoreTable[2];
        }
      } else if (count == 1 && openEnds > 0) {
        totalScore += scoreTable[1];
      }
    }

    return totalScore;
  }
}
