// ─────────────────────────────────────────────────────────────────────────────
// CARO (GOMOKU) MODELS
// ─────────────────────────────────────────────────────────────────────────────

enum CaroPiece { none, x, o }

enum CaroGameMode {
  pvp, // Pass & Play (2 Players)
  pve, // Player vs Smart AI
}

enum CaroDifficulty {
  easy,
  medium,
  hard,
}

class CaroPosition {
  final int row;
  final int col;

  const CaroPosition(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CaroPosition &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => row.hashCode ^ col.hashCode;

  @override
  String toString() => '($row, $col)';
}

class CaroMove {
  final CaroPosition position;
  final CaroPiece piece;
  final DateTime timestamp;

  CaroMove({
    required this.position,
    required this.piece,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class CaroWinResult {
  final CaroPiece winner;
  final List<CaroPosition> winningLine;

  const CaroWinResult({
    required this.winner,
    required this.winningLine,
  });
}

class CaroStats {
  final int xWins;
  final int oWins;
  final int aiWins;
  final int draws;
  final int totalGames;

  const CaroStats({
    this.xWins = 0,
    this.oWins = 0,
    this.aiWins = 0,
    this.draws = 0,
    this.totalGames = 0,
  });

  CaroStats copyWith({
    int? xWins,
    int? oWins,
    int? aiWins,
    int? draws,
    int? totalGames,
  }) {
    return CaroStats(
      xWins: xWins ?? this.xWins,
      oWins: oWins ?? this.oWins,
      aiWins: aiWins ?? this.aiWins,
      draws: draws ?? this.draws,
      totalGames: totalGames ?? this.totalGames,
    );
  }

  Map<String, dynamic> toJson() => {
        'xWins': xWins,
        'oWins': oWins,
        'aiWins': aiWins,
        'draws': draws,
        'totalGames': totalGames,
      };

  factory CaroStats.fromJson(Map<String, dynamic> json) {
    return CaroStats(
      xWins: json['xWins'] as int? ?? 0,
      oWins: json['oWins'] as int? ?? 0,
      aiWins: json['aiWins'] as int? ?? 0,
      draws: json['draws'] as int? ?? 0,
      totalGames: json['totalGames'] as int? ?? 0,
    );
  }
}
