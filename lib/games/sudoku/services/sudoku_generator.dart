import 'dart:math';
import '../models/sudoku_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUDOKU GENERATOR & SOLVER
/// Generates full 9x9 valid boards and removes cells according to target difficulty.
/// ─────────────────────────────────────────────────────────────────────────────

class SudokuPuzzle {
  final List<List<int>> initialGrid;
  final List<List<int>> solutionGrid;
  final SudokuDifficulty difficulty;

  const SudokuPuzzle({
    required this.initialGrid,
    required this.solutionGrid,
    required this.difficulty,
  });
}

class SudokuGenerator {
  final Random _random = Random();

  /// Generates a new puzzle with initial clues and complete solution
  SudokuPuzzle generate(SudokuDifficulty difficulty) {
    // 1. Create empty 9x9 grid
    final solution = List.generate(9, (_) => List.filled(9, 0));

    // 2. Fill diagonal 3x3 boxes (independent of each other)
    _fillDiagonalBoxes(solution);

    // 3. Solve the rest of the board using backtracking
    _solveGrid(solution);

    // 4. Copy solution to initial grid and remove clues based on difficulty
    final initial = List.generate(9, (r) => List<int>.from(solution[r]));
    _removeClues(initial, difficulty);

    return SudokuPuzzle(
      initialGrid: initial,
      solutionGrid: solution,
      difficulty: difficulty,
    );
  }

  void _fillDiagonalBoxes(List<List<int>> grid) {
    for (int box = 0; box < 9; box += 3) {
      _fillBox(grid, box, box);
    }
  }

  void _fillBox(List<List<int>> grid, int rowStart, int colStart) {
    final nums = [1, 2, 3, 4, 5, 6, 7, 8, 9]..shuffle(_random);
    int idx = 0;
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        grid[rowStart + r][colStart + c] = nums[idx++];
      }
    }
  }

  bool _isValidInRow(List<List<int>> grid, int row, int num) {
    for (int col = 0; col < 9; col++) {
      if (grid[row][col] == num) return false;
    }
    return true;
  }

  bool _isValidInCol(List<List<int>> grid, int col, int num) {
    for (int row = 0; row < 9; row++) {
      if (grid[row][col] == num) return false;
    }
    return true;
  }

  bool _isValidInBox(List<List<int>> grid, int startRow, int startCol, int num) {
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        if (grid[startRow + r][startCol + c] == num) return false;
      }
    }
    return true;
  }

  bool _isSafe(List<List<int>> grid, int row, int col, int num) {
    return _isValidInRow(grid, row, num) &&
        _isValidInCol(grid, col, num) &&
        _isValidInBox(grid, row - (row % 3), col - (col % 3), num);
  }

  bool _solveGrid(List<List<int>> grid) {
    int row = -1;
    int col = -1;
    bool isEmpty = false;

    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (grid[r][c] == 0) {
          row = r;
          col = c;
          isEmpty = true;
          break;
        }
      }
      if (isEmpty) break;
    }

    if (!isEmpty) return true; // Solved!

    final numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9]..shuffle(_random);
    for (final num in numbers) {
      if (_isSafe(grid, row, col, num)) {
        grid[row][col] = num;
        if (_solveGrid(grid)) return true;
        grid[row][col] = 0;
      }
    }

    return false;
  }

  void _removeClues(List<List<int>> grid, SudokuDifficulty difficulty) {
    int cellsToRemove;
    switch (difficulty) {
      case SudokuDifficulty.easy:
        cellsToRemove = 40 + _random.nextInt(4); // 37-41 clues left
        break;
      case SudokuDifficulty.medium:
        cellsToRemove = 48 + _random.nextInt(4); // 29-33 clues left
        break;
      case SudokuDifficulty.hard:
        cellsToRemove = 54 + _random.nextInt(4); // 23-27 clues left
        break;
    }

    final positions = <List<int>>[];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        positions.add([r, c]);
      }
    }
    positions.shuffle(_random);

    int removed = 0;
    for (final pos in positions) {
      if (removed >= cellsToRemove) break;
      final r = pos[0];
      final c = pos[1];
      if (grid[r][c] != 0) {
        grid[r][c] = 0;
        removed++;
      }
    }
  }

  /// Counts number of solutions for a given grid (used for uniqueness checks)
  int countSolutions(List<List<int>> grid) {
    int count = 0;

    void backtrack(List<List<int>> b) {
      if (count > 1) return; // Stop if more than 1

      int row = -1;
      int col = -1;
      bool hasEmpty = false;

      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          if (b[r][c] == 0) {
            row = r;
            col = c;
            hasEmpty = true;
            break;
          }
        }
        if (hasEmpty) break;
      }

      if (!hasEmpty) {
        count++;
        return;
      }

      for (int num = 1; num <= 9; num++) {
        if (_isSafe(b, row, col, num)) {
          b[row][col] = num;
          backtrack(b);
          b[row][col] = 0;
        }
      }
    }

    final copy = List.generate(9, (r) => List<int>.from(grid[r]));
    backtrack(copy);
    return count;
  }
}
