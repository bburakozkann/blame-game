import 'dart:io';

import 'package:blame_game/ai/ai_models.dart';
import 'package:blame_game/ai/ai_response_parser.dart';
import 'package:blame_game/ai/ai_response_validator.dart';
import 'package:blame_game/ai/mock_ai_text_service.dart';
import 'package:blame_game/ai/prompt_builder.dart';
import 'package:blame_game/core/models.dart';
import 'package:blame_game/modes/game_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('phase prompt sends judge as moderator and excludes judge from accusible players', () {
    final session = _sessionWithInputs();
    final prompt = const PromptBuilder().phaseAnalysisPrompt(session);

    expect(prompt, contains('"judge_name": "Burak"'));
    expect(prompt, contains('"accusible_player_names": ['));
    expect(prompt, isNot(contains('"accusible_player_names": [\n    "Burak"')));
    expect(prompt, contains('"accuser": "Serdar"'));
    expect(prompt, contains('"target": "İlayda"'));
    expect(prompt, contains('"defense": "Ben gayet normaldim"'));
    expect(prompt, contains('"suspicious_behavior": "İlayda bir anda panikledi"'));
    expect(prompt, contains('"very_angry": true'));
  });

  test('phase parser reads stable JSON schema', () {
    final raw = File('test/fixtures/phase_response.json').readAsStringSync();
    final fallback = _fallbackPhase();
    final parsed = const AiResponseParser().parsePhase(raw, fallback: fallback);

    expect(parsed.targetedPlayer, 'İlayda');
    expect(parsed.roastLines, hasLength(2));
    expect(parsed.memoryUpdate.strongestSuspect, 'İlayda');
  });

  test('validator rejects judge pressure and accepts accusible heat target', () {
    final session = _sessionWithInputs();
    final validRaw = File('test/fixtures/phase_response.json').readAsStringSync();
    final valid = const AiResponseParser().parsePhase(validRaw, fallback: _fallbackPhase());
    expect(const AiResponseValidator().isValidPhase(valid, session), isTrue);

    const invalid = AiPhaseResponse(
      phaseIntro: 'Burak fazla rahat duruyor, bu işte bir şüphe var.',
      targetedPlayer: 'Burak',
      suspicionShift: 'Burak hedefte.',
      newStoryDetail: 'Kumanda kayıp.',
      judgeLine: '',
      roastLines: [],
      memoryUpdate: StoryMemory.empty(),
    );
    expect(const AiResponseValidator().isValidPhase(invalid, session), isFalse);
  });

  test('opening story cannot invent player mood before inputs exist', () {
    final session = _sessionWithoutInputs();
    const invented = AiPhaseResponse(
      phaseIntro: 'Son tatlı kayıp. Burak fazla düz konuşuyor, Emin hemen panikledi.',
      targetedPlayer: 'Burak',
      suspicionShift: 'Burak hedefte.',
      newStoryDetail: 'Tatlı hâlâ kayıp.',
      judgeLine: 'Ilgın hakim olarak masada.',
      roastLines: [],
      memoryUpdate: StoryMemory.empty(),
    );

    expect(const AiResponseValidator().isValidPhase(invented, session), isFalse);
  });

  test('analysis must tie the target to that same player input', () {
    final session = _sessionWithInputs();
    const swapped = AiPhaseResponse(
      phaseIntro: 'Kumanda hâlâ kayıp.',
      targetedPlayer: 'İlayda',
      suspicionShift: 'İlayda hedefte ama Serdar fazla sessiz kaldı diye ortalık karışıyor.',
      newStoryDetail: 'Konu aynı kaldı.',
      judgeLine: 'Burak hakim olarak masada.',
      roastLines: ['Masa yine bahane üretiyor.'],
      memoryUpdate: StoryMemory.empty(),
    );

    expect(const AiResponseValidator().isValidPhase(swapped, session), isFalse);
  });

  test('final parser and validator require previous memory details', () {
    final session = _sessionWithInputs();
    session.phaseRecords[0].storyMemory = const StoryMemory(
      phaseSummary: 'Kayıp kumanda tartışması İlayda etrafında büyüdü.',
      strongestSuspect: 'İlayda',
      funniestReaction: 'Serdar zayıf gerekçe yazdı.',
      biggestContradiction: 'Herkes çok emin ama kimse net değil.',
      newlyAddedStoryDetail: 'İlayda fazla temiz açıklama yaptı.',
      tensionLevel: 3,
    );
    session.phaseRecords[1].storyMemory = const StoryMemory(
      phaseSummary: 'Serdar gerekçesiyle masayı karıştırdı.',
      strongestSuspect: 'Serdar',
      funniestReaction: 'Serdar özgüvenliydi.',
      biggestContradiction: 'Serdar rahat ama savunmada.',
      newlyAddedStoryDetail: 'Serdar zayıf gerekçe yazdı.',
      tensionLevel: 4,
    );
    session.finalDecision = const FinalDecision(accusedPlayerId: 'p2', method: 'judgeVerdict');

    final raw = File('test/fixtures/final_response.json').readAsStringSync();
    final parsed = const AiResponseParser().parseFinal(raw, fallback: _fallbackFinal());

    expect(parsed.playerTitles, hasLength(3));
    expect(const AiResponseValidator().isValidFinal(parsed, session), isTrue);
  });

  test('20 sample phase generations pass judge and absurdity guardrails', () async {
    final service = MockAiTextService();
    const validator = AiResponseValidator();

    for (var index = 0; index < 20; index += 1) {
      final session = _sessionWithInputs();
      session.currentPhaseIndex = index % 4;
      session.currentPhase.inputs = _sampleInputs();
      final response = index.isEven
          ? await service.buildPhaseStory(session)
          : await service.buildPhaseAnalysis(session);

      expect(validator.isValidPhase(response, session), isTrue);
      expect(response.displayText, isNot(contains('çaylığa ait')));
      expect(response.displayText, isNot(contains('p1')));
      expect(response.displayText, isNot(contains('Burak fazla')));
    }
  });
}

