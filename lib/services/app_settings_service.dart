import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// APP SETTINGS & STREAK SERVICE — Persistent Preferences & Daily Activity
/// ─────────────────────────────────────────────────────────────────────────────

class AppSettingsService extends ChangeNotifier {
  static const String _hapticKey = 'settings_haptic_enabled';
  static const String _soundKey = 'settings_sound_enabled';
  static const String _streakKey = 'user_daily_streak';
  static const String _lastActiveDateKey = 'user_last_active_date';

  bool _hapticEnabled = true;
  bool _soundEnabled = true;
  int _streakDays = 1;

  bool get hapticEnabled => _hapticEnabled;
  bool get soundEnabled => _soundEnabled;
  int get streakDays => _streakDays;

  AppSettingsService() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hapticEnabled = prefs.getBool(_hapticKey) ?? true;
      _soundEnabled = prefs.getBool(_soundKey) ?? true;

      // Calculate streak
      final lastDateStr = prefs.getString(_lastActiveDateKey);
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month}-${now.day}';

      if (lastDateStr != null) {
        final lastDateParts = lastDateStr.split('-').map(int.parse).toList();
        final lastDate = DateTime(lastDateParts[0], lastDateParts[1], lastDateParts[2]);
        final difference = DateTime(now.year, now.month, now.day).difference(lastDate).inDays;

        if (difference == 1) {
          // Consecutive day
          _streakDays = (prefs.getInt(_streakKey) ?? 1) + 1;
        } else if (difference > 1) {
          // Streak broken
          _streakDays = 1;
        } else {
          // Same day
          _streakDays = prefs.getInt(_streakKey) ?? 1;
        }
      } else {
        _streakDays = 1;
      }

      await prefs.setInt(_streakKey, _streakDays);
      await prefs.setString(_lastActiveDateKey, todayStr);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleHaptic() async {
    _hapticEnabled = !_hapticEnabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_hapticKey, _hapticEnabled);
    } catch (_) {}
  }

  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_soundKey, _soundEnabled);
    } catch (_) {}
  }
}
