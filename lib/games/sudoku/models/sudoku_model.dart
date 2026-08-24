// ─────────────────────────────────────────────────────────────────────────────
// SUDOKU MASTER MODELS
// ─────────────────────────────────────────────────────────────────────────────

enum SudokuDifficulty {
  easy,
  medium,
  hard,
}

enum SudokuGameStatus {
  playing,
  paused,
  completed,
}

class SudokuCell {
  final int row;
  final int col;
  final int value; // 0 = empty, 1-9
  final int solutionValue; // 1-9
  final bool isGiven; // Part of the original puzzle clues
  final bool isError; // True if conflicting or marked as invalid
  final Set<int> notes; // Pencil candidate marks (1-9)

  const SudokuCell({
    required this.row,
    required this.col,
    required this.value,
    required this.solutionValue,
    required this.isGiven,
    this.isError = false,
    this.notes = const {},
  });

  bool get isEmpty => value == 0;
  bool get isCorrect => value == solutionValue;

  SudokuCell copyWith({
    int? value,
    int? solutionValue,
    bool? isGiven,
    bool? isError,
    Set<int>? notes,
  }) {
    return SudokuCell(
      row: row,
      col: col,
      value: value ?? this.value,
      solutionValue: solutionValue ?? this.solutionValue,
      isGiven: isGiven ?? this.isGiven,
      isError: isError ?? this.isError,
      notes: notes != null ? Set<int>.from(notes) : Set<int>.from(this.notes),
    );
  }

  Map<String, dynamic> toJson() => {
        'row': row,
        'col': col,
        'value': value,
        'solutionValue': solutionValue,
        'isGiven': isGiven,
        'isError': isError,
        'notes': notes.toList(),
      };

  factory SudokuCell.fromJson(Map<String, dynamic> json) => SudokuCell(
        row: json['row'] as int,
        col: json['col'] as int,
        value: json['value'] as int,
        solutionValue: json['solutionValue'] as int,
        isGiven: json['isGiven'] as bool,
        isError: json['isError'] as bool? ?? false,
        notes: (json['notes'] as List<dynamic>?)?.map((e) => e as int).toSet() ?? {},
      );
}

class SudokuMoveHistory {
  final int row;
  final int col;
  final int previousValue;
  final int newValue;
  final Set<int> previousNotes;
  final Set<int> newNotes;
  final bool wasNoteChange;

  const SudokuMoveHistory({
    required this.row,
    required this.col,
    required this.previousValue,
    required this.newValue,
    required this.previousNotes,
    required this.newNotes,
    this.wasNoteChange = false,
  });
}

class SudokuStats {
  final int gamesPlayed;
  final int gamesWon;
  final int? bestTimeEasy; // in seconds
  final int? bestTimeMedium; // in seconds
  final int? bestTimeHard; // in seconds

  const SudokuStats({
    this.gamesPlayed = 0,
    this.gamesWon = 0,
    this.bestTimeEasy,
    this.bestTimeMedium,
    this.bestTimeHard,
  });

  SudokuStats copyWith({
    int? gamesPlayed,
    int? gamesWon,
    int? bestTimeEasy,
    int? bestTimeMedium,
    int? bestTimeHard,
  }) {
    return SudokuStats(
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
      gamesWon: gamesWon ?? this.gamesWon,
      bestTimeEasy: bestTimeEasy ?? this.bestTimeEasy,
      bestTimeMedium: bestTimeMedium ?? this.bestTimeMedium,
      bestTimeHard: bestTimeHard ?? this.bestTimeHard,
    );
  }

  Map<String, dynamic> toJson() => {
        'gamesPlayed': gamesPlayed,
        'gamesWon': gamesWon,
        'bestTimeEasy': bestTimeEasy,
        'bestTimeMedium': bestTimeMedium,
        'bestTimeHard': bestTimeHard,
      };

  factory SudokuStats.fromJson(Map<String, dynamic> json) => SudokuStats(
        gamesPlayed: json['gamesPlayed'] as int? ?? 0,
        gamesWon: json['gamesWon'] as int? ?? 0,
        bestTimeEasy: json['bestTimeEasy'] as int?,
        bestTimeMedium: json['bestTimeMedium'] as int?,
        bestTimeHard: json['bestTimeHard'] as int?,
      );
}
