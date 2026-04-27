import '../core/models.dart';
import '../core/l10n.dart';
import 'ai_models.dart';
import 'ai_text_service.dart';

class FallbackAiTextService implements AiTextService {
  const FallbackAiTextService({
    required this.primary,
    required this.fallback,
  });

  final AiTextService primary;
  final AiTextService fallback;

  @override
  AppLanguage get language => primary.language;

  @override
  Future<AiPhaseResponse> buildPhaseStory(GameSession session) {
    return _withFallback(() => primary.buildPhaseStory(session), () => fallback.buildPhaseStory(session));
  }

  @override
  Future<AiPhaseResponse> buildPhaseAnalysis(GameSession session) {
    return _withFallback(() => primary.buildPhaseAnalysis(session), () => fallback.buildPhaseAnalysis(session));
  }

  @override
  Future<AiFinalResponse> buildFinalReveal(GameSession session) {
    return _withFallback(() => primary.buildFinalReveal(session), () => fallback.buildFinalReveal(session));
  }

  Future<T> _withFallback<T>(
    Future<T> Function() primaryCall,
    Future<T> Function() fallbackCall,
  ) async {
    try {
      return await primaryCall().timeout(const Duration(seconds: 80));
    } catch (error) {
      return fallbackCall();
    }
  }

  @override
  Future<String> rawRequest({
    required String type,
    required String systemPrompt,
    required String prompt,
  }) {
    return _withFallback(
      () => primary.rawRequest(type: type, systemPrompt: systemPrompt, prompt: prompt),
      () => fallback.rawRequest(type: type, systemPrompt: systemPrompt, prompt: prompt),
    );
  }
}
