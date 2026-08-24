import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sudoku_provider.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUDOKU KEYPAD WIDGET — 1-9 Digits with Remaining Counts
/// ─────────────────────────────────────────────────────────────────────────────

class SudokuKeypadWidget extends StatelessWidget {
  const SudokuKeypadWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final sudoku = context.watch<SudokuProvider>();
    final remaining = sudoku.remainingCounts;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(9, (index) {
        final number = index + 1;
        final countLeft = remaining[number] ?? 0;
        final isExhausted = countLeft <= 0;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: GestureDetector(
              onTap: isExhausted ? null : () => sudoku.inputNumber(number),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isExhausted
                      ? const Color(0xFFEADBCE).withValues(alpha: 0.3)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isExhausted
                        ? const Color(0xFFEADBCE).withValues(alpha: 0.4)
                        : const Color(0xFFD4C9BC),
                    width: 1.0,
                  ),
                  boxShadow: isExhausted
                      ? []
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$number',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: isExhausted
                            ? const Color(0xFFBBADA0).withValues(alpha: 0.5)
                            : const Color(0xFF2C2825),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isExhausted ? '✓' : '$countLeft',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: isExhausted
                            ? Colors.green.shade600
                            : const Color(0xFF776E65),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
