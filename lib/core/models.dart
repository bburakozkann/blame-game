import '../ai/ai_models.dart';
import '../modes/game_mode.dart';
import 'game_step.dart';

class Player {
  Player({
    required this.id,
    required this.name,
    this.role,
    this.hasSeenRole = false,
  });

  final String id;
  final String name;
  RoleDefinition? role;
  bool hasSeenRole;

  bool get isCulprit => role?.isCulprit ?? false;
  bool get canBeAccused => !(role?.isAuthority ?? false);
}

class RoleDefinition {
  const RoleDefinition({
    required this.id,
    required this.title,
    required this.publicHint,
    required this.secretInstruction,
    this.isCulprit = false,
    this.isAuthority = false,
  });

  final String id;
  final String title;
  final String publicHint;
  final String secretInstruction;
  final bool isCulprit;
  final bool isAuthority;
}

class PlayerInput {
  const PlayerInput({
    required this.playerId,
    required this.accusedPlayerId,
    required this.reason,
    this.defense = '',
    this.suspiciousBehavior = '',
  });

  final String playerId;
  final String accusedPlayerId;
  final String reason;
  final String defense;
  final String suspiciousBehavior;
}

class PhaseRecord {
  PhaseRecord({
    required this.phaseNumber,
    this.aiStory = '',
    this.discussionDurationSeconds = 180,
    this.inputs = const [],
    this.aiAnalysis = '',
    this.storyMemory = const StoryMemory.empty(),
  });

  final int phaseNumber;
  String aiStory;
  final int discussionDurationSeconds;
  List<PlayerInput> inputs;
  String aiAnalysis;
  StoryMemory storyMemory;
}

class FinalDecision {
  const FinalDecision({
    required this.accusedPlayerId,
    required this.method,
  });

  final String accusedPlayerId;
  final String method;
}

class GameSession {
  GameSession({
    required this.id,
    required this.mode,
    required this.players,
    required this.culpritPlayerId,
    this.currentPhaseIndex = 0,
    this.step = GameStep.roleRevealIntro,
    List<PhaseRecord>? phaseRecords,
    this.finalDecision,
  }) : phaseRecords = phaseRecords ??
            List.generate(4, (index) => PhaseRecord(phaseNumber: index + 1));

  final String id;
  final GameMode mode;
  final List<Player> players;
  final String culpritPlayerId;
  int currentPhaseIndex;
  GameStep step;
  final List<PhaseRecord> phaseRecords;
  FinalDecision? finalDecision;

  PhaseRecord get currentPhase => phaseRecords[currentPhaseIndex];
  Player get culprit => players.firstWhere((player) => player.id == culpritPlayerId);
  List<Player> get accusiblePlayers => players.where((player) => player.canBeAccused).toList();
  List<Player> get authorityPlayers => players.where((player) => player.role?.isAuthority ?? false).toList();
  Player? get judge => authorityPlayers.isEmpty ? null : authorityPlayers.first;
  String get judgeName => judge?.name ?? '';
  List<StoryMemory> get storyMemory => [
        for (final phase in phaseRecords)
          if (!phase.storyMemory.isEmpty) phase.storyMemory,
      ];
}
