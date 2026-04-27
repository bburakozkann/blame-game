import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:blame_game/ai/mock_ai_text_service.dart';
import 'package:blame_game/core/game_controller.dart';
import 'package:blame_game/core/language_controller.dart';
import 'package:blame_game/detective/detective_game_controller.dart';
import 'package:blame_game/kadi/kadi_game_controller.dart';
import 'package:blame_game/ui/blame_app.dart';

void main() {
  testWidgets('BLAME! opens on player setup', (WidgetTester tester) async {
    final ai = MockAiTextService();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => LanguageController()),
          ChangeNotifierProvider(
              create: (_) => GameController(aiTextService: ai)),
          ChangeNotifierProvider(
              create: (_) => DetectiveGameController(aiTextService: ai)),
          ChangeNotifierProvider(
              create: (_) => KadiGameController(aiTextService: ai)),
        ],
        child: const BlameApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));

    expect(find.text('OYUNCULAR'), findsOneWidget);
    expect(find.text('OYUN MODU'), findsOneWidget);
    expect(find.text('İsim ekle...'), findsOneWidget);
  });
}
