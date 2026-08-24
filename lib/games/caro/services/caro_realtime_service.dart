import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/caro_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO REALTIME SERVICE — Real-time Room Networking via Supabase Broadcast
/// ─────────────────────────────────────────────────────────────────────────────

class CaroRealtimeService {
  RealtimeChannel? _channel;
  String? _currentRoomCode;

  // Callbacks
  void Function(CaroOnlinePlayer player)? onPlayerJoined;
  void Function(int row, int col, CaroPiece piece)? onMoveReceived;
  void Function()? onRematchRequested;
  void Function()? onRematchAccepted;
  void Function(String emoji)? onEmojiReceived;
  void Function()? onPlayerLeft;
  void Function(String error)? onError;

  String? get currentRoomCode => _currentRoomCode;
  bool get isConnected => _channel != null;

  SupabaseClient? get _client {
    try {
      if (Supabase.instance.isInitialized) {
        return Supabase.instance.client;
      }
    } catch (_) {}
    return null;
  }

  /// Create a new room with given 6-digit room code and host player info
  Future<bool> createRoom({
    required String roomCode,
    required CaroOnlinePlayer host,
  }) async {
    await leaveRoom();

    final client = _client;
    if (client == null) {
      onError?.call('Supabase is not initialized. Please check connection.');
      return false;
    }

    try {
      _currentRoomCode = roomCode;
      final topic = 'caro_room_$roomCode';
      final channel = client.channel(topic);

      _setupListeners(channel, isHost: true, myId: host.id);

      channel.subscribe((status, [error]) {
        if (status == RealtimeSubscribeStatus.subscribed) {
          debugPrint('✓ Host subscribed to room: $topic');
        } else if (status == RealtimeSubscribeStatus.timedOut) {
          onError?.call('Connection timed out. Please try again.');
        }
      });

      _channel = channel;
      return true;
    } catch (e) {
      debugPrint('Error creating room: $e');
      onError?.call('Could not create room: $e');
      return false;
    }
  }

