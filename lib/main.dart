import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'games/caro/providers/caro_provider.dart';
import 'games/game_2048/providers/game_provider.dart';
import 'games/sudoku/providers/sudoku_provider.dart';
import 'screens/home_screen.dart';
import 'services/app_settings_service.dart';
import 'services/supabase_service.dart';
import 'utils/constants.dart';
import 'utils/env_config.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// MAIN — App entry point with Supabase Cloud Initialization
/// ─────────────────────────────────────────────────────────────────────────────

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env
  await EnvConfig.init();

  // Initialize Supabase Cloud Database at root startup if credentials exist
  if (EnvConfig.hasSupabaseConfig) {
    try {
      await Supabase.initialize(
        url: EnvConfig.supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: EnvConfig.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
    } catch (e) {
      debugPrint('Supabase main startup note: $e');
    }
  }


  // Lock to portrait on iOS for optimal gameplay
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // iOS-style status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarBrightness: Brightness.light,
    statusBarIconBrightness: Brightness.dark,
  ));

  runApp(const Game2048App());
}

class Game2048App extends StatelessWidget {
  const Game2048App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
        ChangeNotifierProvider(create: (_) => CaroProvider()),
        ChangeNotifierProvider(create: (_) => SudokuProvider()),
        ChangeNotifierProvider(create: (_) => AppSettingsService()),
        ChangeNotifierProvider(create: (_) => SupabaseService()),
      ],
      child: MaterialApp(
        title: 'Game Arcade',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: headerBackgroundColor,
          fontFamily: '.SF Pro Display', // iOS system font fallback
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFEDC22E),
            brightness: Brightness.light,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
