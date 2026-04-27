import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../ai/ai_models.dart';
import '../ai/ai_text_service.dart';
import '../modes/game_mode.dart';
import 'discussion_timer.dart';
import 'game_step.dart';
import 'models.dart';

class GameController extends ChangeNotifier {
  GameController({required this.aiTextService});

  final AiTextService aiTextService;
  final _uuid = const Uuid();
  final _random = Random();
  final DiscussionTimer discussionTimer = DiscussionTimer();

  GameStep step = GameStep.setupPlayers;
  GameSession? session;
  List<String> pendingPlayerNames = const [];
  int roleRevealIndex = 0;
  int remainingDiscussionSeconds = 180;
  bool discussionComplete = false;
  String? finalRevealText;
  List<PlayerTitle> finalPlayerTitles = const [];

  List<Player> get players => session?.players ?? const [];
  PhaseRecord? get currentPhase => session?.currentPhase;

  void setPlayers(List<String> names) {
    final cleanNames = names
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .take(6)
        .toList();
    if (cleanNames.length < 3) {
      throw ArgumentError('BLAME! icin en az 3 oyuncu gerekir.');
    }
    pendingPlayerNames = cleanNames;
    session = null;
    finalRevealText = null;
    finalPlayerTitles = const [];
    step = GameStep.modeSelection;
    notifyListeners();
  }

  Future<void> startGame({
    required GameMode mode,
    required List<String> names,
  }) async {
    final playerIds = List.generate(names.length, (_) => _uuid.v4());
    final roles = mode.assignRoles(playerIds)..shuffle(_random);
    final players = <Player>[
      for (var index = 0; index < names.length; index += 1)
        Player(
          id: playerIds[index],
          name: names[index].trim(),
          role: roles[index],
        ),
    ];
    final culprit = players.firstWhere((player) => player.isCulprit);
    session = GameSession(
      id: _uuid.v4(),
      mode: mode,
      players: players,
      culpritPlayerId: culprit.id,
    );
    roleRevealIndex = 0;
    step = GameStep.roleRevealIntro;
    notifyListeners();
  }

  void revealCurrentRole() {
    step = GameStep.roleRevealPrivate;
    notifyListeners();
  }

  Future<void> confirmRoleSeen() async {
    final activeSession = session;
    if (activeSession == null) return;
    activeSession.players[roleRevealIndex].hasSeenRole = true;
    if (roleRevealIndex < activeSession.players.length - 1) {
      roleRevealIndex += 1;
      step = GameStep.roleRevealIntro;
      notifyListeners();
      return;
    }
    await startPhaseStory();
  }

  Future<void> startPhaseStory() async {
    final activeSession = session;
    if (activeSession == null) return;
    step = GameStep.phaseStory;
    notifyListeners();
    final response = await aiTextService.buildPhaseStory(activeSession);
    activeSession.currentPhase
      ..aiStory = response.displayText
      ..storyMemory = response.memoryUpdate;
    notifyListeners();
  }

  void startDiscussion() {
    step = GameStep.discussion;
    discussionComplete = false;
    discussionTimer.start(
      onTick: (remaining) {
        remainingDiscussionSeconds = remaining;
        notifyListeners();
      },
      onComplete: () {
        discussionComplete = true;
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void skipDiscussionForMvp() {
    discussionTimer.stop();
    discussionComplete = true;
    remainingDiscussionSeconds = 0;
    notifyListeners();
  }

  void startWrittenInput() {
    discussionTimer.stop();
    step = GameStep.writtenInput;
    notifyListeners();
  }

  Future<void> submitPhaseInputs(List<PlayerInput> inputs) async {
    final activeSession = session;
    if (activeSession == null) return;
    activeSession.currentPhase.inputs = inputs;
    step = GameStep.aiAnalysis;
    notifyListeners();
    final response = await aiTextService.buildPhaseAnalysis(activeSession);
    activeSession.currentPhase
      ..aiAnalysis = response.displayText
      ..storyMemory = response.memoryUpdate;
    notifyListeners();
  }

  Future<void> continueAfterAnalysis() async {
    final activeSession = session;
    if (activeSession == null) return;
    if (activeSession.currentPhaseIndex >= 3) {
      step = GameStep.finalDecision;
      notifyListeners();
      return;
    }
    activeSession.currentPhaseIndex += 1;
    await startPhaseStory();
  }

  void startEarlyFinalDecision() {
    discussionTimer.stop();
    step = GameStep.finalDecision;
    notifyListeners();
  }

  Future<void> submitFinalDecision(String accusedPlayerId) async {
    final activeSession = session;
    if (activeSession == null) return;
    activeSession.finalDecision = FinalDecision(
      accusedPlayerId: accusedPlayerId,
      method: activeSession.mode.finalDecisionType.name,
    );
    step = GameStep.finalReveal;
    notifyListeners();
    final response = await aiTextService.buildFinalReveal(activeSession);
    finalRevealText = '${response.finalStory}\n\n${response.guiltyReveal}\n\n${response.closingRoast}';
    finalPlayerTitles = response.playerTitles;
    notifyListeners();
  }

  void reset() {
    discussionTimer.stop();
    session = null;
    roleRevealIndex = 0;
    remainingDiscussionSeconds = 180;
    discussionComplete = false;
    finalRevealText = null;
    finalPlayerTitles = const [];
    step = GameStep.setupPlayers;
    notifyListeners();
  }

  @override
  void dispose() {
    discussionTimer.dispose();
    super.dispose();
  }
}