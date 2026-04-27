import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/l10n.dart';
import '../core/models.dart';
import 'ai_models.dart';
import 'ai_response_parser.dart';
import 'ai_text_service.dart';
import 'prompt_builder.dart';

class RemoteBackendAiTextService implements AiTextService {
  RemoteBackendAiTextService({
    required this.endpoint,
    AppLanguage Function()? languageProvider,
    http.Client? client,
  })  : _languageProvider = languageProvider ?? (() => AppLanguage.tr),
        _client = client ?? http.Client();

  final Uri endpoint;
  final AppLanguage Function() _languageProvider;
  final http.Client _client;
  final AiResponseParser _parser = const AiResponseParser();

  @override
  AppLanguage get language => _languageProvider();

  PromptBuilder get _promptBuilder => PromptBuilder(language: language);

  @override
  Future<AiPhaseResponse> buildPhaseStory(GameSession session) async {
    final fallback = _fallbackPhase(session);
    try {
      final raw = await rawRequest(
        type: 'phase_story',
        systemPrompt: _promptBuilder.systemPrompt(),
        prompt: _promptBuilder.phaseStoryPrompt(session),
      );
      final parsed = _parser.parsePhase(raw, fallback: fallback);
      if (parsed.phaseIntro.isNotEmpty) return parsed;
    } catch (e) {
      print('buildPhaseStory error: $e');
    }
    return fallback;
  }

  @override
  Future<AiPhaseResponse> buildPhaseAnalysis(GameSession session) async {
    final fallback = _fallbackPhase(session);
    try {
      final raw = await rawRequest(
        type: 'phase_analysis',
        systemPrompt: _promptBuilder.systemPrompt(),
        prompt: _promptBuilder.phaseAnalysisPrompt(session),
      );
      final parsed = _parser.parsePhase(raw, fallback: fallback);
      if (parsed.phaseIntro.isNotEmpty) return parsed;
    } catch (e) {
      print('buildPhaseAnalysis error: $e');
    }
    return fallback;
  }

  @override
  Future<AiFinalResponse> buildFinalReveal(GameSession session) async {
    final fallback = _fallbackFinal(session);
    try {
      final raw = await rawRequest(
        type: 'final_reveal',
        systemPrompt: _promptBuilder.systemPrompt(),
        prompt: _promptBuilder.finalRevealPrompt(session),
      );
      final parsed = _parser.parseFinal(raw, fallback: fallback);
      if (parsed.finalStory.isNotEmpty) return parsed;
    } catch (e) {
      print('buildFinalReveal error: $e');
    }
    return fallback;
  }

  @override
  Future<String> rawRequest({
    required String type,
    required String systemPrompt,
    required String prompt,
  }) async {
    final response = await _client.post(
      endpoint,
      headers: const {'content-type': 'application/json'},
      body: jsonEncode({
        'type': type,
        'systemPrompt': systemPrompt,
        'prompt': prompt,
      }),
    ).timeout(const Duration(seconds: 90));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Backend error ${response.statusCode}: ${response.body}');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return payload['text'] as String? ?? '';
  }

  AiPhaseResponse _fallbackPhase(GameSession session) {
    final target = session.accusiblePlayers.first.name;
    return AiPhaseResponse(
      phaseIntro: 'Bağlantı kesildi ama oyun devam ediyor.',
      targetedPlayer: target,
      suspicionShift: '$target şüpheli görünüyor.',
      newStoryDetail: 'Detay yok.',
      judgeLine: session.judgeName.isEmpty ? '' : '${session.judgeName} hakimlik yapıyor.',
      roastLines: const ['Sistem tökezledi ama masa durmadı.'],
      memoryUpdate: StoryMemory(
        phaseSummary: 'Fallback.',
        strongestSuspect: target,
        funniestReaction: 'Bağlantı hatası.',
        biggestContradiction: 'Teknik sorun.',
        newlyAddedStoryDetail: 'Fallback.',
        tensionLevel: 1,
      ),
    );
  }

  AiFinalResponse _fallbackFinal(GameSession session) {
    return AiFinalResponse(
      finalStory: 'Sistem bağlantısı kesildi.',
      guiltyReveal: 'Gerçek suçlu: ${session.culprit.name}.',
      playerTitles: [
        for (final player in session.players)
          PlayerTitle(player: player.name, title: player.canBeAccused ? 'Şüpheli' : 'Hakim'),
      ],
      closingRoast: 'Oyun bitti.',
    );
  }
}
