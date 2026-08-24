import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_2048/main.dart';
import 'package:game_2048/screens/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    dotenv.testLoad(fileInput: 'SUPABASE_URL=\nSUPABASE_ANON_KEY=\n');
  });

  testWidgets('Game Arcade smoke test and navigation to 2048', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const Game2048App());
    await tester.pumpAndSettle();

    // Verify Arcade Hub is displayed
    expect(find.text('Game Arcade'), findsOneWidget);
    expect(find.text('2048 Classic'), findsWidgets);
    expect(find.text('Game Collection'), findsOneWidget);

    // Tap on the 2048 card to open 2048 GameScreen
    await tester.tap(find.text('2048 Classic').first);
    await tester.pumpAndSettle();

    // Verify 2048 game screen is now displayed
    expect(find.text('Arcade Hub'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);

    // Go back to Hub
    await tester.tap(find.text('Arcade Hub'));
    await tester.pumpAndSettle();

    expect(find.text('Game Arcade'), findsOneWidget);
  });

  testWidgets('Caro Gomoku navigation and gameplay smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const Game2048App());
    await tester.pumpAndSettle();

    final caroFinder = find.text('Caro (Gomoku)').first;
    expect(caroFinder, findsOneWidget);

    await tester.tap(caroFinder);
    await tester.pumpAndSettle();

    // Verify Caro Screen elements
    expect(find.text('Caro (Gomoku)'), findsWidgets);
    expect(find.text('VS AI Bot'), findsOneWidget);
    expect(find.text('Online Room'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);

    // Tap Online Room mode to open lobby sheet
    await tester.tap(find.text('Online Room'));
    await tester.pumpAndSettle();

    expect(find.text('Caro Online Multiplayer'), findsOneWidget);
    expect(find.text('Create Room'), findsOneWidget);
    expect(find.text('Join Room'), findsOneWidget);
  });

  testWidgets('Sudoku Master navigation, grid and controls smoke test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const Game2048App());
    await tester.pumpAndSettle();

    // Verify 3 Playable count
    expect(find.text('3 Playable • 3 Soon'), findsOneWidget);

    // Scroll and tap on Sudoku Master in Bento Grid
    final sudokuFinder = find.text('Sudoku Master').first;
    await tester.scrollUntilVisible(sudokuFinder, 200, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    await tester.tap(sudokuFinder);
    await tester.pumpAndSettle();

    // Verify Sudoku Screen elements
    expect(find.text('Sudoku Master'), findsWidgets);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
    expect(find.text('Mistakes: 0/3'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Erase'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Hint'), findsOneWidget);

    // Toggle Notes mode
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    expect(find.text('ON'), findsOneWidget);

    // Tap Undo
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    // Go back to Arcade Hub
    await tester.tap(find.text('Arcade Hub'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}




