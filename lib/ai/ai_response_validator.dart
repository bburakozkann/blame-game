import '../core/models.dart';
import 'ai_models.dart';

class AiResponseValidator {
  const AiResponseValidator();

  bool isValidPhase(AiPhaseResponse response, GameSession session) {
    final accusibleNames = session.accusiblePlayers.map((player) => player.name).toSet();
    if (!accusibleNames.contains(response.targetedPlayer)) return false;
    if (_mentionsJudgeUnsafely(response.displayText, session)) return false;
    if (_containsTechnicalId(response.displayText)) return false;
    if (session.currentPhase.inputs.isNotEmpty && !_referencesAnyAccusation(response.displayText, session)) {
      return false;
    }
    if (session.currentPhase.inputs.isNotEmpty &&
        !_referencesTargetedPlayerInput(response.displayText, response.targetedPlayer, session)) {
      return false;
    }
    if (session.storyMemory.isEmpty &&
        session.currentPhase.inputs.isEmpty &&
        _mentionsAccusiblePlayerInOpening(response.displayText, session)) {
      return false;
    }
    return true;
  }

  bool isValidFinal(AiFinalResponse response, GameSession session) {
    if (!response.guiltyReveal.contains(session.culprit.name)) return false;
    if (_mentionsJudgeUnsafely(response.displayText, session)) return false;

    final detailsMentioned = session.storyMemory.where((memory) {
      final detail = memory.newlyAddedStoryDetail.isNotEmpty ? memory.newlyAddedStoryDetail : memory.phaseSummary;
      return detail.isNotEmpty && response.displayText.toLowerCase().contains(_firstUsefulWord(detail));
    }).length;

    return session.storyMemory.length < 2 || detailsMentioned >= 2;
  }

  bool _referencesAnyAccusation(String text, GameSession session) {
    final lower = text.toLowerCase();
    for (final input in session.currentPhase.inputs) {
      final accuser = _nameOf(session, input.playerId).toLowerCase();
      final target = _nameOf(session, input.accusedPlayerId).toLowerCase();
      final reasonWord = _firstUsefulWord(input.reason);
      if (lower.contains(accuser) || lower.contains(target) || lower.contains(reasonWord)) {
        return true;
      }
    }
    return false;
  }

  bool _referencesTargetedPlayerInput(String text, String targetedPlayer, GameSession session) {
    final lower = text.toLowerCase();
    for (final input in session.currentPhase.inputs) {
      final target = _nameOf(session, input.accusedPlayerId).toLowerCase();
      if (target != targetedPlayer.toLowerCase()) continue;
      final evidenceWords = [
        _firstUsefulWord(input.reason),
        _firstUsefulWord(input.defense),
        _firstUsefulWord(input.suspiciousBehavior),
      ].where((word) => word.length > 3);
      if (lower.contains(target) && evidenceWords.any(lower.contains)) {
        return true;
      }
    }
    return false;
  }

  bool _mentionsJudgeUnsafely(String text, GameSession session) {
    final judge = session.judgeName;
    if (judge.isEmpty) return false;
    final lowerJudge = judge.toLowerCase();
    final sentences = text.split(RegExp(r'(?<=[.!?])\s+|\n+'));
    for (final sentence in sentences) {
      final lower = sentence.toLowerCase();
      if (!lower.contains(lowerJudge)) continue;
      const unsafe = [
        'şüphe',
        'suç',
        'fazla rahat',
        'fazla sakin',
        'sessiz',
        'panik',
        'telaş',
        'garip',
        'hedef',
        'baskı',
      ];
      if (unsafe.any(lower.contains)) return true;
    }
    return false;
  }

  bool _containsTechnicalId(String text) {
    return RegExp(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}', caseSensitive: false).hasMatch(text);
  }

  bool _mentionsAccusiblePlayerInOpening(String text, GameSession session) {
    final lower = text.toLowerCase();
    for (final player in session.accusiblePlayers) {
      if (lower.contains(player.name.toLowerCase())) return true;
    }
    return false;
  }

  String _nameOf(GameSession session, String playerId) {
    return session.players.firstWhere((player) => player.id == playerId).name;
  }

  String _firstUsefulWord(String text) {
    final words = text
        .toLowerCase()
        .split(RegExp(r'[^a-zçğıöşü0-9]+'))
        .where((word) => word.length > 4)
        .toList();
    return words.isEmpty ? text.toLowerCase() : words.first;
  }
}
