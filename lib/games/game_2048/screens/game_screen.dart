import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/constants.dart';
import '../providers/game_provider.dart';
import '../widgets/board_widget.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// GAME SCREEN — 2048 Main Gameplay Screen
/// ─────────────────────────────────────────────────────────────────────────────

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final game = context.read<GameProvider>();

    if (event.logicalKey == LogicalKeyboardKey.arrowUp ||
        event.logicalKey == LogicalKeyboardKey.keyW) {
      game.move(Direction.up);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
        event.logicalKey == LogicalKeyboardKey.keyS) {
      game.move(Direction.down);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.keyA) {
      game.move(Direction.left);
    } else if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.keyD) {
      game.move(Direction.right);
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        backgroundColor: headerBackgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              children: [
                _buildTopBar(context),
                const SizedBox(height: 4),
                _buildHeader(context),
                const SizedBox(height: 8),
                _buildSubtitle(),
                const SizedBox(height: 20),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: Stack(
                        children: [
                          const BoardWidget(),
                          _buildOverlay(context),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _buildInstructions(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        if (Navigator.canPop(context))
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEADBCE)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    CupertinoIcons.chevron_back,
                    size: 18,
                    color: Color(0xFF776E65),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    'Arcade Hub',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: darkTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final game = context.watch<GameProvider>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '2048',
          style: TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w900,
            color: darkTextColor,
            height: 1.0,
            letterSpacing: -1,
          ),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                _ScoreBox(label: 'SCORE', value: game.score),
                const SizedBox(width: 6),
                _ScoreBox(label: 'BEST', value: game.bestScore),
              ],
            ),
            const SizedBox(height: 8),
            _buildNewGameButton(context),
          ],
        ),
      ],
    );
  }

  Widget _buildNewGameButton(BuildContext context) {
    return Material(
      color: buttonColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          HapticFeedback.lightImpact();
          context.read<GameProvider>().newGame();
        },
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            'New Game',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        'Join the tiles, get to 2048!',
        style: TextStyle(
          fontSize: 15,
          color: darkTextColor.withValues(alpha: 0.7),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final game = context.watch<GameProvider>();
    final supabase = context.read<SupabaseService>();

    if (game.hasWon) {
      supabase.save2048Score(game.score);
      return _OverlayMessage(
        message: 'You Win! 🎉',
        color: const Color(0xFFEDC22E).withValues(alpha: 0.85),
        buttonLabel: 'Keep Playing',
        onPressed: () {
          HapticFeedback.lightImpact();
          game.continueAfterWin();
        },
        secondaryLabel: 'New Game',
        onSecondaryPressed: () {
          HapticFeedback.lightImpact();
          supabase.save2048Score(game.score);
          game.newGame();
        },
      );
    }

    if (game.isGameOver) {
      supabase.save2048Score(game.score);
      return _OverlayMessage(
        message: 'Game Over',
        color: headerBackgroundColor.withValues(alpha: 0.85),
        buttonLabel: 'Try Again',
        onPressed: () {
          HapticFeedback.lightImpact();
          supabase.save2048Score(game.score);
          game.newGame();
        },
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildInstructions() {
    return Text(
      'Swipe or use Arrow Keys to move tiles.\nWhen two tiles with the same number touch, they merge into one!',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        color: darkTextColor.withValues(alpha: 0.6),
        height: 1.4,
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  final String label;
  final int value;

  const _ScoreBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 72),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: scoreBoxColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFFEEE4DA),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(animation),
                child: FadeTransition(opacity: animation, child: child),
              );
            },
            child: Text(
              '$value',
              key: ValueKey<int>(value),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayMessage extends StatelessWidget {
  final String message;
  final Color color;
  final String buttonLabel;
  final VoidCallback onPressed;
  final String? secondaryLabel;
  final VoidCallback? onSecondaryPressed;

  const _OverlayMessage({
    required this.message,
    required this.color,
    required this.buttonLabel,
    required this.onPressed,
    this.secondaryLabel,
    this.onSecondaryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: 1.0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  color: message == 'Game Over' ? darkTextColor : Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              _overlayButton(buttonLabel, onPressed),
              if (secondaryLabel != null) ...[
                const SizedBox(height: 10),
                _overlayButton(secondaryLabel!, onSecondaryPressed!,
                    secondary: true),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _overlayButton(String label, VoidCallback onPressed,
      {bool secondary = false}) {
    return Material(
      color: secondary ? Colors.white.withValues(alpha: 0.3) : buttonColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
