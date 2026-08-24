import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../ai/caro_ai.dart';
import '../models/caro_model.dart';
import '../services/caro_realtime_service.dart';
import '../services/caro_storage_service.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO PROVIDER — Game State & Mechanics Controller (with Online Realtime)
/// ─────────────────────────────────────────────────────────────────────────────

class CaroProvider extends ChangeNotifier {
  static const int boardSize = 15;

  final CaroStorageService _storageService = CaroStorageService();
  final CaroRealtimeService _realtimeService = CaroRealtimeService();
  final CaroAI _ai = CaroAI();

  late List<List<CaroPiece>> _board;
  CaroPiece _currentTurn = CaroPiece.x;
  CaroGameMode _gameMode = CaroGameMode.pve;
  CaroDifficulty _difficulty = CaroDifficulty.medium;

  CaroWinResult? _winResult;
  bool _isDraw = false;
  bool _isAiThinking = false;
  final List<CaroMove> _history = [];
  CaroPosition? _lastMove;
  CaroStats _stats = const CaroStats();

  // ── Online Real-time Room State ───────────────────────────────────────────
  CaroOnlineRole _onlineRole = CaroOnlineRole.none;
  CaroOnlineRoomStatus _onlineStatus = CaroOnlineRoomStatus.idle;
  CaroOnlinePlayer? _opponent;
  String? _roomCode;
  String? _latestEmoji;
  Timer? _emojiTimer;
  String? _onlineError;
  bool _rematchRequestedByMe = false;
  String? _myPlayerId;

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
  bool get canUndo =>
      _history.isNotEmpty &&
      !isGameOver &&
      !_isAiThinking &&
      _gameMode != CaroGameMode.online;

  CaroOnlineRole get onlineRole => _onlineRole;
  CaroOnlineRoomStatus get onlineStatus => _onlineStatus;
  CaroOnlinePlayer? get opponent => _opponent;
  String? get roomCode => _roomCode;
  String? get latestEmoji => _latestEmoji;
  String? get onlineError => _onlineError;
  bool get rematchRequestedByMe => _rematchRequestedByMe;

  /// Check if it is currently my turn to place a piece
  bool get isMyTurn {
    if (_gameMode != CaroGameMode.online) return true;
    if (_onlineStatus != CaroOnlineRoomStatus.playing) return false;
    if (_onlineRole == CaroOnlineRole.host) return _currentTurn == CaroPiece.x;
    if (_onlineRole == CaroOnlineRole.guest) return _currentTurn == CaroPiece.o;
    return false;
  }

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
      if (_gameMode == CaroGameMode.online) {
        leaveOnlineRoom();
      }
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

  /// Generates a random 6-digit room code like "849201"
  String _generateRoomCode() {
    final random = Random();
    return (100000 + random.nextInt(900000)).toString();
  }

  CaroOnlinePlayer? _myPlayer;

  Future<bool> createOnlineRoom({
    required String username,
    required String avatar,
    required String userId,
  }) async {
    _myPlayerId = userId;
    _onlineRole = CaroOnlineRole.host;
    _onlineStatus = CaroOnlineRoomStatus.waitingForOpponent;
    _opponent = null;
    _onlineError = null;
    _rematchRequestedByMe = false;
    _roomCode = _generateRoomCode();
    _gameMode = CaroGameMode.online;
    _initBoard();
    notifyListeners();

    final hostPlayer = CaroOnlinePlayer(
      id: userId,
      username: username,
      avatar: avatar,
      role: CaroOnlineRole.host,
    );
    _myPlayer = hostPlayer;

    _setupRealtimeCallbacks(userId);

    final success = await _realtimeService.createRoom(
      roomCode: _roomCode!,
      host: hostPlayer,
    );

    if (!success) {
      _onlineStatus = CaroOnlineRoomStatus.idle;
      _onlineRole = CaroOnlineRole.none;
      notifyListeners();
    }
    return success;
  }

  Future<bool> joinOnlineRoom({
    required String roomCode,
    required String username,
    required String avatar,
    required String userId,
  }) async {
    final cleanCode = roomCode.replaceAll(RegExp(r'\s+'), '').trim();
    if (cleanCode.length != 6) {
      _onlineError = 'Room code must be 6 digits';
      notifyListeners();
      return false;
    }

    _myPlayerId = userId;
    _onlineRole = CaroOnlineRole.guest;
    _roomCode = cleanCode;
    _onlineStatus = CaroOnlineRoomStatus.waitingForOpponent;
    _onlineError = null;
    _rematchRequestedByMe = false;
    _gameMode = CaroGameMode.online;
    _initBoard();
    notifyListeners();

    final guestPlayer = CaroOnlinePlayer(
      id: userId,
      username: username,
      avatar: avatar,
      role: CaroOnlineRole.guest,
    );
    _myPlayer = guestPlayer;

    _setupRealtimeCallbacks(userId);

    final success = await _realtimeService.joinRoom(
      roomCode: cleanCode,
      guest: guestPlayer,
    );

    if (success) {
      _onlineStatus = CaroOnlineRoomStatus.playing;
      notifyListeners();
    } else {
      _onlineStatus = CaroOnlineRoomStatus.idle;
      _onlineRole = CaroOnlineRole.none;
      _onlineError = 'Could not join room. Please check the room code.';
      notifyListeners();
    }
    return success;
  }

