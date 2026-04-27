import '../core/models.dart';
import '../core/l10n.dart';
import 'ai_models.dart';

abstract class AiTextService {
  AppLanguage get language;

  Future<AiPhaseResponse> buildPhaseStory(GameSession session);
  Future<AiPhaseResponse> buildPhaseAnalysis(GameSession session);
  Future<AiFinalResponse> buildFinalReveal(GameSession session);

  // Dedektif modu için ham istek
  Future<String> rawRequest({
    required String type,
    required String systemPrompt,
    required String prompt,
  });
}
