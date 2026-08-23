import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../ai/caro_ai.dart';
import '../models/caro_model.dart';
import '../services/caro_storage_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO PROVIDER — Game State & Mechanics Controller
/// ─────────────────────────────────────────────────────────────────────────────

class CaroProvider extends ChangeNotifier {
  static const int boardSize = 15;

  final CaroStorageService _storageService = CaroStorageService();
  final CaroAI _ai = CaroAI();

  late List<List<CaroPiece>> _board;
  CaroPiece _currentTurn = CaroPiece.x;
  CaroGameMode _gameMode = CaroGameMode.pvp;
  CaroDifficulty _difficulty = CaroDifficulty.medium;
  CaroWinResult? _winResult;
  bool _isDraw = false;
  bool _isAiThinking = false;
  final List<CaroMove> _history = [];
  CaroPosition? _lastMove;
  CaroStats _stats = const CaroStats();

  List<List<CaroPiece>> get board => _board;
  CaroPiece get currentTurn => _currentTurn;
  CaroGameMode get gameMode => _gameMode;
  CaroDifficulty get difficulty => _difficulty;
  CaroWinResult? get winResult => _winResult;
  bool get isDraw => _isDraw;
  bool get isGameOver => _winResult != null || _isDraw;
  bool get isAiThinking => _isAiThinking;
  List<CaroMove> get history => List.unmodifiable(_history);
  CaroPosition? get lastMove => _lastMove;
  CaroStats get stats => _stats;
  bool get canUndo => _history.isNotEmpty && !isGameOver && !_isAiThinking;

  CaroProvider() {
    _initBoard();
    _loadStats();
  }

  void _initBoard() {
    _board = List.generate(
      boardSize,
      (_) => List.filled(boardSize, CaroPiece.none),
    );
    _history.clear();
    _lastMove = null;
    _winResult = null;
    _isDraw = false;
    _isAiThinking = false;
    _currentTurn = CaroPiece.x;
  }

  Future<void> _loadStats() async {
    _stats = await _storageService.loadStats();
    notifyListeners();
  }

  void newGame() {
    _initBoard();
    notifyListeners();
  }

  void setGameMode(CaroGameMode mode) {
    if (_gameMode != mode) {
      _gameMode = mode;
      newGame();
    }
  }

  void setDifficulty(CaroDifficulty diff) {
    if (_difficulty != diff) {
      _difficulty = diff;
      notifyListeners();
    }
  }

  Future<bool> makeMove(int row, int col) async {
    if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) return false;
    if (_board[row][col] != CaroPiece.none) return false;
    if (isGameOver || _isAiThinking) return false;

    final position = CaroPosition(row, col);
    _placePiece(position, _currentTurn);
    HapticFeedback.lightImpact();

    if (_checkWinAt(position, _currentTurn)) {
      _handleWin(_currentTurn);
      HapticFeedback.heavyImpact();
      notifyListeners();
      return true;
    } else if (_checkDraw()) {
      _handleDraw();
      HapticFeedback.vibrate();
      notifyListeners();
      return true;
    }

    _currentTurn = _currentTurn == CaroPiece.x ? CaroPiece.o : CaroPiece.x;
    notifyListeners();

    if (_gameMode == CaroGameMode.pve && _currentTurn == CaroPiece.o && !isGameOver) {
      await _triggerAiMove();
    }

    return true;
  }

  Future<void> _triggerAiMove() async {
    _isAiThinking = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 350));

    final aiMove = _ai.findBestMove(
      board: _board,
      aiPiece: CaroPiece.o,
      difficulty: _difficulty,
    );

    if (aiMove != null && _board[aiMove.row][aiMove.col] == CaroPiece.none && !isGameOver) {
      _placePiece(aiMove, CaroPiece.o);
      HapticFeedback.lightImpact();

      if (_checkWinAt(aiMove, CaroPiece.o)) {
        _handleWin(CaroPiece.o);
        HapticFeedback.heavyImpact();
      } else if (_checkDraw()) {
        _handleDraw();
        HapticFeedback.vibrate();
      } else {
        _currentTurn = CaroPiece.x;
      }
    }

    _isAiThinking = false;
    notifyListeners();
  }

  void _placePiece(CaroPosition pos, CaroPiece piece) {
    _board[pos.row][pos.col] = piece;
    _lastMove = pos;
    _history.add(CaroMove(position: pos, piece: piece));
  }

  void undoMove() {
    if (!canUndo) return;
    HapticFeedback.selectionClick();

    if (_gameMode == CaroGameMode.pvp) {
      final last = _history.removeLast();
      _board[last.position.row][last.position.col] = CaroPiece.none;
      _currentTurn = last.piece;
      _lastMove = _history.isNotEmpty ? _history.last.position : null;
    } else {
      if (_history.length >= 2) {
        final aiMove = _history.removeLast();
        final playerMove = _history.removeLast();
        _board[aiMove.position.row][aiMove.position.col] = CaroPiece.none;
        _board[playerMove.position.row][playerMove.position.col] = CaroPiece.none;
        _currentTurn = CaroPiece.x;
        _lastMove = _history.isNotEmpty ? _history.last.position : null;
      } else if (_history.length == 1) {
        final single = _history.removeLast();
        _board[single.position.row][single.position.col] = CaroPiece.none;
        _currentTurn = CaroPiece.x;
        _lastMove = null;
      }
    }

    _winResult = null;
    _isDraw = false;
    notifyListeners();
  }

  bool _checkWinAt(CaroPosition pos, CaroPiece piece) {
    final directions = [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ];

    for (final dir in directions) {
      final line = <CaroPosition>[pos];
      final dr = dir[0];
      final dc = dir[1];

      int r = pos.row + dr;
      int c = pos.col + dc;
      while (r >= 0 && r < boardSize && c >= 0 && c < boardSize && _board[r][c] == piece) {
        line.add(CaroPosition(r, c));
        r += dr;
        c += dc;
      }

      r = pos.row - dr;
      c = pos.col - dc;
      while (r >= 0 && r < boardSize && c >= 0 && c < boardSize && _board[r][c] == piece) {
        line.add(CaroPosition(r, c));
        r -= dr;
        c -= dc;
      }

      if (line.length >= 5) {
        _winResult = CaroWinResult(winner: piece, winningLine: line);
        return true;
      }
    }

    return false;
  }

  bool _checkDraw() {
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (_board[r][c] == CaroPiece.none) return false;
      }
    }
    return true;
  }

  void _handleWin(CaroPiece winner) {
    if (_gameMode == CaroGameMode.pve) {
      if (winner == CaroPiece.x) {
        _stats = _stats.copyWith(
          xWins: _stats.xWins + 1,
          totalGames: _stats.totalGames + 1,
        );
      } else {
        _stats = _stats.copyWith(
          aiWins: _stats.aiWins + 1,
          totalGames: _stats.totalGames + 1,
        );
      }
    } else {
      if (winner == CaroPiece.x) {
        _stats = _stats.copyWith(
          xWins: _stats.xWins + 1,
          totalGames: _stats.totalGames + 1,
        );
      } else {
        _stats = _stats.copyWith(
          oWins: _stats.oWins + 1,
          totalGames: _stats.totalGames + 1,
        );
      }
    }
    _storageService.saveStats(_stats);
  }

  void _handleDraw() {
    _isDraw = true;
    _stats = _stats.copyWith(
      draws: _stats.draws + 1,
      totalGames: _stats.totalGames + 1,
    );
    _storageService.saveStats(_stats);
  }
}
