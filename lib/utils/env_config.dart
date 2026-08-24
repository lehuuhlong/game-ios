import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// ENV CONFIG — Centralized Environment Variables Management
/// ─────────────────────────────────────────────────────────────────────────────
class EnvConfig {
  static bool _isLoaded = false;

  /// Loads environment variables from `.env` asset file.
  static Future<void> init() async {
    if (_isLoaded) return;
    try {
      await dotenv.load(fileName: ".env");
      _isLoaded = true;
      debugPrint('✓ Environment variables loaded successfully from .env');
    } catch (e) {
      debugPrint('Warning: Could not load .env file: $e');
    }
  }

  /// Supabase project URL
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL']?.trim() ?? '';

  /// Supabase Anon / Publishable Key
  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY']?.trim() ?? '';

  /// Check if Supabase configuration is present in environment
  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
