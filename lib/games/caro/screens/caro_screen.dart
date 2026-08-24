import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../services/supabase_service.dart';
import '../models/caro_model.dart';
import '../providers/caro_provider.dart';
import '../widgets/caro_board_widget.dart';
import '../widgets/caro_online_lobby_sheet.dart';
import '../widgets/caro_online_status_header.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO SCREEN — Gomoku Main Gameplay Screen (VS AI Bot & Online Realtime)
/// ─────────────────────────────────────────────────────────────────────────────

class CaroScreen extends StatelessWidget {
  const CaroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final caro = context.watch<CaroProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              _buildTopBar(context, caro),
              const SizedBox(height: 8),
              _buildModeSelector(context, caro),
              const SizedBox(height: 8),
              if (caro.gameMode == CaroGameMode.online)
                const CaroOnlineStatusHeader()
              else
                _buildTurnBanner(context, caro),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Stack(
                      children: [
                        const CaroBoardWidget(),
                        if (caro.isGameOver) _buildWinOverlay(context, caro),
                        if (caro.gameMode == CaroGameMode.online &&
                            caro.onlineStatus == CaroOnlineRoomStatus.opponentLeft)
                          _buildOpponentLeftOverlay(context, caro),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              _buildControlBar(context, caro),
              const SizedBox(height: 6),
              Text(
                caro.gameMode == CaroGameMode.online
                    ? '⚡ Real-time Online Match • Tap to place a piece on your turn'
                    : '💡 Tap to place a piece • Pinch with two fingers to zoom / pan board',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.black.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, CaroProvider caro) {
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
          'Caro (Gomoku)',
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
            _showStatsDialog(context, caro);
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

  Widget _buildModeSelector(BuildContext context, CaroProvider caro) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E2D7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSegmentOption(
                    label: 'VS AI Bot',
                    icon: Icons.smart_toy_rounded,
                    isSelected: caro.gameMode == CaroGameMode.pve,
                    onTap: () => caro.setGameMode(CaroGameMode.pve),
                  ),
                ),
                Expanded(
                  child: _buildSegmentOption(
                    label: 'Online Room',
                    icon: Icons.wifi_rounded,
                    isSelected: caro.gameMode == CaroGameMode.online,
                    onTap: () {
                      if (caro.gameMode != CaroGameMode.online) {
                        caro.setGameMode(CaroGameMode.online);
                        CaroOnlineLobbySheet.show(context);
                      } else if (caro.onlineStatus == CaroOnlineRoomStatus.idle ||
                          caro.onlineStatus == CaroOnlineRoomStatus.waitingForOpponent) {
                        CaroOnlineLobbySheet.show(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        if (caro.gameMode == CaroGameMode.pve) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showDifficultyActionSheet(context, caro),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEADBCE)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getDifficultyLabel(caro.difficulty),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF776E65),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    CupertinoIcons.chevron_down,
                    size: 12,
                    color: Color(0xFF776E65),
                  ),
                ],
              ),
            ),
          ),
        ] else if (caro.gameMode == CaroGameMode.online &&
            caro.onlineStatus == CaroOnlineRoomStatus.idle) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => CaroOnlineLobbySheet.show(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF8F7A66),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.meeting_room_outlined, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text(
                    'Lobby',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSegmentOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? const Color(0xFF2C2825) : const Color(0xFF8E8E93),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? const Color(0xFF2C2825) : const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTurnBanner(BuildContext context, CaroProvider caro) {
    final isX = caro.currentTurn == CaroPiece.x;
    final isBotThinking = caro.isAiThinking;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEADBCE)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildPlayerCard(
            label: 'You (X)',
            piece: CaroPiece.x,
            isActive: isX && !caro.isGameOver,
            color: const Color(0xFF2E66FF),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF2EFE9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: isBotThinking
                ? const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Bot thinking...',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                      ),
                    ],
                  )
                : Text(
                    'Turn: ${isX ? 'X' : 'O'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isX ? const Color(0xFF2E66FF) : const Color(0xFFFF4838),
                    ),
                  ),
          ),
          _buildPlayerCard(
            label: 'AI Bot (O)',
            piece: CaroPiece.o,
            isActive: !isX && !caro.isGameOver,
            color: const Color(0xFFFF4838),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard({
    required String label,
    required CaroPiece piece,
    required bool isActive,
    required Color color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? color.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isActive ? color : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                piece == CaroPiece.x ? 'X' : 'O',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: isActive ? color : const Color(0xFF776E65),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar(BuildContext context, CaroProvider caro) {
    if (caro.gameMode == CaroGameMode.online) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFE76F51),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: const Color(0xFFE76F51).withValues(alpha: 0.3)),
                ),
              ),
              onPressed: () {
                HapticFeedback.selectionClick();
                _showLeaveRoomConfirm(context, caro);
              },
              icon: const Icon(CupertinoIcons.square_arrow_left, size: 16),
              label: const Text(
                'Leave Room',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8F7A66),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                if (caro.onlineStatus == CaroOnlineRoomStatus.idle ||
                    caro.onlineStatus == CaroOnlineRoomStatus.waitingForOpponent) {
                  CaroOnlineLobbySheet.show(context);
                } else if (caro.onlineStatus == CaroOnlineRoomStatus.rematchRequested) {
                  caro.acceptOnlineRematch();
                } else {
                  caro.requestOnlineRematch();
                }
              },
              icon: Icon(
                caro.onlineStatus == CaroOnlineRoomStatus.rematchRequested
                    ? Icons.check_circle_outline_rounded
                    : CupertinoIcons.arrow_counterclockwise,
                size: 16,
              ),
              label: Text(
                caro.onlineStatus == CaroOnlineRoomStatus.rematchRequested
                    ? 'Accept Rematch'
                    : (caro.rematchRequestedByMe ? 'Waiting...' : 'Rematch'),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF776E65),
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFFEADBCE)),
              ),
            ),
            onPressed: caro.canUndo ? () => caro.undoMove() : null,
            icon: const Icon(CupertinoIcons.arrow_uturn_left, size: 16),
            label: const Text(
              'Undo',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8F7A66),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              caro.newGame();
            },
            icon: const Icon(CupertinoIcons.arrow_counterclockwise, size: 16),
            label: const Text(
              'New Game',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWinOverlay(BuildContext context, CaroProvider caro) {
    String title;
    String subtitle;
    Color badgeColor;

    if (caro.gameMode == CaroGameMode.online) {
      final isHost = caro.onlineRole == CaroOnlineRole.host;
      final myPiece = isHost ? CaroPiece.x : CaroPiece.o;

      if (caro.winResult != null) {
        final winner = caro.winResult!.winner;
        if (winner == myPiece) {
          title = 'VICTORY! 🏆';
          subtitle = 'Congratulations! You connected 5 pieces in a row!';
          badgeColor = Colors.green;
        } else {
          title = 'DEFEAT! ⚔️';
          subtitle = '${caro.opponent?.username ?? "Opponent"} connected 5 pieces in a row!';
          badgeColor = const Color(0xFFFF4838);
        }
      } else {
        title = 'DRAW GAME! 🤝';
        subtitle = 'The board is full with no remaining valid moves!';
        badgeColor = const Color(0xFF8F7A66);
      }
    } else if (caro.winResult != null) {
      final winner = caro.winResult!.winner;
      if (winner == CaroPiece.x) {
        title = 'VICTORY! 🎉';
        subtitle = 'You defeated the smart AI bot!';
        badgeColor = const Color(0xFF2E66FF);
      } else {
        title = 'BOT WINS! 🤖';
        subtitle = 'AI Bot formed 5 pieces in a row!';
        badgeColor = const Color(0xFFFF4838);
      }
    } else {
      title = 'DRAW GAME! 🤝';
      subtitle = 'The board is full with no valid moves left!';
      badgeColor = const Color(0xFF8F7A66);
    }

    final supabase = context.read<SupabaseService>();
    final winnerStr = caro.winResult != null
        ? (caro.winResult!.winner == CaroPiece.x ? 'x' : 'o')
        : 'draw';

    supabase.saveCaroMatch(
      mode: caro.gameMode == CaroGameMode.online ? 'online' : 'pve',
      difficulty: caro.gameMode == CaroGameMode.pve ? caro.difficulty.name : null,
      winner: winnerStr,
      totalMoves: caro.history.length,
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
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: badgeColor,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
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
                      onPressed: () {
                        if (caro.gameMode == CaroGameMode.online) {
                          caro.leaveOnlineRoom();
                        }
                        Navigator.maybePop(context);
                      },
                      child: Text(caro.gameMode == CaroGameMode.online ? 'Leave Room' : 'Lobby'),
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
                      onPressed: () {
                        if (caro.gameMode == CaroGameMode.online) {
                          if (caro.onlineStatus == CaroOnlineRoomStatus.rematchRequested) {
                            caro.acceptOnlineRematch();
                          } else {
                            caro.requestOnlineRematch();
                          }
                        } else {
                          caro.newGame();
                        }
                      },
                      child: Text(
                        caro.gameMode == CaroGameMode.online
                            ? (caro.onlineStatus == CaroOnlineRoomStatus.rematchRequested
                                ? 'Accept Rematch'
                                : (caro.rematchRequestedByMe ? 'Waiting...' : 'Rematch'))
                            : 'Play Again',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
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

  Widget _buildOpponentLeftOverlay(BuildContext context, CaroProvider caro) {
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
                'OPPONENT LEFT THE ROOM 🚪',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFE76F51),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Your opponent disconnected or left the match.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF776E65),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8F7A66),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => caro.leaveOnlineRoom(),
                  child: const Text('Back to Lobby', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLeaveRoomConfirm(BuildContext context, CaroProvider caro) {
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Leave Match Room'),
        content: const Text('Are you sure you want to leave this online match?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Stay'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () {
              Navigator.pop(ctx);
              caro.leaveOnlineRoom();
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  void _showDifficultyActionSheet(BuildContext context, CaroProvider caro) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Select AI Bot Difficulty'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              caro.setDifficulty(CaroDifficulty.easy);
              Navigator.pop(ctx);
            },
            child: const Text('Easy (Beginner)'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              caro.setDifficulty(CaroDifficulty.medium);
              Navigator.pop(ctx);
            },
            child: const Text('Medium (Standard)'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              caro.setDifficulty(CaroDifficulty.hard);
              Navigator.pop(ctx);
            },
            child: const Text('Hard (Challenging)'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _showStatsDialog(BuildContext context, CaroProvider caro) {
    final stats = caro.stats;

    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Match Statistics'),
        content: Padding(
          padding: const EdgeInsets.only(top: 12.0),
          child: Column(
            children: [
              _buildStatRow('Total Matches:', '${stats.totalGames}'),
              _buildStatRow('Player Wins (X):', '${stats.xWins}'),
              _buildStatRow('Opponent Wins (O):', '${stats.oWins}'),
              _buildStatRow('AI Bot Wins:', '${stats.aiWins}'),
              _buildStatRow('Draws:', '${stats.draws}'),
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
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF776E65)),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2C2825),
            ),
          ),
        ],
      ),
    );
  }

  String _getDifficultyLabel(CaroDifficulty diff) {
    switch (diff) {
      case CaroDifficulty.easy:
        return 'Bot: Easy';
      case CaroDifficulty.medium:
        return 'Bot: Medium';
      case CaroDifficulty.hard:
        return 'Bot: Hard';
    }
  }
}
