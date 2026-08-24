import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sudoku_model.dart';
import '../providers/sudoku_provider.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUDOKU 9x9 GRID WIDGET
/// Interactive board with 3x3 block borders, note tags, and smart highlights.
/// ─────────────────────────────────────────────────────────────────────────────

class SudokuGridWidget extends StatelessWidget {
  const SudokuGridWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final sudoku = context.watch<SudokuProvider>();
    final board = sudoku.board;
    final selectedRow = sudoku.selectedRow;
    final selectedCol = sudoku.selectedCol;
    final selectedValue = (selectedRow != null && selectedCol != null)
        ? board[selectedRow][selectedCol].value
        : 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF8F7A66), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(
        aspectRatio: 1.0,
        child: Column(
          children: List.generate(9, (r) {
            final isBoxBottom = (r % 3 == 2) && (r < 8);
            return Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: isBoxBottom
                        ? const BorderSide(color: Color(0xFF8F7A66), width: 2.0)
                        : const BorderSide(color: Color(0xFFEADBCE), width: 0.8),
                  ),
                ),
                child: Row(
                  children: List.generate(9, (c) {
                    final isBoxRight = (c % 3 == 2) && (c < 8);
                    final cell = board[r][c];
                    final isSelected = (selectedRow == r && selectedCol == c);
                    final isSameBox = (selectedRow != null &&
                        selectedCol != null &&
                        (selectedRow ~/ 3 == r ~/ 3) &&
                        (selectedCol ~/ 3 == c ~/ 3));
                    final isSameRowOrCol = (selectedRow == r || selectedCol == c);
                    final isSameNumber = (selectedValue != 0 && cell.value == selectedValue);

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => sudoku.selectCell(r, c),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getCellBackgroundColor(
                              isSelected: isSelected,
                              isSameNumber: isSameNumber,
                              isSameRowOrCol: isSameRowOrCol,
                              isSameBox: isSameBox,
                              isError: cell.isError,
                            ),
                            border: Border(
                              right: isBoxRight
                                  ? const BorderSide(color: Color(0xFF8F7A66), width: 2.0)
                                  : const BorderSide(color: Color(0xFFEADBCE), width: 0.8),
                            ),
                          ),
                          child: _buildCellContent(cell, isSelected),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Color _getCellBackgroundColor({
    required bool isSelected,
    required bool isSameNumber,
    required bool isSameRowOrCol,
    required bool isSameBox,
    required bool isError,
  }) {
    if (isError) {
      return const Color(0xFFFF4838).withValues(alpha: 0.22);
    }
    if (isSelected) {
      return const Color(0xFF2E66FF).withValues(alpha: 0.22);
    }
    if (isSameNumber) {
      return const Color(0xFF2E66FF).withValues(alpha: 0.12);
    }
    if (isSameRowOrCol || isSameBox) {
      return const Color(0xFF8F7A66).withValues(alpha: 0.06);
    }
    return Colors.transparent;
  }

  Widget _buildCellContent(SudokuCell cell, bool isSelected) {
    if (cell.value != 0) {
      // Filled number
      Color textColor;
      if (cell.isError) {
        textColor = const Color(0xFFFF4838);
      } else if (cell.isGiven) {
        textColor = const Color(0xFF2C2825);
      } else {
        textColor = const Color(0xFF2E66FF);
      }

      return Center(
        child: Text(
          '${cell.value}',
          style: TextStyle(
            fontSize: 22,
            fontWeight: cell.isGiven ? FontWeight.w900 : FontWeight.w800,
            color: textColor,
          ),
        ),
      );
    }

    if (cell.notes.isNotEmpty) {
      // 3x3 Notes Grid
      return Padding(
        padding: const EdgeInsets.all(2.0),
        child: Column(
          children: List.generate(3, (rowIdx) {
            return Expanded(
              child: Row(
                children: List.generate(3, (colIdx) {
                  final noteNum = rowIdx * 3 + colIdx + 1;
                  final hasNote = cell.notes.contains(noteNum);
                  return Expanded(
                    child: Center(
                      child: Text(
                        hasNote ? '$noteNum' : '',
                        style: const TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF776E65),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
