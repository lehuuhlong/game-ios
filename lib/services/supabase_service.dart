import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/env_config.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SUPABASE SERVICE — 100% Realtime Cloud Database Integration
/// ─────────────────────────────────────────────────────────────────────────────

class SupabaseService extends ChangeNotifier {
  static const String _usernameKey = 'arcade_user_nickname';
  static const String _avatarKey = 'arcade_user_avatar';
  static const String _supabaseUrlKey = 'arcade_supabase_url';
  static const String _supabaseAnonKey = 'arcade_supabase_anon_key';
  static const String _localUserIdKey = 'arcade_local_user_uuid';

  String _supabaseUrl = EnvConfig.supabaseUrl;
  String _supabaseAnonKeyVal = EnvConfig.supabaseAnonKey;

  bool _isInitialized = false;
  bool _isLoading = false;
  String _username = 'Player';
  String _avatar = '🌟';
  String? _userId;
  String? _errorMessage;

  List<LeaderboardEntry2048> _leaderboard2048 = [];
  List<LeaderboardEntryCaro> _leaderboardCaro = [];
  List<LeaderboardEntrySudoku> _leaderboardSudoku = [];

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String get username => _username;
  String get avatar => _avatar;
  String? get userId => _userId;
  String get supabaseUrl => _supabaseUrl;
  String get supabaseAnonKey => _supabaseAnonKeyVal;
  String? get errorMessage => _errorMessage;

  List<LeaderboardEntry2048> get leaderboard2048 => _leaderboard2048;
  List<LeaderboardEntryCaro> get leaderboardCaro => _leaderboardCaro;
  List<LeaderboardEntrySudoku> get leaderboardSudoku => _leaderboardSudoku;

  SupabaseService() {
    _loadLocalProfile();
  }

  bool get _isSupabaseReady {
    try {
      return Supabase.instance.isInitialized;
    } catch (_) {
      return false;
    }
  }

  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static final RegExp _uuidRegex = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static bool _isValidUuid(String? id) {
    if (id == null) return false;
    return _uuidRegex.hasMatch(id.trim());
  }

