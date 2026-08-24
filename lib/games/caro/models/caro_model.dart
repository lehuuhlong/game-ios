// ─────────────────────────────────────────────────────────────────────────────
// CARO (GOMOKU) MODELS
// ─────────────────────────────────────────────────────────────────────────────

enum CaroPiece { none, x, o }

enum CaroGameMode {
  pve, // Player vs Smart AI
  online, // Real-time 2 Players via Room Code
}

enum CaroDifficulty {
  easy,
  medium,
  hard,
}

enum CaroOnlineRole {
  host, // Player 1 (Plays X, creates room)
  guest, // Player 2 (Plays O, joins room)
  none,
}

enum CaroOnlineRoomStatus {
  idle,
  waitingForOpponent,
  playing,
  opponentLeft,
  rematchRequested,
  rematchAccepted,
}

class CaroOnlinePlayer {
  final String id;
  final String username;
  final String avatar;
  final CaroOnlineRole role;
  final bool isConnected;

  const CaroOnlinePlayer({
    required this.id,
    required this.username,
    required this.avatar,
    required this.role,
    this.isConnected = true,
  });

  CaroOnlinePlayer copyWith({
    String? id,
    String? username,
    String? avatar,
    CaroOnlineRole? role,
    bool? isConnected,
  }) {
    return CaroOnlinePlayer(
      id: id ?? this.id,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      role: role ?? this.role,
      isConnected: isConnected ?? this.isConnected,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'avatar': avatar,
        'role': role.name,
        'isConnected': isConnected,
      };

  factory CaroOnlinePlayer.fromJson(Map<String, dynamic> json) {
    return CaroOnlinePlayer(
      id: json['id'] as String? ?? '',
      username: json['username'] as String? ?? 'Player',
      avatar: json['avatar'] as String? ?? '🌟',
      role: json['role'] == 'host'
          ? CaroOnlineRole.host
          : (json['role'] == 'guest'
              ? CaroOnlineRole.guest
              : CaroOnlineRole.none),
      isConnected: json['isConnected'] as bool? ?? true,
    );
  }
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
