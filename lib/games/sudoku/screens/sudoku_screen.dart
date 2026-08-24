import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../services/supabase_service.dart';
import '../models/sudoku_model.dart';
import '../providers/sudoku_provider.dart';
import '../widgets/sudoku_grid_widget.dart';
import '../widgets/sudoku_keypad_widget.dart';
import '../widgets/sudoku_toolbar_widget.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUDOKU MASTER SCREEN — Full 9x9 Logic Puzzle Experience
/// ─────────────────────────────────────────────────────────────────────────────

class SudokuScreen extends StatelessWidget {
  const SudokuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sudoku = context.watch<SudokuProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              _buildTopBar(context, sudoku),
              const SizedBox(height: 8),
              _buildDifficultySelector(context, sudoku),
              const SizedBox(height: 8),
              _buildStatusHeader(context, sudoku),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Stack(
                      children: [
                        const SudokuGridWidget(),
                        if (sudoku.status == SudokuGameStatus.paused)
                          _buildPausedOverlay(context, sudoku),
                        if (sudoku.isCompleted)
                          _buildVictoryOverlay(context, sudoku),
                        if (sudoku.isFailed)
                          _buildFailedOverlay(context, sudoku),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const SudokuToolbarWidget(),
              const SizedBox(height: 12),
              const SudokuKeypadWidget(),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, SudokuProvider sudoku) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            Navigator.maybePop(context);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFEADBCE)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.chevron_back,
                  size: 18,
                  color: Color(0xFF776E65),
                ),
                SizedBox(width: 4),
                Text(
                  'Arcade Hub',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF776E65),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Text(
          'Sudoku Master',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2C2825),
            letterSpacing: -0.5,
          ),
        ),
        IconButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            _showStatsDialog(context, sudoku);
          },
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFEADBCE)),
            ),
            child: const Icon(
              CupertinoIcons.chart_bar_alt_fill,
              size: 16,
              color: Color(0xFF776E65),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDifficultySelector(BuildContext context, SudokuProvider sudoku) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE8E2D7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _buildDifficultyTab(
            label: 'Easy',
            diff: SudokuDifficulty.easy,
            isSelected: sudoku.difficulty == SudokuDifficulty.easy,
            onTap: () => _changeDifficulty(context, sudoku, SudokuDifficulty.easy),
          ),
          _buildDifficultyTab(
            label: 'Medium',
            diff: SudokuDifficulty.medium,
            isSelected: sudoku.difficulty == SudokuDifficulty.medium,
            onTap: () => _changeDifficulty(context, sudoku, SudokuDifficulty.medium),
          ),
          _buildDifficultyTab(
            label: 'Hard',
            diff: SudokuDifficulty.hard,
            isSelected: sudoku.difficulty == SudokuDifficulty.hard,
            onTap: () => _changeDifficulty(context, sudoku, SudokuDifficulty.hard),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyTab({
    required String label,
    required SudokuDifficulty diff,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? const Color(0xFF2C2825) : const Color(0xFF8E8E93),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader(BuildContext context, SudokuProvider sudoku) {
    final minutes = (sudoku.elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (sudoku.elapsedSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEADBCE)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Mistakes Indicator
          Row(
            children: [
              const Icon(Icons.favorite_rounded, color: Color(0xFFFF4838), size: 16),
              const SizedBox(width: 6),
              Text(
                'Mistakes: ${sudoku.mistakes}/${SudokuProvider.maxMistakes}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2C2825),
                ),
              ),
            ],
          ),

          // Timer & Pause/Play
          GestureDetector(
            onTap: () {
              if (sudoku.status == SudokuGameStatus.playing) {
                sudoku.pauseGame();
              } else if (sudoku.status == SudokuGameStatus.paused) {
                sudoku.resumeGame();
              }
            },
            child: Row(
              children: [
                Icon(
                  sudoku.status == SudokuGameStatus.paused
                      ? CupertinoIcons.play_fill
                      : CupertinoIcons.pause_fill,
                  size: 14,
                  color: const Color(0xFF8F7A66),
                ),
                const SizedBox(width: 6),
                Text(
                  '$minutes:$seconds',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.0,
                    color: Color(0xFF2C2825),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVictoryOverlay(BuildContext context, SudokuProvider sudoku) {
    final minutes = (sudoku.elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (sudoku.elapsedSeconds % 60).toString().padLeft(2, '0');
    final score = _calculateScore(sudoku.difficulty, sudoku.elapsedSeconds, sudoku.mistakes);

    final supabase = context.read<SupabaseService>();
    supabase.saveSudokuScore(
      difficulty: sudoku.difficulty.name,
      timeSeconds: sudoku.elapsedSeconds,
      mistakes: sudoku.mistakes,
      score: score,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PUZZLE SOLVED! 🏆',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.green,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'You mastered this ${sudoku.difficulty.name.toUpperCase()} grid in $minutes:$seconds!',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF776E65),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F5F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatPill('Score', '$score pts'),
                    _buildStatPill('Time', '$minutes:$seconds'),
                    _buildStatPill('Mistakes', '${sudoku.mistakes}'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.maybePop(context),
                      child: const Text('Arcade Hub'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8F7A66),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => sudoku.startNewGame(sudoku.difficulty),
                      child: const Text('Play Again', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFailedOverlay(BuildContext context, SudokuProvider sudoku) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GAME OVER 💔',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFF4838),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'You made 3 mistakes on this puzzle.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF776E65),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => sudoku.restartCurrentPuzzle(),
                      child: const Text('Restart'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8F7A66),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => sudoku.startNewGame(sudoku.difficulty),
                      child: const Text('New Puzzle', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPausedOverlay(BuildContext context, SudokuProvider sudoku) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2C2825),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => sudoku.resumeGame(),
          icon: const Icon(CupertinoIcons.play_fill, size: 18),
          label: const Text('Resume Game', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }

  Widget _buildStatPill(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF776E65)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2C2825)),
        ),
      ],
    );
  }

  void _changeDifficulty(BuildContext context, SudokuProvider sudoku, SudokuDifficulty diff) {
    if (sudoku.difficulty == diff) return;

    if (sudoku.elapsedSeconds > 10 && !sudoku.isCompleted && !sudoku.isFailed) {
      showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: const Text('Start New Puzzle?'),
          content: Text('Switching to ${diff.name.toUpperCase()} will start a fresh game.'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.pop(ctx);
                sudoku.startNewGame(diff);
              },
              child: const Text('Start New'),
            ),
          ],
        ),
      );
    } else {
      sudoku.startNewGame(diff);
    }
  }

  void _showStatsDialog(BuildContext context, SudokuProvider sudoku) {
    final stats = sudoku.stats;

    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Sudoku Statistics'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            children: [
              _buildStatRow('Games Played:', '${stats.gamesPlayed}'),
              _buildStatRow('Games Won:', '${stats.gamesWon}'),
              _buildStatRow('Best (Easy):', _formatSeconds(stats.bestTimeEasy)),
              _buildStatRow('Best (Medium):', _formatSeconds(stats.bestTimeMedium)),
              _buildStatRow('Best (Hard):', _formatSeconds(stats.bestTimeHard)),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF776E65))),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF2C2825)),
          ),
        ],
      ),
    );
  }

  String _formatSeconds(int? seconds) {
    if (seconds == null) return '--:--';
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int _calculateScore(SudokuDifficulty diff, int seconds, int mistakes) {
    int baseScore;
    switch (diff) {
      case SudokuDifficulty.easy:
        baseScore = 2000;
        break;
      case SudokuDifficulty.medium:
        baseScore = 4000;
        break;
      case SudokuDifficulty.hard:
        baseScore = 7000;
        break;
    }
    final timePenalty = seconds * 4;
    final mistakePenalty = mistakes * 300;
    final finalScore = baseScore - timePenalty - mistakePenalty;
    return finalScore > 200 ? finalScore : 200;
  }
}