  /// Generates standard RFC 4122 v4 UUID
  static String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant RFC 4122

    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20, 32)}';
  }

  String get effectiveUserId => _effectiveUserId;

  String get _effectiveUserId {
    if (_isValidUuid(_userId)) return _userId!;
    _userId = _generateUuidV4();
    return _userId!;
  }


  Future<void> _loadLocalProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _username = prefs.getString(_usernameKey) ?? 'Player_${DateTime.now().millisecondsSinceEpoch % 10000}';
      _avatar = prefs.getString(_avatarKey) ?? '🌟';

      var localId = prefs.getString(_localUserIdKey);
      // Ensure user ID conforms to standard UUID v4 for PostgreSQL uuid column compatibility
      if (localId == null || !_isValidUuid(localId)) {
        localId = _generateUuidV4();
        await prefs.setString(_localUserIdKey, localId);
      }
      _userId = localId;

      final savedUrl = prefs.getString(_supabaseUrlKey);
      final savedKey = prefs.getString(_supabaseAnonKey);

      if (savedUrl != null && savedUrl.isNotEmpty) {
        _supabaseUrl = savedUrl;
      }
      if (savedKey != null && savedKey.isNotEmpty) {
        _supabaseAnonKeyVal = savedKey;
      }
      notifyListeners();

      if (_supabaseUrl.isNotEmpty && _supabaseAnonKeyVal.isNotEmpty) {
        await initSupabase(_supabaseUrl, _supabaseAnonKeyVal);
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  /// Initialize Supabase client and query live data from database.
  Future<bool> initSupabase(String url, String anonKey) async {
    if (url.isEmpty || anonKey.isEmpty) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (!_isSupabaseReady) {
        await Supabase.initialize(
          url: url.trim(),
          // ignore: deprecated_member_use
          anonKey: anonKey.trim(),
          authOptions: const FlutterAuthClientOptions(
            authFlowType: AuthFlowType.pkce,
          ),
        );
      }

      _supabaseUrl = url.trim();
      _supabaseAnonKeyVal = anonKey.trim();

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_supabaseUrlKey, _supabaseUrl);
      await prefs.setString(_supabaseAnonKey, _supabaseAnonKeyVal);

      // Attempt anonymous auth if enabled, or fall back to persistent local UUID
      final client = _client;
      if (client != null) {
        try {
          if (client.auth.currentUser == null) {
            final authRes = await client.auth.signInAnonymously();
            if (authRes.user?.id != null && _isValidUuid(authRes.user!.id)) {
              _userId = authRes.user!.id;
              await prefs.setString(_localUserIdKey, _userId!);
            }
          } else if (_isValidUuid(client.auth.currentUser?.id)) {
            _userId = client.auth.currentUser!.id;
            await prefs.setString(_localUserIdKey, _userId!);
          }
        } catch (authErr) {
          debugPrint('Anonymous Auth note (using local UUID): $authErr');
        }
      }

      _isInitialized = true;
      _isLoading = false;
      notifyListeners();

      // Sync player profile & load data from Supabase
      await syncProfile();
      await fetchLeaderboards();
      return true;
    } catch (e) {
      debugPrint('Supabase initialization warning: $e');
      _isInitialized = false;
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update local and cloud player profile in public.profiles.
  Future<void> updateProfile({required String username, required String avatar}) async {
    _username = username.trim().isEmpty ? 'Player' : username.trim();
    _avatar = avatar;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_usernameKey, _username);
      await prefs.setString(_avatarKey, _avatar);

      await syncProfile();
    } catch (_) {}
  }

  /// Sync profile with Supabase public.profiles table.
  Future<void> syncProfile() async {
    final client = _client;
    if (!_isInitialized || client == null) return;

    final uId = _effectiveUserId;
    try {
      await client.from('profiles').upsert({
        'id': uId,
        'username': _username,
        'avatar': _avatar,
        'updated_at': DateTime.now().toIso8601String(),
      });
      debugPrint('✓ Profile synced to Supabase for $_username (ID: $uId)');
    } catch (e) {
      debugPrint('Error syncing profile to Supabase: $e');
    }
  }

  /// Save 2048 game score directly to Supabase public.game_2048_scores.
  Future<void> save2048Score(int score, {int maxTile = 2048}) async {
    final client = _client;
    if (!_isInitialized || client == null || score <= 0) return;

    final uId = _effectiveUserId;
    try {
      await client.from('game_2048_scores').insert({
        'user_id': uId,
        'username': _username,
        'score': score,
        'max_tile': maxTile,
      });
      debugPrint('✓ Saved score $score to Supabase game_2048_scores');

      await fetchLeaderboards();
    } catch (e) {
      debugPrint('Error saving 2048 score to Supabase: $e');
    }
  }

  /// Save Caro match result directly to Supabase public.caro_matches.
  Future<void> saveCaroMatch({
    required String mode,
    String? difficulty,
    required String winner,
    required int totalMoves,
  }) async {
    final client = _client;
    if (!_isInitialized || client == null) return;

    final uId = _effectiveUserId;
    try {
      await client.from('caro_matches').insert({
        'user_id': uId,
        'username': _username,
        'mode': mode,
        'difficulty': difficulty,
        'winner': winner,
        'total_moves': totalMoves,
      });
      debugPrint('✓ Saved Caro match ($winner won) to Supabase caro_matches');

      await fetchLeaderboards();
    } catch (e) {
      debugPrint('Error saving Caro match to Supabase: $e');
    }
  }

  /// Save Sudoku game completion score & time to Supabase
  Future<void> saveSudokuScore({
    required String difficulty,
    required int timeSeconds,
    required int mistakes,
    required int score,
  }) async {
    final client = _client;
    if (!_isInitialized || client == null) return;

    final uId = _effectiveUserId;
    try {
      await client.from('sudoku_scores').insert({
        'user_id': uId,
        'username': _username,
        'difficulty': difficulty,
        'time_seconds': timeSeconds,
        'mistakes': mistakes,
        'score': score,
      });
      debugPrint('✓ Saved Sudoku score $score ($timeSeconds s) to Supabase sudoku_scores');

      await fetchLeaderboards();
    } catch (e) {
      debugPrint('Error saving Sudoku score to Supabase: $e');
    }
  }

  /// Fetch Global Leaderboards directly from Supabase PostgreSQL database.
  Future<void> fetchLeaderboards() async {
    final client = _client;
    if (!_isInitialized || client == null) {
      _leaderboard2048 = [];
      _leaderboardCaro = [];
      _leaderboardSudoku = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Query live 2048 scores from PostgreSQL table
      final res2048 = await client
          .from('game_2048_scores')
          .select('username, score, max_tile, user_id, created_at')
          .order('score', ascending: false)
          .limit(50);

      final List<LeaderboardEntry2048> entries2048 = [];
      for (final row in res2048 as List) {
        final uName = row['username'] as String? ?? 'Player';
        final uScore = row['score'] as int? ?? 0;
        final uId = row['user_id'] as String?;
        entries2048.add(
          LeaderboardEntry2048(
            username: uName,
            avatar: _getAvatarForName(uName),
            score: uScore,
            isCurrentUser: uId == _userId || uName == _username,
          ),
        );
      }
      _leaderboard2048 = entries2048;

      // 2. Query live Caro matches from PostgreSQL table
      final resCaro = await client
          .from('caro_matches')
          .select('username, winner, user_id, mode, difficulty')
          .eq('winner', 'x')
          .limit(100);

      final Map<String, int> winsMap = {};
      final Map<String, bool> userIsCurrent = {};

      for (final row in resCaro as List) {
        final name = row['username'] as String? ?? 'Player';
        winsMap[name] = (winsMap[name] ?? 0) + 1;
        if (row['user_id'] == _userId || name == _username) {
          userIsCurrent[name] = true;
        }
      }

      final List<LeaderboardEntryCaro> entriesCaro = winsMap.entries.map((e) {
        return LeaderboardEntryCaro(
          username: e.key,
          avatar: _getAvatarForName(e.key),
          wins: e.value,
          isCurrentUser: userIsCurrent[e.key] ?? false,
        );
      }).toList()
        ..sort((a, b) => b.wins.compareTo(a.wins));

      _leaderboardCaro = entriesCaro;

      // 3. Query live Sudoku scores from PostgreSQL table
      try {
        final resSudoku = await client
            .from('sudoku_scores')
            .select('username, score, difficulty, time_seconds, user_id, created_at')
            .order('score', ascending: false)
            .limit(50);

        final List<LeaderboardEntrySudoku> entriesSudoku = [];
        for (final row in resSudoku as List) {
          final uName = row['username'] as String? ?? 'Player';
          final uScore = row['score'] as int? ?? 0;
          final uDiff = row['difficulty'] as String? ?? 'easy';
          final uTime = row['time_seconds'] as int? ?? 0;
          final uId = row['user_id'] as String?;
          entriesSudoku.add(
            LeaderboardEntrySudoku(
              username: uName,
              avatar: _getAvatarForName(uName),
              score: uScore,
              difficulty: uDiff,
              timeSeconds: uTime,
              isCurrentUser: uId == _userId || uName == _username,
            ),
          );
        }
        _leaderboardSudoku = entriesSudoku;
      } catch (_) {
        // Table might not exist yet if not migrated
        _leaderboardSudoku = [];
      }

      _isLoading = false;
      debugPrint('✓ Fetched live Supabase: ${_leaderboard2048.length} 2048 scores, ${_leaderboardCaro.length} caro players, ${_leaderboardSudoku.length} sudoku scores.');
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching data from Supabase: $e');
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  String _getAvatarForName(String name) {
    if (name.contains('Alex') || name.contains('Master')) return '🦁';
    if (name.contains('King')) return '👑';
    if (name.contains('Pro') || name.contains('Pixel')) return '⚡';
    if (name.contains('Knight')) return '⚔️';
    if (name == _username) return _avatar;
    return '🎯';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DATA MODELS FOR LEADERBOARD
// ─────────────────────────────────────────────────────────────────────────────

class LeaderboardEntry2048 {
  final String username;
  final String avatar;
  final int score;
  final bool isCurrentUser;

  LeaderboardEntry2048({
    required this.username,
    required this.avatar,
    required this.score,
    required this.isCurrentUser,
  });
}

class LeaderboardEntryCaro {
  final String username;
  final String avatar;
  final int wins;
  final bool isCurrentUser;

  LeaderboardEntryCaro({
    required this.username,
    required this.avatar,
    required this.wins,
    required this.isCurrentUser,
  });
}

class LeaderboardEntrySudoku {
  final String username;
  final String avatar;
  final int score;
  final String difficulty;
  final int timeSeconds;
  final bool isCurrentUser;

  LeaderboardEntrySudoku({
    required this.username,
    required this.avatar,
    required this.score,
    required this.difficulty,
    required this.timeSeconds,
    required this.isCurrentUser,
  });
}

