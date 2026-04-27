import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'ai/remote_backend_ai_text_service.dart';
import 'core/game_controller.dart';
import 'core/language_controller.dart';
import 'detective/detective_game_controller.dart';
import 'kadi/kadi_game_controller.dart';
import 'ui/blame_app.dart';

const _backendUrl = String.fromEnvironment('AI_BACKEND_URL');

void main() {
  if (_backendUrl.isEmpty) {
    throw StateError(
      'AI_BACKEND_URL is required. Build or run the app with '
      '--dart-define=AI_BACKEND_URL=https://your-render-service.onrender.com/blame/ai',
    );
  }

  final languageController = LanguageController();
  final aiTextService = _buildAiTextService(languageController);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: languageController),
        ChangeNotifierProvider(
            create: (_) => GameController(aiTextService: aiTextService)),
        ChangeNotifierProvider(
            create: (_) =>
                DetectiveGameController(aiTextService: aiTextService)),
        ChangeNotifierProvider(
            create: (_) => KadiGameController(aiTextService: aiTextService)),
      ],
      child: const BlameApp(),
    ),
  );
}

RemoteBackendAiTextService _buildAiTextService(
    LanguageController languageController) {
  return RemoteBackendAiTextService(
    endpoint: Uri.parse(_backendUrl),
    languageProvider: () => languageController.language,
  );
}
