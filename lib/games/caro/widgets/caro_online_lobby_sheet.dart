import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../services/supabase_service.dart';
import '../models/caro_model.dart';
import '../providers/caro_provider.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO ONLINE LOBBY SHEET — Create Room (Host) or Join Room (Guest)
/// ─────────────────────────────────────────────────────────────────────────────

class CaroOnlineLobbySheet extends StatefulWidget {
  const CaroOnlineLobbySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CaroOnlineLobbySheet(),
    );
  }

  @override
  State<CaroOnlineLobbySheet> createState() => _CaroOnlineLobbySheetState();
}

class _CaroOnlineLobbySheetState extends State<CaroOnlineLobbySheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _joinCodeController = TextEditingController();
  bool _isCreating = false;
  bool _isJoining = false;
  bool _isDismissed = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _joinCodeController.dispose();
    super.dispose();
  }

  void _dismissIfOpen() {
    if (!_isDismissed && mounted) {
      _isDismissed = true;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final caro = context.watch<CaroProvider>();
    final supabase = context.watch<SupabaseService>();

    // For Host: when an opponent joins and status becomes playing, automatically dismiss sheet once
    if (caro.onlineStatus == CaroOnlineRoomStatus.playing && !_isDismissed) {
      _isDismissed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    }


    final isWaiting = caro.onlineStatus == CaroOnlineRoomStatus.waitingForOpponent &&
        caro.onlineRole == CaroOnlineRole.host;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 16,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF8EF),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD4C9BC),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF8F7A66).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text('🌐', style: TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Caro Online Multiplayer',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2C2825),
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      'Play real-time with a friend via Room Code',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF776E65),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Color(0xFFBBADA0), size: 28),
                onPressed: _dismissIfOpen,
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_errorMessage != null || caro.onlineError != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage ?? caro.onlineError!,
                      style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (isWaiting)
            _buildWaitingHostView(context, caro)
          else ...[
            // Tab Selector
            Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFEADBCE).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: const Color(0xFF2C2825),
                unselectedLabelColor: const Color(0xFF776E65),
                labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                tabs: const [
                  Tab(text: 'Create Room'),
                  Tab(text: 'Join Room'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tab Content
            SizedBox(
              height: 240,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildCreateTab(context, caro, supabase),
                  _buildJoinTab(context, caro, supabase),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Tab 1: Create Room ───────────────────────────────────────────────────────
  Widget _buildCreateTab(BuildContext context, CaroProvider caro, SupabaseService supabase) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEADBCE)),
          ),
          child: Row(
            children: [
              Text(
                supabase.avatar,
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supabase.username,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2C2825),
                      ),
                    ),
                    const Text(
                      'You are the Host (Piece X plays first)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF776E65),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isCreating
                ? null
                : () async {
                    setState(() {
                      _isCreating = true;
                      _errorMessage = null;
                    });
                    HapticFeedback.mediumImpact();

                    final success = await caro.createOnlineRoom(
                      username: supabase.username,
                      avatar: supabase.avatar,
                      userId: supabase.effectiveUserId,
                    );

                    if (mounted) {
                      setState(() => _isCreating = false);
                      if (!success) {
                        setState(() => _errorMessage = 'Could not create room. Please check your connection.');
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8F7A66),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isCreating
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_circle_outline_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Create Room Code',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ── Tab 2: Join Room ────────────────────────────────────────────────────────
  Widget _buildJoinTab(BuildContext context, CaroProvider caro, SupabaseService supabase) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 6-digit text input
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD4C9BC), width: 1.5),
          ),
          child: TextField(
            controller: _joinCodeController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 8,
              color: Color(0xFF2C2825),
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '000000',
              hintStyle: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 8,
                color: const Color(0xFFBBADA0).withValues(alpha: 0.4),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              suffixIcon: IconButton(
                icon: const Icon(Icons.content_paste_rounded, color: Color(0xFF8F7A66)),
                tooltip: 'Paste code',
                onPressed: () async {
                  final data = await Clipboard.getData('text/plain');
                  if (data?.text != null) {
                    final digits = data!.text!.replaceAll(RegExp(r'\D'), '');
                    if (digits.length <= 6) {
                      _joinCodeController.text = digits;
                    }
                  }
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _isJoining
                ? null
                : () async {
                    final code = _joinCodeController.text.trim();
                    if (code.length != 6) {
                      setState(() => _errorMessage = 'Please enter a valid 6-digit room code');
                      return;
                    }

                    setState(() {
                      _isJoining = true;
                      _errorMessage = null;
                    });
                    HapticFeedback.mediumImpact();

                    final success = await caro.joinOnlineRoom(
                      roomCode: code,
                      username: supabase.username,
                      avatar: supabase.avatar,
                      userId: supabase.effectiveUserId,
                    );

                    if (mounted) {
                      if (success) {
                        _dismissIfOpen();
                      } else {
                        setState(() {
                          _isJoining = false;
                          _errorMessage = 'Room not found or currently full.';
                        });
                      }
                    }
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5E8B7E),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: _isJoining
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login_rounded, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Join Room Now',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ── Waiting Host View ───────────────────────────────────────────────────────
  Widget _buildWaitingHostView(BuildContext context, CaroProvider caro) {
    final code = caro.roomCode ?? '------';
    final formattedCode = code.length == 6
        ? '${code.substring(0, 3)} ${code.substring(3, 6)}'
        : code;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEADBCE)),
          ),
          child: Column(
            children: [
              const Text(
                'YOUR ROOM CODE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: Color(0xFF776E65),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: code));
                  HapticFeedback.selectionClick();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Room code $code copied to clipboard'),
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8F7A66).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF8F7A66).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formattedCode,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          color: Color(0xFF2C2825),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.copy_rounded, color: Color(0xFF8F7A66), size: 22),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF8F7A66),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Waiting for Player 2 to join...',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF776E65),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton(
            onPressed: () {
              caro.leaveOnlineRoom();
              _dismissIfOpen();
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFD4C9BC)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text(
              'Cancel Room',
              style: TextStyle(
                color: Color(0xFF776E65),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