  /// Join an existing room with given 6-digit room code and guest player info
  Future<bool> joinRoom({
    required String roomCode,
    required CaroOnlinePlayer guest,
  }) async {
    await leaveRoom();

    final client = _client;
    if (client == null) {
      onError?.call('Supabase is not initialized. Please check connection.');
      return false;
    }

    try {
      _currentRoomCode = roomCode;
      final topic = 'caro_room_$roomCode';
      final channel = client.channel(topic);

      _setupListeners(channel, isHost: false, myId: guest.id);

      final completer = Completer<bool>();

      channel.subscribe((status, [error]) async {
        if (status == RealtimeSubscribeStatus.subscribed) {
          debugPrint('✓ Guest subscribed to room: $topic');

          // Send join broadcast event so Host knows Guest entered
          await Future.delayed(const Duration(milliseconds: 300));
          await channel.sendBroadcastMessage(
            event: 'join',
            payload: {
              'id': guest.id,
              'username': guest.username,
              'avatar': guest.avatar,
              'role': 'guest',
            },
          );

          if (!completer.isCompleted) completer.complete(true);
        } else if (status == RealtimeSubscribeStatus.timedOut) {
          if (!completer.isCompleted) completer.complete(false);
          onError?.call('Room connection timed out.');
        }
      });

      _channel = channel;
      return await completer.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () => false,
      );
    } catch (e) {
      debugPrint('Error joining room: $e');
      onError?.call('Could not join room: $e');
      return false;
    }
  }

  void _setupListeners(RealtimeChannel channel, {required bool isHost, required String myId}) {
    // 1. Player joined broadcast
    channel.onBroadcast(
      event: 'join',
      callback: (payload) {
        final senderId = payload['id'] as String? ?? '';
        if (senderId == myId) return; // ignore self

        final player = CaroOnlinePlayer.fromJson(payload);
        debugPrint('→ Player joined room: ${player.username}');
        onPlayerJoined?.call(player);
      },
    );

    // 1b. Host info broadcast for guest
    channel.onBroadcast(
      event: 'host_info',
      callback: (payload) {
        final senderId = payload['id'] as String? ?? '';
        if (senderId == myId) return;

        final player = CaroOnlinePlayer.fromJson(payload);
        debugPrint('→ Host info received: ${player.username}');
        onPlayerJoined?.call(player);
      },
    );


    // 2. Move broadcast
    channel.onBroadcast(
      event: 'move',
      callback: (payload) {
        final senderId = payload['sender_id'] as String? ?? '';
        if (senderId == myId) return; // ignore self

        final row = payload['row'] as int? ?? 0;
        final col = payload['col'] as int? ?? 0;
        final pieceStr = payload['piece'] as String? ?? 'x';
        final piece = pieceStr == 'x' ? CaroPiece.x : CaroPiece.o;

        debugPrint('→ Realtime move received: ($row, $col) by $pieceStr');
        onMoveReceived?.call(row, col, piece);
      },
    );

    // 3. Rematch request broadcast
    channel.onBroadcast(
      event: 'rematch_req',
      callback: (payload) {
        final senderId = payload['sender_id'] as String? ?? '';
        if (senderId == myId) return;
        debugPrint('→ Rematch requested by opponent');
        onRematchRequested?.call();
      },
    );

    // 4. Rematch accepted broadcast
    channel.onBroadcast(
      event: 'rematch_ack',
      callback: (payload) {
        final senderId = payload['sender_id'] as String? ?? '';
        if (senderId == myId) return;
        debugPrint('→ Rematch accepted by opponent');
        onRematchAccepted?.call();
      },
    );

    // 5. Emoji broadcast
    channel.onBroadcast(
      event: 'emoji',
      callback: (payload) {
        final senderId = payload['sender_id'] as String? ?? '';
        if (senderId == myId) return;
        final emoji = payload['emoji'] as String? ?? '👍';
        debugPrint('→ Emoji received: $emoji');
        onEmojiReceived?.call(emoji);
      },
    );

    // 6. Player left broadcast
    channel.onBroadcast(
      event: 'leave',
      callback: (payload) {
        final senderId = payload['sender_id'] as String? ?? '';
        if (senderId == myId) return;
        debugPrint('→ Opponent left room');
        onPlayerLeft?.call();
      },
    );
  }

  /// Send host player info back to guest
  Future<void> sendHostInfo(CaroOnlinePlayer host) async {
    final channel = _channel;
    if (channel == null) return;

    try {
      await channel.sendBroadcastMessage(
        event: 'host_info',
        payload: {
          'id': host.id,
          'username': host.username,
          'avatar': host.avatar,
          'role': 'host',
        },
      );
    } catch (e) {
      debugPrint('Error sending host info: $e');
    }
  }

  /// Broadcast a placed move to the opponent
  Future<void> sendMove({

    required String myId,
    required int row,
    required int col,
    required CaroPiece piece,
  }) async {
    final channel = _channel;
    if (channel == null) return;

    try {
      await channel.sendBroadcastMessage(
        event: 'move',
        payload: {
          'sender_id': myId,
          'row': row,
          'col': col,
          'piece': piece == CaroPiece.x ? 'x' : 'o',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        },
      );
    } catch (e) {
      debugPrint('Error broadcasting move: $e');
    }
  }

  /// Request a rematch from opponent
  Future<void> requestRematch(String myId) async {
    final channel = _channel;
    if (channel == null) return;

    try {
      await channel.sendBroadcastMessage(
        event: 'rematch_req',
        payload: {'sender_id': myId},
      );
    } catch (e) {
      debugPrint('Error sending rematch request: $e');
    }
  }

  /// Accept a rematch request
  Future<void> acceptRematch(String myId) async {
    final channel = _channel;
    if (channel == null) return;

    try {
      await channel.sendBroadcastMessage(
        event: 'rematch_ack',
        payload: {'sender_id': myId},
      );
    } catch (e) {
      debugPrint('Error sending rematch accept: $e');
    }
  }

  /// Broadcast an in-game emoji
  Future<void> sendEmoji(String myId, String emoji) async {
    final channel = _channel;
    if (channel == null) return;

    try {
      await channel.sendBroadcastMessage(
        event: 'emoji',
        payload: {
          'sender_id': myId,
          'emoji': emoji,
        },
      );
    } catch (e) {
      debugPrint('Error sending emoji: $e');
    }
  }

  /// Leave the current room and unsubscribe from broadcast channel
  Future<void> leaveRoom([String? myId]) async {
    final channel = _channel;
    if (channel != null) {
      try {
        if (myId != null) {
          await channel.sendBroadcastMessage(
            event: 'leave',
            payload: {'sender_id': myId},
          );
        }
        await channel.unsubscribe();
      } catch (_) {}
    }
    _channel = null;
    _currentRoomCode = null;
  }
}
