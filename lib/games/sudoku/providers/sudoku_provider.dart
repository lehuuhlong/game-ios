import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sudoku_model.dart';
import '../services/sudoku_generator.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUDOKU PROVIDER — State Management for Sudoku Master Gameplay
/// ─────────────────────────────────────────────────────────────────────────────

class SudokuProvider extends ChangeNotifier {
  static const String _statsKey = 'sudoku_stats_v1';
  static const int maxMistakes = 3;

  final SudokuGenerator _generator = SudokuGenerator();
  Timer? _timer;

  late List<List<SudokuCell>> _board;
  int? _selectedRow;
  int? _selectedCol;
  SudokuDifficulty _difficulty = SudokuDifficulty.medium;
  SudokuGameStatus _status = SudokuGameStatus.playing;
  bool _isNotesMode = false;
  int _mistakes = 0;
  int _hintsRemaining = 3;
  int _elapsedSeconds = 0;
  final List<SudokuMoveHistory> _history = [];
  SudokuStats _stats = const SudokuStats();

  List<List<SudokuCell>> get board => _board;
  int? get selectedRow => _selectedRow;
  int? get selectedCol => _selectedCol;
  SudokuDifficulty get difficulty => _difficulty;
  SudokuGameStatus get status => _status;
  bool get isNotesMode => _isNotesMode;
  int get mistakes => _mistakes;
  int get hintsRemaining => _hintsRemaining;
  int get elapsedSeconds => _elapsedSeconds;
  bool get canUndo => _history.isNotEmpty && _status == SudokuGameStatus.playing;
  bool get isCompleted => _status == SudokuGameStatus.completed;
  bool get isFailed => _mistakes >= maxMistakes;
  SudokuStats get stats => _stats;

  SudokuCell? get selectedCell {
    if (_selectedRow == null || _selectedCol == null) return null;
    return _board[_selectedRow!][_selectedCol!];
  }

