// ─────────────────────────────────────────────────────────────────────────────
// TILE MODEL — Data representation of a single tile on the board.
// ─────────────────────────────────────────────────────────────────────────────

class TileModel {
  static int _nextId = 0;

  static void resetIdCounter() => _nextId = 0;

  final int id;
  int value;
  int row;
  int col;
  bool isNew;
  bool isMerged;
  int? previousRow;
  int? previousCol;

  TileModel({
    required this.value,
    required this.row,
    required this.col,
    this.isNew = false,
    this.isMerged = false,
    this.previousRow,
    this.previousCol,
  }) : id = _nextId++;

  TileModel copyWith({
    int? value,
    int? row,
    int? col,
    bool? isNew,
    bool? isMerged,
    int? previousRow,
    int? previousCol,
  }) {
    return TileModel(
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
      isNew: isNew ?? this.isNew,
      isMerged: isMerged ?? this.isMerged,
    )
      ..previousRow = previousRow ?? this.previousRow
      ..previousCol = previousCol ?? this.previousCol;
  }

  @override
  String toString() =>
      'Tile(id=$id, value=$value, row=$row, col=$col, new=$isNew, merged=$isMerged)';
}
