import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sudoku_provider.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUDOKU TOOLBAR WIDGET — Undo, Erase, Pencil (Notes), and Hint Controls
/// ─────────────────────────────────────────────────────────────────────────────

class SudokuToolbarWidget extends StatelessWidget {
  const SudokuToolbarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final sudoku = context.watch<SudokuProvider>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // 1. Undo Button
        _buildToolButton(
          icon: CupertinoIcons.arrow_uturn_left,
          label: 'Undo',
          isEnabled: sudoku.canUndo,
          onTap: () => sudoku.undoMove(),
        ),

        // 2. Erase Button
        _buildToolButton(
          icon: CupertinoIcons.delete_left_fill,
          label: 'Erase',
          isEnabled: sudoku.selectedCell != null &&
              !sudoku.selectedCell!.isGiven &&
              (sudoku.selectedCell!.value != 0 || sudoku.selectedCell!.notes.isNotEmpty),
          onTap: () => sudoku.eraseSelectedCell(),
        ),

        // 3. Pencil (Notes Mode) Toggle Button
        _buildToolButton(
          icon: CupertinoIcons.pencil,
          label: 'Notes',
          badgeText: sudoku.isNotesMode ? 'ON' : 'OFF',
          badgeColor: sudoku.isNotesMode ? const Color(0xFF2E66FF) : const Color(0xFF8E8E93),
          isActive: sudoku.isNotesMode,
          onTap: () => sudoku.toggleNotesMode(),
        ),

        // 4. Smart Hint Button
        _buildToolButton(
          icon: CupertinoIcons.lightbulb_fill,
          label: 'Hint',
          badgeText: '${sudoku.hintsRemaining}',
          badgeColor: sudoku.hintsRemaining > 0 ? const Color(0xFFEDC22E) : const Color(0xFF8E8E93),
          isEnabled: sudoku.hintsRemaining > 0,
          onTap: () => sudoku.useHint(),
        ),
      ],
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isEnabled = true,
    bool isActive = false,
    String? badgeText,
    Color? badgeColor,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF2E66FF).withValues(alpha: 0.12)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? const Color(0xFF2E66FF)
                : const Color(0xFFEADBCE),
            width: isActive ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isEnabled
                      ? (isActive ? const Color(0xFF2E66FF) : const Color(0xFF2C2825))
                      : const Color(0xFFBBADA0).withValues(alpha: 0.5),
                ),
                if (badgeText != null)
                  Positioned(
                    top: -6,
                    right: -10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: badgeColor ?? const Color(0xFF2E66FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isEnabled
                    ? (isActive ? const Color(0xFF2E66FF) : const Color(0xFF776E65))
                    : const Color(0xFFBBADA0).withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