GameSession _sessionWithInputs() {
  final players = [
    Player(
      id: 'p1',
      name: 'Burak',
      role: const RoleDefinition(
        id: 'judge',
        title: 'Hakim',
        publicHint: '',
        secretInstruction: '',
        isAuthority: true,
      ),
    ),
    Player(
      id: 'p2',
      name: 'İlayda',
      role: const RoleDefinition(
        id: 'culprit',
        title: 'Suçlu',
        publicHint: '',
        secretInstruction: '',
        isCulprit: true,
      ),
    ),
    Player(
      id: 'p3',
      name: 'Serdar',
      role: const RoleDefinition(
        id: 'innocent',
        title: 'Suçsuz',
        publicHint: '',
        secretInstruction: '',
      ),
    ),
  ];

  final session = GameSession(
    id: 's1',
    mode: const JudgeMode(),
    players: players,
    culpritPlayerId: 'p2',
  );
  session.currentPhase.inputs = _sampleInputs();
  return session;
}

List<PlayerInput> _sampleInputs() {
  return const [
    PlayerInput(playerId: 'p3', accusedPlayerId: 'p2', reason: 'çok agresif savundu'),
    PlayerInput(
      playerId: 'p2',
      accusedPlayerId: 'p3',
      reason: 'fazla sessiz kaldı',
      defense: 'Ben gayet normaldim',
      suspiciousBehavior: 'İlayda bir anda panikledi',
    ),
  ];
}

GameSession _sessionWithoutInputs() {
  final session = _sessionWithInputs();
  session.currentPhase.inputs = const [];
  return session;
}

AiPhaseResponse _fallbackPhase() {
  return const AiPhaseResponse(
    phaseIntro: 'fallback',
    targetedPlayer: 'İlayda',
    suspicionShift: '',
    newStoryDetail: '',
    judgeLine: '',
    roastLines: [],
    memoryUpdate: StoryMemory.empty(),
  );
}

AiFinalResponse _fallbackFinal() {
  return const AiFinalResponse(
    finalStory: 'fallback',
    guiltyReveal: 'Gerçek suçlu İlayda.',
    playerTitles: [],
    closingRoast: '',
  );
}
