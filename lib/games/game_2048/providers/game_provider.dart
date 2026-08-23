import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../utils/constants.dart';
import '../models/tile_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// GAME PROVIDER — 2048 Logic, State & Scoring
/// ─────────────────────────────────────────────────────────────────────────────

enum Direction { up, down, left, right }

enum GameState { playing, won, lost }

class GameProvider extends ChangeNotifier {
  List<TileModel> _tiles = [];
  int _score = 0;
  int _bestScore = 0;
  GameState _state = GameState.playing;
  bool _keepPlaying = false;
  bool _isAnimating = false;

  final Random _random = Random();

  List<TileModel> get tiles => List.unmodifiable(_tiles);
  int get score => _score;
  int get bestScore => _bestScore;
  GameState get state => _state;
  bool get keepPlaying => _keepPlaying;
  bool get isAnimating => _isAnimating;
  bool get isGameOver => _state == GameState.lost;
  bool get hasWon => _state == GameState.won && !_keepPlaying;

  GameProvider() {
    _loadBestScore().then((_) => newGame());
  }

  void newGame() {
    TileModel.resetIdCounter();
    _tiles = [];
    _score = 0;
    _state = GameState.playing;
    _keepPlaying = false;
    _isAnimating = false;

    _spawnTile();
    _spawnTile();

    notifyListeners();
  }

  void continueAfterWin() {
    _keepPlaying = true;
    _state = GameState.playing;
    notifyListeners();
  }

  bool move(Direction direction) {
    if (_isAnimating) return false;
    if (_state == GameState.lost) return false;
    if (_state == GameState.won && !_keepPlaying) return false;

    for (final tile in _tiles) {
      tile.isNew = false;
      tile.isMerged = false;
      tile.previousRow = null;
      tile.previousCol = null;
    }

    bool moved = false;

    switch (direction) {
      case Direction.left:
        moved = _moveHorizontal(leftToRight: true);
        break;
      case Direction.right:
        moved = _moveHorizontal(leftToRight: false);
        break;
      case Direction.up:
        moved = _moveVertical(topToBottom: true);
        break;
      case Direction.down:
        moved = _moveVertical(topToBottom: false);
        break;
    }

    if (moved) {
      _isAnimating = true;
      HapticFeedback.lightImpact();
      notifyListeners();

      Future.delayed(moveDuration, () {
        _spawnTile();
        _checkEndConditions();
        _isAnimating = false;
        notifyListeners();
      });
    }

    return moved;
  }

  bool _moveHorizontal({required bool leftToRight}) {
    bool moved = false;

    for (int row = 0; row < gridSize; row++) {
      List<TileModel> rowTiles = _tiles
          .where((t) => t.row == row)
          .toList()
        ..sort((a, b) => leftToRight
            ? a.col.compareTo(b.col)
            : b.col.compareTo(a.col));

      List<int> originalCols = rowTiles.map((t) => t.col).toList();
      int originalCount = rowTiles.length;

      List<TileModel> merged = _slideAndMerge(rowTiles);

      for (int i = 0; i < merged.length; i++) {
        int newCol = leftToRight ? i : (gridSize - 1 - i);
        merged[i].col = newCol;
      }

      if (merged.length != originalCount) {
        moved = true;
      } else {
        for (int i = 0; i < merged.length; i++) {
          if (merged[i].col != originalCols[i]) {
            moved = true;
            break;
          }
        }
      }
    }

    return moved;
  }

  bool _moveVertical({required bool topToBottom}) {
    bool moved = false;

    for (int col = 0; col < gridSize; col++) {
      List<TileModel> colTiles = _tiles
          .where((t) => t.col == col)
          .toList()
        ..sort((a, b) => topToBottom
            ? a.row.compareTo(b.row)
            : b.row.compareTo(a.row));

      List<int> originalRows = colTiles.map((t) => t.row).toList();
      int originalCount = colTiles.length;

      List<TileModel> merged = _slideAndMerge(colTiles);

      for (int i = 0; i < merged.length; i++) {
        int newRow = topToBottom ? i : (gridSize - 1 - i);
        merged[i].row = newRow;
      }

      if (merged.length != originalCount) {
        moved = true;
      } else {
        for (int i = 0; i < merged.length; i++) {
          if (merged[i].row != originalRows[i]) {
            moved = true;
            break;
          }
        }
      }
    }

    return moved;
  }

  List<TileModel> _slideAndMerge(List<TileModel> line) {
    if (line.isEmpty) return [];

    for (final tile in line) {
      tile.previousRow = tile.row;
      tile.previousCol = tile.col;
    }

    List<TileModel> result = [];
    int i = 0;

    while (i < line.length) {
      if (i + 1 < line.length && line[i].value == line[i + 1].value) {
        TileModel kept = line[i];
        TileModel consumed = line[i + 1];

        kept.value *= 2;
        kept.isMerged = true;
        _score += kept.value;
        HapticFeedback.mediumImpact();

        if (_score > _bestScore) {
          _bestScore = _score;
          _saveBestScore();
        }

        result.add(kept);
        _tiles.remove(consumed);
        i += 2;
      } else {
        result.add(line[i]);
        i += 1;
      }
    }

    return result;
  }

  void _spawnTile() {
    List<_Cell> empties = _getEmptyCells();
    if (empties.isEmpty) return;

    _Cell cell = empties[_random.nextInt(empties.length)];
    int value = _random.nextDouble() < 0.9 ? 2 : 4;

    _tiles.add(TileModel(
      value: value,
      row: cell.row,
      col: cell.col,
      isNew: true,
    ));
  }

  List<_Cell> _getEmptyCells() {
    Set<String> occupied =
        _tiles.map((t) => '${t.row},${t.col}').toSet();

    List<_Cell> empties = [];
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (!occupied.contains('$r,$c')) {
          empties.add(_Cell(r, c));
        }
      }
    }
    return empties;
  }

  void _checkEndConditions() {
    if (!_keepPlaying && _tiles.any((t) => t.value >= 2048)) {
      _state = GameState.won;
      HapticFeedback.heavyImpact();
      return;
    }

    if (_getEmptyCells().isEmpty && !_hasValidMoves()) {
      _state = GameState.lost;
      HapticFeedback.vibrate();
    }
  }

  bool _hasValidMoves() {
    for (final tile in _tiles) {
      TileModel? right = _tileAt(tile.row, tile.col + 1);
      if (right != null && right.value == tile.value) return true;
      TileModel? below = _tileAt(tile.row + 1, tile.col);
      if (below != null && below.value == tile.value) return true;
    }
    return false;
  }

  TileModel? _tileAt(int row, int col) {
    for (final t in _tiles) {
      if (t.row == row && t.col == col) return t;
    }
    return null;
  }

  Future<void> _loadBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _bestScore = prefs.getInt('best_score_2048') ?? 0;
    } catch (_) {
      _bestScore = 0;
    }
  }

  Future<void> _saveBestScore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('best_score_2048', _bestScore);
    } catch (_) {}
  }
}

class _Cell {
  final int row;
  final int col;
  const _Cell(this.row, this.col);
}
