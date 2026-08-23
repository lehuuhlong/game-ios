import 'dart:ui';

/// ─────────────────────────────────────────────────────────────────────────────
/// CONSTANTS — Colors, sizes, animation durations for the 2048 game.
/// ─────────────────────────────────────────────────────────────────────────────

// ---------------------------------------------------------------------------
// Grid dimensions
// ---------------------------------------------------------------------------

const int gridSize = 4;
const double gridPadding = 12.0;
const double tileBorderRadius = 8.0;
const double tileSpacing = 10.0;

// ---------------------------------------------------------------------------
// Animation durations
// ---------------------------------------------------------------------------

const Duration moveDuration = Duration(milliseconds: 200);
const Duration mergeDuration = Duration(milliseconds: 200);
const Duration spawnDuration = Duration(milliseconds: 150);

// ---------------------------------------------------------------------------
// Colors
// ---------------------------------------------------------------------------

const Color boardBackgroundColor = Color(0xFFBBADA0);
const Color emptyTileColor = Color(0xFFCDC1B4);
const Color headerBackgroundColor = Color(0xFFFAF8EF);
const Color scoreBoxColor = Color(0xFFBBADA0);
const Color buttonColor = Color(0xFF8F7A66);

/// Background color for each tile value.
/// Values not in this map default to the "super" color.
const Map<int, Color> tileColors = {
  2: Color(0xFFEEE4DA),
  4: Color(0xFFEDE0C8),
  8: Color(0xFFF2B179),
  16: Color(0xFFF59563),
  32: Color(0xFFF67C5F),
  64: Color(0xFFF65E3B),
  128: Color(0xFFEDCF72),
  256: Color(0xFFEDCC61),
  512: Color(0xFFEDC850),
  1024: Color(0xFFEDC53F),
  2048: Color(0xFFEDC22E),
};

/// Fallback color for tiles with values > 2048.
const Color superTileColor = Color(0xFF3C3A32);

/// Text color for low-value tiles (2, 4).
const Color darkTextColor = Color(0xFF776E65);

/// Text color for high-value tiles (≥ 8).
const Color lightTextColor = Color(0xFFF9F6F2);

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Returns the background color for a tile with the given [value].
Color getTileColor(int value) {
  return tileColors[value] ?? superTileColor;
}

/// Returns the text color for a tile with the given [value].
Color getTileTextColor(int value) {
  return value <= 4 ? darkTextColor : lightTextColor;
}

/// Returns an appropriate font size for the tile [value] given the [tileSize].
double getTileFontSize(int value, double tileSize) {
  if (value >= 1024) return tileSize * 0.28;
  if (value >= 128) return tileSize * 0.34;
  if (value >= 16) return tileSize * 0.40;
  return tileSize * 0.45;
}
