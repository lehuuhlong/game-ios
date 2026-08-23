import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/caro_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// CARO STORAGE SERVICE — Local Persistence & Statistics
/// ─────────────────────────────────────────────────────────────────────────────

class CaroStorageService {
  static const String _statsKey = 'caro_game_stats_v1';

  Future<CaroStats> loadStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_statsKey);
      if (raw != null) {
        final Map<String, dynamic> map = jsonDecode(raw);
        return CaroStats.fromJson(map);
      }
    } catch (_) {}
    return const CaroStats();
  }

  Future<void> saveStats(CaroStats stats) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode(stats.toJson());
      await prefs.setString(_statsKey, raw);
    } catch (_) {}
  }

  Future<void> clearStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_statsKey);
    } catch (_) {}
  }
}
