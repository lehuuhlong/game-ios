import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../services/supabase_service.dart';
import '../models/caro_model.dart';
import '../providers/caro_provider.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO ONLINE STATUS HEADER — In-game Match Status, Opponent Info & Emojis
/// ─────────────────────────────────────────────────────────────────────────────

class CaroOnlineStatusHeader extends StatelessWidget {
  const CaroOnlineStatusHeader({super.key});

  static const List<String> _quickEmojis = ['🔥', '👍', '😮', '😂', '🧠', '👏'];

  @override
  Widget build(BuildContext context) {
    final caro = context.watch<CaroProvider>();
    final supabase = context.watch<SupabaseService>();

    if (caro.gameMode != CaroGameMode.online) return const SizedBox.shrink();

    final isHost = caro.onlineRole == CaroOnlineRole.host;
    final myPiece = isHost ? 'X' : 'O';
    final myColor = isHost ? const Color(0xFFE76F51) : const Color(0xFF2A9D8F);

    final opponentPiece = isHost ? 'O' : 'X';
    final opponentColor = isHost ? const Color(0xFF2A9D8F) : const Color(0xFFE76F51);

    final myTurn = caro.isMyTurn;
    final opponentName = caro.opponent?.username ?? 'Waiting...';
    final opponentAvatar = caro.opponent?.avatar ?? '⏳';

    final roomCode = caro.roomCode ?? '------';
    final formattedCode = roomCode.length == 6
        ? '${roomCode.substring(0, 3)} ${roomCode.substring(3, 6)}'
        : roomCode;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: const Color(0xFFEADBCE)),
      ),
      child: Column(
        children: [
          // Top row: Room code badge + turn indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Room Code pill
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: roomCode));
                  HapticFeedback.selectionClick();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Room code $roomCode copied to clipboard'),
                      duration: const Duration(seconds: 1),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8F7A66).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.meeting_room_outlined, size: 14, color: Color(0xFF8F7A66)),
                      const SizedBox(width: 4),
                      Text(
                        'Room $formattedCode',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2C2825),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.copy_rounded, size: 12, color: Color(0xFF8F7A66)),
                    ],
                  ),
                ),
              ),

              // Turn Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: myTurn
                      ? Colors.green.withValues(alpha: 0.12)
                      : Colors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: myTurn ? Colors.green : Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      myTurn ? 'Your Turn ($myPiece)' : 'Opponent\'s Turn ($opponentPiece)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: myTurn ? Colors.green.shade800 : Colors.orange.shade800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Player 1 vs Player 2 Cards
          Row(
            children: [
              // You
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: myTurn ? myColor.withValues(alpha: 0.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: myTurn ? myColor.withValues(alpha: 0.5) : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(supabase.avatar, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${supabase.username} (You)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2C2825),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Piece $myPiece',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: myColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('⚡', style: TextStyle(fontSize: 14)),
              ),

              // Opponent
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: !myTurn && caro.opponent != null
                        ? opponentColor.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: !myTurn && caro.opponent != null
                          ? opponentColor.withValues(alpha: 0.5)
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(opponentAvatar, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opponentName,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2C2825),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Piece $opponentPiece',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: opponentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Emoji reactions bar
          if (caro.onlineStatus == CaroOnlineRoomStatus.playing) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F5F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'React:',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF776E65),
                    ),
                  ),
                  Row(
                    children: _quickEmojis.map((emoji) {
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          caro.sendOnlineEmoji(emoji);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(emoji, style: const TextStyle(fontSize: 16)),
                        ),
                      );
                    }).toList(),
                  ),
                  if (caro.latestEmoji != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        caro.latestEmoji!,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
