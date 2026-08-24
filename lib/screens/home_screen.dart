import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../games/caro/models/caro_model.dart';
import '../games/caro/providers/caro_provider.dart';
import '../games/caro/screens/caro_screen.dart';
import '../games/game_2048/providers/game_provider.dart';
import '../games/game_2048/screens/game_screen.dart';
import '../games/sudoku/providers/sudoku_provider.dart';
import '../games/sudoku/screens/sudoku_screen.dart';
import '../services/app_settings_service.dart';
import '../services/supabase_service.dart';
import '../utils/constants.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// HOME SCREEN — Game Arcade Hub & Launcher with Supabase Cloud Leaderboards
/// ─────────────────────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'All';
  int _currentHeroIndex = 0;
  final PageController _heroPageController = PageController();
  Timer? _heroTimer;

  final List<String> _categories = ['All', 'Popular', 'Puzzle', 'Strategy', 'Arcade'];

  @override
  void initState() {
    super.initState();
    _heroTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_heroPageController.hasClients) {
        final nextPage = (_currentHeroIndex + 1) % 3;
        _heroPageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final caroProvider = context.watch<CaroProvider>();
    final sudokuProvider = context.watch<SudokuProvider>();
    final settings = context.watch<AppSettingsService>();
    final supabase = context.watch<SupabaseService>();

    final hasActive2048 = gameProvider.score > 0 && !gameProvider.isGameOver;
    final hasActiveCaro = caroProvider.history.isNotEmpty && !caroProvider.isGameOver;


    return Scaffold(
      backgroundColor: const Color(0xFFF7F5F0),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── Top App Bar ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: _buildHeader(context, gameProvider, caroProvider, settings, supabase),
              ),
            ),

            // ── Quick Resume Banner (if any match active) ─────────────────
            if (hasActive2048 || hasActiveCaro)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: _buildResumeMatchBanner(context, hasActive2048, gameProvider, caroProvider),
                ),
              ),

            // ── Hero Carousel (Spotlight Games) ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: _buildHeroCarousel(context, gameProvider, caroProvider, sudokuProvider),
              ),
            ),

            // ── Achievements & Badges Rail ────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _buildAchievementsRail(context, gameProvider, caroProvider, sudokuProvider, settings),
              ),
            ),

            // ── Category Selector Pills ───────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: _buildCategorySelector(),
              ),
            ),

            // ── Section Title ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Game Collection',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2C2825),
                        letterSpacing: -0.5,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEADBCE).withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '3 Playable • 3 Soon',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: darkTextColor.withValues(alpha: 0.8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bento Grid Game Collection ────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: _buildBentoGrid(context, gameProvider, caroProvider, sudokuProvider),
            ),

            // ── Bottom Suggestion Banner ──────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: _buildIdeaSubmissionCard(context),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Header ─────────────────────────────────────────────────────────────

  Widget _buildHeader(
    BuildContext context,
    GameProvider game,
    CaroProvider caro,
    AppSettingsService settings,
    SupabaseService supabase,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Game Arcade',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF2C2825),
                  letterSpacing: -1.0,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      '${supabase.avatar} ${supabase.username}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF776E65),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (supabase.isInitialized) ...[
                    const SizedBox(width: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF7ED321),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Global Leaderboard Button
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                _showLeaderboardDialog(context, supabase);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEADBCE)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.emoji_events_rounded,
                      color: Color(0xFFEDC22E),
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Rank',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2C2825),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 6),

            // Daily Streak Badge
            GestureDetector(
              onTap: () => _showStreakDialog(context, settings),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEADBCE)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 3),
                    Text(
                      '${settings.streakDays}d',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2C2825),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 6),

            // Settings Button
            IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              onPressed: () => _showSettingsSheet(context, settings, supabase, game, caro),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFEADBCE)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  CupertinoIcons.gear_alt_fill,
                  size: 16,
                  color: Color(0xFF776E65),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Quick Resume Match Banner ──────────────────────────────────────────

  Widget _buildResumeMatchBanner(
    BuildContext context,
    bool hasActive2048,
    GameProvider game,
    CaroProvider caro,
  ) {
    final is2048 = hasActive2048;
    final title = is2048 ? 'In Progress: 2048 Classic' : 'In Progress: Caro Gomoku';
    final subtitle = is2048
        ? 'Current Score: ${game.score} pts'
        : '${caro.history.length} moves played • Turn ${caro.currentTurn == CaroPiece.x ? 'X' : 'O'}';
    final accentColor = is2048 ? const Color(0xFFEDC22E) : const Color(0xFF2E66FF);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              CupertinoIcons.play_circle_fill,
              color: accentColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2C2825),
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: darkTextColor.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              if (is2048) {
                _open2048Game(context);
              } else {
                _openCaroGame(context);
              }
            },
            child: const Text(
              'Resume',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Hero Carousel (Spotlight Games) ────────────────────────────────────

  Widget _buildHeroCarousel(
    BuildContext context,
    GameProvider game,
    CaroProvider caro,
    SudokuProvider sudoku,
  ) {
    final heroItems = [
      _HeroCardData(
        title: '2048 Classic',
        tagline: 'Join numbers & get to the 2048 tile!',
        badge: 'FEATURED • PUZZLE',
        gradientColors: const [Color(0xFFEDC22E), Color(0xFFF2B179)],
        iconWidget: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFFFAF8EF),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 8,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '2048',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF776E65),
              ),
            ),
          ),
        ),
        onTap: () => _open2048Game(context),
      ),
      _HeroCardData(
        title: 'Caro (Gomoku)',
        tagline: '5 in a Row Strategy • VS AI & Online Multiplayer',
        badge: 'NEW • STRATEGY',
        gradientColors: const [Color(0xFF2E66FF), Color(0xFF6B93FF)],
        iconWidget: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFFF3EDE2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD4C5B0)),
          ),
          child: const Center(
            child: Text(
              'X O',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2E66FF),
              ),
            ),
          ),
        ),
        onTap: () => _openCaroGame(context),
      ),
      _HeroCardData(
        title: 'Sudoku Master',
        tagline: '9x9 Logic Challenge • 3 Difficulties & Notes',
        badge: 'NEW • PUZZLE',
        gradientColors: const [Color(0xFF50E3C2), Color(0xFF4A90E2)],
        iconWidget: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: const Color(0xFFF3EDE2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD4C5B0)),
          ),
          child: const Center(
            child: Text(
              '9x9',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2A9D8F),
              ),
            ),
          ),
        ),
        onTap: () => _openSudokuGame(context),
      ),
    ];

    return Column(
      children: [
        SizedBox(
          height: 156,
          child: PageView.builder(
            controller: _heroPageController,
            onPageChanged: (index) {
              setState(() {
                _currentHeroIndex = index;
              });
            },
            itemCount: heroItems.length,
            itemBuilder: (context, index) {
              final item = heroItems[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: item.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: item.gradientColors.first.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () {
                      HapticFeedback.mediumImpact();
                      item.onTap();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          item.iconWidget,
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    item.badge,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.tagline,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              CupertinoIcons.play_arrow_solid,
                              color: Color(0xFF8F7A66),
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Indicator Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(heroItems.length, (index) {
            final isSelected = index == _currentHeroIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isSelected ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF8F7A66) : const Color(0xFFD4C5B0),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }

  // ─── Achievements & Badges Horizontal Rail ──────────────────────────────

  Widget _buildAchievementsRail(
    BuildContext context,
    GameProvider game,
    CaroProvider caro,
    SudokuProvider sudoku,
    AppSettingsService settings,
  ) {
    final achievements = [
      _AchievementData(
        title: 'Arcade Novice',
        desc: 'Begin your journey',
        icon: '🌟',
        isUnlocked: true,
      ),
      _AchievementData(
        title: '2048 Master',
        desc: 'Reach the 2048 tile',
        icon: '👑',
        isUnlocked: game.bestScore >= 2048,
      ),
      _AchievementData(
        title: 'Caro Grandmaster',
        desc: 'Win 5 Caro matches',
        icon: '⚔️',
        isUnlocked: (caro.stats.xWins + caro.stats.oWins) >= 5,
      ),
      _AchievementData(
        title: 'Sudoku Solver',
        desc: 'Solve your first Sudoku puzzle',
        icon: '🧩',
        isUnlocked: sudoku.stats.gamesWon >= 1,
      ),
      _AchievementData(
        title: 'Bot Conqueror',
        desc: 'Defeat the AI Bot',
        icon: '🤖',
        isUnlocked: caro.stats.aiWins > 0 || caro.stats.xWins > 0,
      ),
      _AchievementData(
        title: '3-Day Streak',
        desc: 'Play 3 days in a row',
        icon: '🔥',
        isUnlocked: settings.streakDays >= 3,
      ),
    ];

    return SizedBox(
      height: 72,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: achievements.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = achievements[index];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: item.isUnlocked ? Colors.white : const Color(0xFFEFECE6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: item.isUnlocked ? const Color(0xFFEADBCE) : const Color(0xFFDDD8CE),
              ),
              boxShadow: item.isUnlocked
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              children: [
                Text(
                  item.icon,
                  style: TextStyle(
                    fontSize: 24,
                    color: item.isUnlocked ? null : Colors.grey,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: item.isUnlocked ? const Color(0xFF2C2825) : const Color(0xFF8E8E93),
                      ),
                    ),
                    Text(
                      item.isUnlocked ? 'Unlocked ✓' : item.desc,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: item.isUnlocked ? const Color(0xFF417505) : const Color(0xFFA09B93),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─── Category Filter Pills ──────────────────────────────────────────────

  Widget _buildCategorySelector() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;

          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() {
                _selectedCategory = category;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF8F7A66) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFF8F7A66) : const Color(0xFFEADBCE),
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF8F7A66).withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : [],
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? Colors.white : darkTextColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Bento Grid Game Collection ─────────────────────────────────────────

  Widget _buildBentoGrid(
    BuildContext context,
    GameProvider game,
    CaroProvider caro,
    SudokuProvider sudoku,
  ) {
    final allGames = [
      _GameItem(
        id: '2048',
        title: '2048 Classic',
        tagline: 'Slide & Merge Numbers to 2048',
        category: 'Puzzle',
        icon: CupertinoIcons.square_grid_2x2_fill,
        themeColor: const Color(0xFFEDC22E),
        isReady: true,
        highScore: '${game.bestScore}',
        onTap: () => _open2048Game(context),
      ),
      _GameItem(
        id: 'caro',
        title: 'Caro (Gomoku)',
        tagline: '15x15 Grid • VS AI & Online',
        category: 'Strategy',
        icon: CupertinoIcons.circle_grid_hex_fill,
        themeColor: const Color(0xFF2E66FF),
        isReady: true,
        highScore: 'W: ${caro.stats.xWins + caro.stats.oWins}',
        onTap: () => _openCaroGame(context),
      ),
      _GameItem(
        id: 'sudoku',
        title: 'Sudoku Master',
        tagline: 'Classic 9x9 Logic Puzzle',
        category: 'Puzzle',
        icon: CupertinoIcons.number_square_fill,
        themeColor: const Color(0xFF50E3C2),
        isReady: true,
        highScore: sudoku.stats.gamesWon > 0 ? '${sudoku.stats.gamesWon} Won' : null,
        onTap: () => _openSudokuGame(context),
      ),

      _GameItem(
        id: 'snake',
        title: 'Snake Retro',
        tagline: 'Eat & Grow Classic',
        category: 'Arcade',
        icon: CupertinoIcons.waveform_path,
        themeColor: const Color(0xFF7ED321),
        isReady: false,
        onTap: () => _showComingSoonDialog(
          context,
          'Snake Retro',
          'Classic Retro Snake game with modern aesthetics!',
        ),
      ),
      _GameItem(
        id: 'brick',
        title: 'Brick Breaker',
        tagline: 'Bounce & Smash Blocks',
        category: 'Arcade',
        icon: CupertinoIcons.sparkles,
        themeColor: const Color(0xFFFF5E3A),
        isReady: false,
        onTap: () => _showComingSoonDialog(
          context,
          'Brick Breaker',
          'Physics brick breaker action game coming soon!',
        ),
      ),
      _GameItem(
        id: 'custom',
        title: 'Your Idea',
        tagline: 'New Game Coming Soon',
        category: 'Strategy',
        icon: CupertinoIcons.lightbulb_fill,
        themeColor: const Color(0xFF9013FE),
        isReady: false,
        onTap: () => _showIdeaDialog(context),
      ),
    ];

    final filteredGames = _selectedCategory == 'All'
        ? allGames
        : _selectedCategory == 'Popular'
            ? allGames.take(3).toList()
            : allGames.where((g) => g.category == _selectedCategory).toList();

    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.88,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final item = filteredGames[index];
          return _buildGridGameCard(context, item);
        },
        childCount: filteredGames.length,
      ),
    );
  }

  Widget _buildGridGameCard(BuildContext context, _GameItem item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isReady ? item.themeColor.withValues(alpha: 0.4) : const Color(0xFFEADBCE),
          width: item.isReady ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: item.themeColor.withValues(alpha: item.isReady ? 0.12 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.lightImpact();
            item.onTap();
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Icon + Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: item.themeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        item.icon,
                        color: item.themeColor,
                        size: 24,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: item.isReady
                            ? const Color(0xFF7ED321).withValues(alpha: 0.15)
                            : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.isReady ? 'PLAY' : 'SOON',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: item.isReady ? const Color(0xFF417505) : const Color(0xFF8E8E93),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Title & Category
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2C2825),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.tagline,
                  style: TextStyle(
                    fontSize: 11,
                    color: darkTextColor.withValues(alpha: 0.65),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 10),

                // Bottom Action / High Score
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.category,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: item.themeColor,
                      ),
                    ),
                    if (item.highScore != null)
                      Text(
                        'Best: ${item.highScore}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: darkTextColor.withValues(alpha: 0.8),
                        ),
                      )
                    else
                      const Icon(
                        CupertinoIcons.chevron_right,
                        size: 14,
                        color: Color(0xFFC7C7CC),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Idea Submission Bottom Card ────────────────────────────────────────

  Widget _buildIdeaSubmissionCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEADBCE)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF8F7A66).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              CupertinoIcons.lightbulb_fill,
              color: Color(0xFF8F7A66),
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Have a game idea?',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2C2825),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Let us know what game to build next!',
                  style: TextStyle(
                    fontSize: 12,
                    color: darkTextColor.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: buttonColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showIdeaDialog(context);
            },
            child: const Text(
              'Suggest',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Actions & Dialogs ──────────────────────────────────────────────────

  void _open2048Game(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => const GameScreen(),
      ),
    );
  }

  void _openCaroGame(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => const CaroScreen(),
      ),
    );
  }

  void _openSudokuGame(BuildContext context) {
    HapticFeedback.mediumImpact();
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => const SudokuScreen(),
      ),
    );
  }


  void _showComingSoonDialog(BuildContext context, String title, String description) {
    HapticFeedback.lightImpact();
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(description),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showIdeaDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Suggest a Game'),
        content: const Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text(
            'Have an idea for a new game (Sudoku, Flappy Bird, Snake, etc.)?\n\nSend your suggestions anytime!',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  void _showStreakDialog(BuildContext context, AppSettingsService settings) {
    showCupertinoDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Daily Activity Streak 🔥'),
        content: Padding(
          padding: const EdgeInsets.only(top: 10.0),
          child: Text(
            'You have maintained a ${settings.streakDays}-day streak!\n\nCome back daily to sharpen your mind and unlock more achievement badges.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  // ─── Global Leaderboard Dialog ──────────────────────────────────────────

  void _showLeaderboardDialog(BuildContext context, SupabaseService supabase) {
    supabase.fetchLeaderboards();

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => _LeaderboardSheet(supabase: supabase),
    );
  }

  // ─── Settings Sheet with Profile & Supabase Config ──────────────────────

  void _showSettingsSheet(
    BuildContext context,
    AppSettingsService settings,
    SupabaseService supabase,
    GameProvider game,
    CaroProvider caro,
  ) {
    final nameController = TextEditingController(text: supabase.username);

    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFFF7F5F0),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4C5B0),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      'Arcade Settings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2C2825),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 1. Player Profile Box
                  const Text(
                    'PLAYER PROFILE',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF776E65), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEADBCE)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF8EF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFEADBCE)),
                          ),
                          child: Text(supabase.avatar, style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CupertinoTextField(
                            controller: nameController,
                            placeholder: 'Enter Nickname',
                            decoration: null,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF2C2825)),
                            onSubmitted: (val) {
                              supabase.updateProfile(username: val, avatar: supabase.avatar);
                            },
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          child: const Text('Save', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                          onPressed: () {
                            supabase.updateProfile(username: nameController.text, avatar: supabase.avatar);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Profile updated!'), duration: Duration(seconds: 1)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Preferences Box
                  const Text(
                    'GAMEPLAY PREFERENCES',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF776E65), letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFEADBCE)),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(CupertinoIcons.waveform, color: Color(0xFF8F7A66)),
                          title: const Text('Haptic Feedback', style: TextStyle(fontWeight: FontWeight.w600)),
                          trailing: CupertinoSwitch(
                            value: settings.hapticEnabled,
                            onChanged: (_) => settings.toggleHaptic(),
                          ),
                        ),
                        const Divider(height: 1, indent: 50),
                        ListTile(
                          leading: const Icon(CupertinoIcons.speaker_2, color: Color(0xFF8F7A66)),
                          title: const Text('Sound Effects', style: TextStyle(fontWeight: FontWeight.w600)),
                          trailing: CupertinoSwitch(
                            value: settings.soundEnabled,
                            onChanged: (_) => settings.toggleSound(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 3. Cloud Sync Status
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFEADBCE)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(CupertinoIcons.cloud_fill, size: 18, color: Color(0xFF8F7A66)),
                            SizedBox(width: 8),
                            Text(
                              'Cloud Sync',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2C2825)),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: supabase.isInitialized
                                ? const Color(0xFF7ED321).withValues(alpha: 0.15)
                                : const Color(0xFFFF9500).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            supabase.isInitialized ? 'Connected 🟢' : 'Connecting... 🟡',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: supabase.isInitialized ? const Color(0xFF417505) : const Color(0xFFC07000),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8F7A66),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LEADERBOARD MODAL SHEET
