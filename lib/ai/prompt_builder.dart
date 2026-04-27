import 'dart:convert';
import 'dart:math';

import '../core/l10n.dart';
import '../core/models.dart';
import 'prompts/final_prompt.dart';
import 'prompts/phase_prompt.dart';
import 'prompts/system_prompt.dart';

const _storySeeds = [
  'Son tatlı kayboldu. Buzdolabında vardı, şimdi yok. Kimse görmemiş tabii.',
  'Uzaktan kumanda ortadan kayboldu. TV açık, kimse bilmiyor nerede.',
  'Birisi telefona dokunmuş. Ekran açık bırakılmış, mesajlar okunmuş.',
  'Islak terlik yanlış yerde bırakıldı. Biri üstüne bastı. Ortalık karıştı.',
  'Çaydanlık yıkanmadan bırakılmış. Bu evde bu böyle yapılmaz.',
  'Gece mutfaktan ses geldi. Kimse uyumuyormuş ama kimse kalkmamış.',
  'Buzdolabındaki yemek yenmiş. Üzerine isim yazılıydı. Önemi yokmuş.',
  'Grup sohbetinde biri mesaj atmış, sonra silmiş. Ama herkes okumuş.',
  'Şarj aleti prizden çıkarılmış. Telefon ölmüş. Hesap sorulacak.',
  'Son kahveyi sormadan içmiş biri. Bardak mutfakta duruyor, suçlu ortada yok.',
  'Birinin sırası geçilmiş. Küçük bir şey ama büyük bir kriz.',
  'Kapı kilitlenmeden yatılmış. Sabah fark edilmiş. Kim son uyudu?',
];

class PromptBuilder {
  const PromptBuilder({
    this.language = AppLanguage.tr,
    this.system = const SystemPrompt(),
    this.phase = const PhasePrompt(),
    this.finalPrompt = const FinalPrompt(),
    Random? random,
  }) : _random = random;

  final AppLanguage language;
  final SystemPrompt system;
  final PhasePrompt phase;
  final FinalPrompt finalPrompt;
  final Random? _random;

  String systemPrompt() => system.build(language);

  String phaseStoryPrompt(GameSession session) {
    return _encode({
      ..._basePayload(session, task: 'phase_generation'),
      'phase_kind': 'intro',
      'contract': phase.buildContract(language),
    });
  }

  String phaseAnalysisPrompt(GameSession session) {
    return _encode({
      ..._basePayload(session, task: 'phase_generation'),
      'phase_kind': 'analysis',
      'contract': phase.buildContract(language),
    });
  }

  String finalRevealPrompt(GameSession session) {
    return _encode({
      ..._basePayload(session, task: 'final_summary'),
      'final_decision': {
        'accused': _playerNameOrEmpty(session, session.finalDecision?.accusedPlayerId),
        'method': session.finalDecision?.method ?? '',
      },
      'contract': finalPrompt.buildContract(language),
    });
  }

  Map<String, dynamic> _basePayload(GameSession session, {required String task}) {
    return {
      'task': task,
      'language': language.name,
      'mode': session.mode.id,
      'phase_number': session.currentPhase.phaseNumber,
      'player_names': [for (final player in session.players) player.name],
      'accusible_player_names': [for (final player in session.accusiblePlayers) player.name],
      'judge_name': session.judgeName,
      'guilty_player': session.culprit.name,
      'current_story_seed': _currentStorySeed(session),
      'previous_phase_summary': _previousPhaseSummary(session),
      'accusations': _phaseInputs(session, session.currentPhase),
      'input_reference_rules': {
        'do_not_invent_player_moods': true,
        'mood_words_must_come_from': ['reason', 'defense'],
        'analysis_must_reference_at_least_one_target_reason_pair': session.currentPhase.inputs.isNotEmpty,
        'opening_without_inputs_must_not_behavior_analyze_players':
            session.storyMemory.isEmpty && session.currentPhase.inputs.isEmpty,
        'be_specific_and_personal': true,
        'quote_player_words_back_mockingly': true,
        'escalate_tension_by_phase': true,
      },
      'mood_flags': _moodFlags(session.currentPhase),
      'story_memory': [for (final memory in session.storyMemory) memory.toJson()],
      'hard_rules': {
        'judge_is_public_role': session.judgeName.isNotEmpty,
        'judge_is_moderator': true,
        'judge_can_be_targeted': false,
        'truth_before_final': false,
        'must_reference_accusation_when_present': session.currentPhase.inputs.isNotEmpty,
        'json_only': true,
        'every_game_must_feel_different': true,
        'generic_analysis_is_forbidden': true,
      },
    };
  }

  String _currentStorySeed(GameSession session) {
    final opening = session.phaseRecords.first.aiStory.trim();
    if (opening.isNotEmpty) return opening;
    // Rastgele hikaye seed seç
    final rng = _random ?? Random();
    final seed = _storySeeds[rng.nextInt(_storySeeds.length)];
    return seed;
  }

  String _previousPhaseSummary(GameSession session) {
    return session.storyMemory.map((memory) => memory.phaseSummary).where((summary) => summary.isNotEmpty).join(' ');
  }

  List<Map<String, String>> _phaseInputs(GameSession session, PhaseRecord phase) {
    return [
      for (final input in phase.inputs)
        {
          'accuser': _playerNameOrEmpty(session, input.playerId),
          'target': _playerNameOrEmpty(session, input.accusedPlayerId),
          'reason': input.reason,
          'defense': input.defense,
        }
    ];
  }

  Map<String, bool> _moodFlags(PhaseRecord phase) {
    final text = phase.inputs
        .map((input) => '${input.reason} ${input.defense}')
        .join(' ')
        .toLowerCase();
    return {
      'very_angry': _containsAny(text, ['sinir', 'bağır', 'agresif', 'sert', 'kızgın']),
      'quiet': _containsAny(text, ['sessiz', 'sustu', 'konuşmadı', 'kaçtı']),
      'overdefensive': _containsAny(text, ['savundu', 'savunma', 'açıkladı', 'uzattı', 'panik']),
      'chaotic': _containsAny(text, ['saçma', 'kaos', 'çeliş', 'değiştirdi', 'emin değil']),
    };
  }

  bool _containsAny(String text, List<String> needles) {
    return needles.any(text.contains);
  }

  String _playerNameOrEmpty(GameSession session, String? playerId) {
    if (playerId == null) return '';
    for (final player in session.players) {
      if (player.id == playerId) return player.name;
    }
    return '';
  }

  String _encode(Map<String, dynamic> payload) {
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