  void _setupRealtimeCallbacks(String myId) {
    _realtimeService.onPlayerJoined = (player) {
      _opponent = player;
      _onlineStatus = CaroOnlineRoomStatus.playing;
      _initBoard();
      HapticFeedback.mediumImpact();
      notifyListeners();

      // If Host, broadcast host info so Guest gets host's username/avatar
      if (_onlineRole == CaroOnlineRole.host && _myPlayer != null) {
        _realtimeService.sendHostInfo(_myPlayer!);
      }
    };


    _realtimeService.onMoveReceived = (row, col, piece) {
      _applyOpponentMove(row, col, piece);
    };

    _realtimeService.onRematchRequested = () {
      _onlineStatus = CaroOnlineRoomStatus.rematchRequested;
      HapticFeedback.lightImpact();
      notifyListeners();
    };

    _realtimeService.onRematchAccepted = () {
      _onlineStatus = CaroOnlineRoomStatus.playing;
      _rematchRequestedByMe = false;
      _initBoard();
      HapticFeedback.mediumImpact();
      notifyListeners();
    };

    _realtimeService.onEmojiReceived = (emoji) {
      _latestEmoji = emoji;
      _emojiTimer?.cancel();
      _emojiTimer = Timer(const Duration(seconds: 3), () {
        _latestEmoji = null;
        notifyListeners();
      });
      notifyListeners();
    };

    _realtimeService.onPlayerLeft = () {
      _onlineStatus = CaroOnlineRoomStatus.opponentLeft;
      _opponent = null;
      HapticFeedback.vibrate();
      notifyListeners();
    };

    _realtimeService.onError = (err) {
      _onlineError = err;
      notifyListeners();
    };
  }

  void _applyOpponentMove(int row, int col, CaroPiece piece) {
    if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) return;
    if (_board[row][col] != CaroPiece.none) return;
    if (isGameOver) return;

    final pos = CaroPosition(row, col);
    _placePiece(pos, piece);
    HapticFeedback.lightImpact();

    if (_checkWinAt(pos, piece)) {
      _handleWin(piece);
      HapticFeedback.heavyImpact();
      notifyListeners();
      return;
    } else if (_checkDraw()) {
      _handleDraw();
      HapticFeedback.vibrate();
      notifyListeners();
      return;
    }

    _currentTurn = piece == CaroPiece.x ? CaroPiece.o : CaroPiece.x;
    notifyListeners();
  }

  Future<void> sendOnlineEmoji(String emoji) async {
    _latestEmoji = emoji;
    _emojiTimer?.cancel();
    _emojiTimer = Timer(const Duration(seconds: 3), () {
      _latestEmoji = null;
      notifyListeners();
    });
    notifyListeners();

    await _realtimeService.sendEmoji(_myPlayerId ?? '', emoji);
  }

  Future<void> requestOnlineRematch() async {
    _rematchRequestedByMe = true;
    notifyListeners();
    await _realtimeService.requestRematch(_myPlayerId ?? '');
  }

  Future<void> acceptOnlineRematch() async {
    _onlineStatus = CaroOnlineRoomStatus.playing;
    _rematchRequestedByMe = false;
    _initBoard();
    notifyListeners();
    await _realtimeService.acceptRematch(_myPlayerId ?? '');
  }

  Future<void> leaveOnlineRoom() async {
    await _realtimeService.leaveRoom(_myPlayerId);
    _onlineRole = CaroOnlineRole.none;
    _onlineStatus = CaroOnlineRoomStatus.idle;
    _opponent = null;
    _roomCode = null;
    _latestEmoji = null;
    _onlineError = null;
    _rematchRequestedByMe = false;
    _gameMode = CaroGameMode.pve;
    _initBoard();
    notifyListeners();
  }

  Future<bool> makeMove(int row, int col) async {
    if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) return false;
    if (_board[row][col] != CaroPiece.none) return false;
    if (isGameOver || _isAiThinking) return false;

    // Online turn validation
    if (_gameMode == CaroGameMode.online && !isMyTurn) {
      return false;
    }

    final position = CaroPosition(row, col);
    final placedPiece = _currentTurn;
    _placePiece(position, placedPiece);
    HapticFeedback.lightImpact();

    // Broadcast move to opponent if in online mode
    if (_gameMode == CaroGameMode.online) {
      _realtimeService.sendMove(
        myId: _myPlayerId ?? '',
        row: row,
        col: col,
        piece: placedPiece,
      );
    }

    if (_checkWinAt(position, placedPiece)) {
      _handleWin(placedPiece);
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
      final isHost = _onlineRole == CaroOnlineRole.host;
      final myPiece = isHost ? CaroPiece.x : CaroPiece.o;
      if (winner == myPiece) {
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