  SudokuProvider() {
    _loadStats();
    startNewGame(_difficulty);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ── Stats Persistence ───────────────────────────────────────────────────────
  Future<void> _loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_statsKey);
      if (raw != null) {
        _stats = SudokuStats.fromJson(jsonDecode(raw) as Map<String, dynamic>);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_statsKey, jsonEncode(_stats.toJson()));
    } catch (_) {}
  }

  // ── Game Lifecycle ─────────────────────────────────────────────────────────
  void startNewGame(SudokuDifficulty diff) {
    _difficulty = diff;
    _status = SudokuGameStatus.playing;
    _mistakes = 0;
    _hintsRemaining = 3;
    _elapsedSeconds = 0;
    _isNotesMode = false;
    _history.clear();

    final puzzle = _generator.generate(diff);
    _board = List.generate(9, (r) {
      return List.generate(9, (c) {
        final val = puzzle.initialGrid[r][c];
        final sol = puzzle.solutionGrid[r][c];
        return SudokuCell(
          row: r,
          col: c,
          value: val,
          solutionValue: sol,
          isGiven: val != 0,
        );
      });
    });

    // Default selection to first empty or (0,0)
    _selectedRow = 0;
    _selectedCol = 0;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (!_board[r][c].isGiven) {
          _selectedRow = r;
          _selectedCol = c;
          break;
        }
      }
      if (_selectedRow != 0 || _selectedCol != 0) break;
    }

    _startTimer();
    notifyListeners();
  }

  void restartCurrentPuzzle() {
    _status = SudokuGameStatus.playing;
    _mistakes = 0;
    _elapsedSeconds = 0;
    _history.clear();

    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final cell = _board[r][c];
        if (!cell.isGiven) {
          _board[r][c] = cell.copyWith(value: 0, isError: false, notes: {});
        }
      }
    }

    _startTimer();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_status == SudokuGameStatus.playing) {
        _elapsedSeconds++;
        notifyListeners();
      }
    });
  }

  void pauseGame() {
    if (_status == SudokuGameStatus.playing) {
      _status = SudokuGameStatus.paused;
      _timer?.cancel();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_status == SudokuGameStatus.paused) {
      _status = SudokuGameStatus.playing;
      _startTimer();
      notifyListeners();
    }
  }

  // ── Cell & Input Interaction ───────────────────────────────────────────────
  void selectCell(int r, int c) {
    if (r < 0 || r >= 9 || c < 0 || c >= 9) return;
    if (_selectedRow != r || _selectedCol != c) {
      _selectedRow = r;
      _selectedCol = c;
      HapticFeedback.selectionClick();
      notifyListeners();
    }
  }

  void toggleNotesMode() {
    _isNotesMode = !_isNotesMode;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void inputNumber(int number) {
    if (_status != SudokuGameStatus.playing) return;
    if (_selectedRow == null || _selectedCol == null) return;

    final r = _selectedRow!;
    final c = _selectedCol!;
    final cell = _board[r][c];

    if (cell.isGiven || (cell.value != 0 && cell.isCorrect)) {
      return; // Locked cell
    }

    if (_isNotesMode) {
      // Toggle note candidate
      final notes = Set<int>.from(cell.notes);
      if (notes.contains(number)) {
        notes.remove(number);
      } else {
        notes.add(number);
      }

      _history.add(SudokuMoveHistory(
        row: r,
        col: c,
        previousValue: cell.value,
        newValue: cell.value,
        previousNotes: cell.notes,
        newNotes: notes,
        wasNoteChange: true,
      ));

      _board[r][c] = cell.copyWith(notes: notes);
      HapticFeedback.lightImpact();
      notifyListeners();
      return;
    }

    // Normal value input
    if (cell.value == number) {
      // Toggle off if same number
      eraseSelectedCell();
      return;
    }

    final isCorrect = (number == cell.solutionValue);

    _history.add(SudokuMoveHistory(
      row: r,
      col: c,
      previousValue: cell.value,
      newValue: number,
      previousNotes: cell.notes,
      newNotes: {},
      wasNoteChange: false,
    ));

    if (!isCorrect) {
      _mistakes++;
      HapticFeedback.heavyImpact();
      _board[r][c] = cell.copyWith(value: number, isError: true, notes: {});

      if (_mistakes >= maxMistakes) {
        _handleGameOver(false);
      }
    } else {
      HapticFeedback.mediumImpact();
      _board[r][c] = cell.copyWith(value: number, isError: false, notes: {});
      _clearNotesForNumber(r, c, number);

      if (_checkCompletion()) {
        _handleGameOver(true);
      }
    }

    notifyListeners();
  }

  void eraseSelectedCell() {
    if (_status != SudokuGameStatus.playing) return;
    if (_selectedRow == null || _selectedCol == null) return;

    final r = _selectedRow!;
    final c = _selectedCol!;
    final cell = _board[r][c];

    if (cell.isGiven || cell.value == cell.solutionValue) return;

    if (cell.value != 0 || cell.notes.isNotEmpty) {
      _history.add(SudokuMoveHistory(
        row: r,
        col: c,
        previousValue: cell.value,
        newValue: 0,
        previousNotes: cell.notes,
        newNotes: {},
        wasNoteChange: false,
      ));

      _board[r][c] = cell.copyWith(value: 0, isError: false, notes: {});
      HapticFeedback.selectionClick();
      notifyListeners();
    }
  }

  void undoMove() {
    if (!canUndo) return;
    final last = _history.removeLast();
    final cell = _board[last.row][last.col];

    _board[last.row][last.col] = cell.copyWith(
      value: last.previousValue,
      notes: last.previousNotes,
      isError: last.previousValue != 0 && last.previousValue != cell.solutionValue,
    );

    _selectedRow = last.row;
    _selectedCol = last.col;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void useHint() {
    if (_status != SudokuGameStatus.playing || _hintsRemaining <= 0) return;

    // 1. If currently selected cell is empty and incorrect, solve it
    if (_selectedRow != null && _selectedCol != null) {
      final cell = _board[_selectedRow!][_selectedCol!];
      if (!cell.isGiven && cell.value != cell.solutionValue) {
        _applyHintAt(_selectedRow!, _selectedCol!);
        return;
      }
    }

    // 2. Otherwise find the first unsolved cell
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final cell = _board[r][c];
        if (!cell.isGiven && cell.value != cell.solutionValue) {
          _selectedRow = r;
          _selectedCol = c;
          _applyHintAt(r, c);
          return;
        }
      }
    }
  }

  void _applyHintAt(int r, int c) {
    final cell = _board[r][c];
    _hintsRemaining--;
    HapticFeedback.heavyImpact();

    _board[r][c] = cell.copyWith(
      value: cell.solutionValue,
      isError: false,
      notes: {},
    );
    _clearNotesForNumber(r, c, cell.solutionValue);

    if (_checkCompletion()) {
      _handleGameOver(true);
    }
    notifyListeners();
  }

  void _clearNotesForNumber(int row, int col, int number) {
    // Clear in row and column
    for (int i = 0; i < 9; i++) {
      _board[row][i].notes.remove(number);
      _board[i][col].notes.remove(number);
    }
    // Clear in 3x3 box
    final startR = (row ~/ 3) * 3;
    final startC = (col ~/ 3) * 3;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        _board[startR + r][startC + c].notes.remove(number);
      }
    }
  }

  bool _checkCompletion() {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (_board[r][c].value != _board[r][c].solutionValue) {
          return false;
        }
      }
    }
    return true;
  }

  void _handleGameOver(bool won) {
    _timer?.cancel();
    if (won) {
      _status = SudokuGameStatus.completed;

      // Update best time
      int? bestEasy = _stats.bestTimeEasy;
      int? bestMedium = _stats.bestTimeMedium;
      int? bestHard = _stats.bestTimeHard;

      switch (_difficulty) {
        case SudokuDifficulty.easy:
          bestEasy = bestEasy == null || _elapsedSeconds < bestEasy ? _elapsedSeconds : bestEasy;
          break;
        case SudokuDifficulty.medium:
          bestMedium = bestMedium == null || _elapsedSeconds < bestMedium ? _elapsedSeconds : bestMedium;
          break;
        case SudokuDifficulty.hard:
          bestHard = bestHard == null || _elapsedSeconds < bestHard ? _elapsedSeconds : bestHard;
          break;
      }

      _stats = _stats.copyWith(
        gamesPlayed: _stats.gamesPlayed + 1,
        gamesWon: _stats.gamesWon + 1,
        bestTimeEasy: bestEasy,
        bestTimeMedium: bestMedium,
        bestTimeHard: bestHard,
      );
      _saveStats();
    } else {
      _status = SudokuGameStatus.paused; // Failed / 3 mistakes
      _stats = _stats.copyWith(gamesPlayed: _stats.gamesPlayed + 1);
      _saveStats();
    }
  }

  /// Calculates remaining count for digits 1-9 (starts at 9, drops to 0 when all placed)
  Map<int, int> get remainingCounts {
    final counts = {for (var i = 1; i <= 9; i++) i: 9};
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final val = _board[r][c].value;
        if (val >= 1 && val <= 9 && _board[r][c].isCorrect) {
          counts[val] = (counts[val] ?? 1) - 1;
        }
      }
    }
    return counts;
  }
}