// ─────────────────────────────────────────────────────────────────────────────

class _LeaderboardSheet extends StatefulWidget {
  final SupabaseService supabase;

  const _LeaderboardSheet({required this.supabase});

  @override
  State<_LeaderboardSheet> createState() => _LeaderboardSheetState();
}

class _LeaderboardSheetState extends State<_LeaderboardSheet> {
  int _selectedTab = 0; // 0 = 2048, 1 = Caro

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.72,
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFFF7F5F0),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
        child: Column(
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD4C5B0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 32),
                const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.emoji_events_rounded, color: Color(0xFFEDC22E), size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Global Leaderboard',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2C2825),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    widget.supabase.fetchLeaderboards();
                  },
                  icon: const Icon(CupertinoIcons.refresh, size: 20, color: Color(0xFF8F7A66)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Tab Selector
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFFE8E2D7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _tabButton('2048', 0, const Color(0xFFEDC22E)),
                  ),
                  Expanded(
                    child: _tabButton('Caro', 1, const Color(0xFF2E66FF)),
                  ),
                  Expanded(
                    child: _tabButton('Sudoku', 2, const Color(0xFF50E3C2)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // List Entries with live Supabase data
            Expanded(
              child: widget.supabase.isLoading
                  ? const Center(child: CupertinoActivityIndicator())
                  : _selectedTab == 0
                      ? _build2048Leaderboard()
                      : _selectedTab == 1
                          ? _buildCaroLeaderboard()
                          : _buildSudokuLeaderboard(),
            ),

          ],
        ),
      ),
    ),
  );
}

  Widget _tabButton(String label, int index, Color accentColor) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedTab = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? const Color(0xFF2C2825) : const Color(0xFF8E8E93),
            ),
          ),
        ),
      ),
    );
  }

  Widget _build2048Leaderboard() {
    final list = widget.supabase.leaderboard2048;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(CupertinoIcons.circle_grid_hex, size: 36, color: Color(0xFFD4C5B0)),
            const SizedBox(height: 10),
            const Text(
              'No 2048 scores in database yet.',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF776E65)),
            ),
            const SizedBox(height: 4),
            Text(
              'Play 2048 Classic to record your high score!',
              style: TextStyle(fontSize: 12, color: darkTextColor.withValues(alpha: 0.6)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = list[index];
        final rank = index + 1;
        return _buildRankRow(
          rank: rank,
          avatar: entry.avatar,
          name: entry.username,
          scoreLabel: '${entry.score} pts',
          isCurrentUser: entry.isCurrentUser,
          badgeColor: const Color(0xFFEDC22E),
        );
      },
    );
  }

  Widget _buildCaroLeaderboard() {
    final list = widget.supabase.leaderboardCaro;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(CupertinoIcons.flag_fill, size: 36, color: Color(0xFFD4C5B0)),
            const SizedBox(height: 10),
            const Text(
              'No Caro matches in database yet.',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF776E65)),
            ),
            const SizedBox(height: 4),
            Text(
              'Play and win a Caro match to rank!',
              style: TextStyle(fontSize: 12, color: darkTextColor.withValues(alpha: 0.6)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = list[index];
        final rank = index + 1;
        return _buildRankRow(
          rank: rank,
          avatar: entry.avatar,
          name: entry.username,
          scoreLabel: '${entry.wins} Wins',
          isCurrentUser: entry.isCurrentUser,
          badgeColor: const Color(0xFF2E66FF),
        );
      },
    );
  }

  Widget _buildSudokuLeaderboard() {
    final list = widget.supabase.leaderboardSudoku;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(CupertinoIcons.number_square_fill, size: 36, color: Color(0xFFD4C5B0)),
            const SizedBox(height: 10),
            const Text(
              'No Sudoku scores in database yet.',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF776E65)),
            ),
            const SizedBox(height: 4),
            Text(
              'Solve a Sudoku puzzle to place your score!',
              style: TextStyle(fontSize: 12, color: darkTextColor.withValues(alpha: 0.6)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = list[index];
        final rank = index + 1;
        final m = (entry.timeSeconds ~/ 60).toString().padLeft(2, '0');
        final s = (entry.timeSeconds % 60).toString().padLeft(2, '0');
        return _buildRankRow(
          rank: rank,
          avatar: entry.avatar,
          name: '${entry.username} (${entry.difficulty.toUpperCase()})',
          scoreLabel: '$m:$s • ${entry.score} pts',
          isCurrentUser: entry.isCurrentUser,
          badgeColor: const Color(0xFF50E3C2),
        );
      },
    );
  }


  Widget _buildRankRow({
    required int rank,
    required String avatar,
    required String name,
    required String scoreLabel,
    required bool isCurrentUser,
    required Color badgeColor,
  }) {
    String rankBadge;
    if (rank == 1) {
      rankBadge = '🥇';
    } else if (rank == 2) {
      rankBadge = '🥈';
    } else if (rank == 3) {
      rankBadge = '🥉';
    } else {
      rankBadge = '#$rank';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isCurrentUser ? badgeColor.withValues(alpha: 0.12) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrentUser ? badgeColor : const Color(0xFFEADBCE),
          width: isCurrentUser ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              rankBadge,
              style: TextStyle(
                fontSize: rank <= 3 ? 18 : 13,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF776E65),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          Text(avatar, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isCurrentUser ? '$name (You)' : name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isCurrentUser ? FontWeight.w900 : FontWeight.w700,
                color: const Color(0xFF2C2825),
              ),
            ),
          ),
          Text(
            scoreLabel,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SUPPORTING DATA CLASSES
// ─────────────────────────────────────────────────────────────────────────────

class _HeroCardData {
  final String title;
  final String tagline;
  final String badge;
  final List<Color> gradientColors;
  final Widget iconWidget;
  final VoidCallback onTap;

  _HeroCardData({
    required this.title,
    required this.tagline,
    required this.badge,
    required this.gradientColors,
    required this.iconWidget,
    required this.onTap,
  });
}

class _AchievementData {
  final String title;
  final String desc;
  final String icon;
  final bool isUnlocked;

  _AchievementData({
    required this.title,
    required this.desc,
    required this.icon,
    required this.isUnlocked,
  });
}

class _GameItem {
  final String id;
  final String title;
  final String tagline;
  final String category;
  final IconData icon;
  final Color themeColor;
  final bool isReady;
  final String? highScore;
  final VoidCallback onTap;

  const _GameItem({
    required this.id,
    required this.title,
    required this.tagline,
    required this.category,
    required this.icon,
    required this.themeColor,
    required this.isReady,
    this.highScore,
    required this.onTap,
  });
}
