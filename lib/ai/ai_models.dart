import 'dart:convert';

class StoryMemory {
  const StoryMemory({
    required this.phaseSummary,
    required this.strongestSuspect,
    required this.funniestReaction,
    required this.biggestContradiction,
    required this.newlyAddedStoryDetail,
    required this.tensionLevel,
  });

  const StoryMemory.empty()
      : phaseSummary = '',
        strongestSuspect = '',
        funniestReaction = '',
        biggestContradiction = '',
        newlyAddedStoryDetail = '',
        tensionLevel = 1;

  final String phaseSummary;
  final String strongestSuspect;
  final String funniestReaction;
  final String biggestContradiction;
  final String newlyAddedStoryDetail;
  final int tensionLevel;

  bool get isEmpty =>
      phaseSummary.isEmpty &&
      strongestSuspect.isEmpty &&
      funniestReaction.isEmpty &&
      biggestContradiction.isEmpty &&
      newlyAddedStoryDetail.isEmpty;

  Map<String, dynamic> toJson() => {
        'phase_summary': phaseSummary,
        'strongest_suspect': strongestSuspect,
        'funniest_reaction': funniestReaction,
        'biggest_contradiction': biggestContradiction,
        'newly_added_story_detail': newlyAddedStoryDetail,
        'tension_level': tensionLevel,
      };

  factory StoryMemory.fromJson(Map<String, dynamic> json) {
    return StoryMemory(
      phaseSummary: _string(json['phase_summary']),
      strongestSuspect: _string(json['strongest_suspect']),
      funniestReaction: _string(json['funniest_reaction']),
      biggestContradiction: _string(json['biggest_contradiction']),
      newlyAddedStoryDetail: _string(json['newly_added_story_detail']),
      tensionLevel: _int(json['tension_level'], fallback: 1).clamp(1, 5),
    );
  }
}

class AiPhaseResponse {
  const AiPhaseResponse({
    required this.phaseIntro,
    required this.targetedPlayer,
    required this.suspicionShift,
    required this.newStoryDetail,
    required this.judgeLine,
    required this.roastLines,
    required this.memoryUpdate,
  });

  final String phaseIntro;
  final String targetedPlayer;
  final String suspicionShift;
  final String newStoryDetail;
  final String judgeLine;
  final List<String> roastLines;
  final StoryMemory memoryUpdate;

  String get displayText {
    return [
      phaseIntro,
      if (judgeLine.isNotEmpty) judgeLine,
      if (newStoryDetail.isNotEmpty) newStoryDetail,
      if (suspicionShift.isNotEmpty) suspicionShift,
      ...roastLines,
    ].where((part) => part.trim().isNotEmpty).join('\n\n');
  }

  Map<String, dynamic> toJson() => {
        'phase_intro': phaseIntro,
        'targeted_player': targetedPlayer,
        'suspicion_shift': suspicionShift,
        'new_story_detail': newStoryDetail,
        'judge_line': judgeLine,
        'roast_lines': roastLines,
        'memory_update': memoryUpdate.toJson(),
      };
}

class PlayerTitle {
  const PlayerTitle({required this.player, required this.title});

  final String player;
  final String title;

  Map<String, dynamic> toJson() => {
        'player': player,
        'title': title,
      };

  factory PlayerTitle.fromJson(Map<String, dynamic> json) {
    return PlayerTitle(
      player: _string(json['player']),
      title: _string(json['title']),
    );
  }
}

class AiFinalResponse {
  const AiFinalResponse({
    required this.finalStory,
    required this.guiltyReveal,
    required this.playerTitles,
    required this.closingRoast,
  });

  final String finalStory;
  final String guiltyReveal;
  final List<PlayerTitle> playerTitles;
  final String closingRoast;

  String get displayText {
    final titles = playerTitles.map((title) => '${title.player}: ${title.title}').join('\n');
    return [
      finalStory,
      guiltyReveal,
      if (titles.isNotEmpty) titles,
      closingRoast,
    ].where((part) => part.trim().isNotEmpty).join('\n\n');
  }

  Map<String, dynamic> toJson() => {
        'final_story': finalStory,
        'guilty_reveal': guiltyReveal,
        'player_titles': [for (final title in playerTitles) title.toJson()],
        'closing_roast': closingRoast,
      };
}

String encodeAiJson(Map<String, dynamic> json) {
  return const JsonEncoder.withIndent('  ').convert(json);
}

String _string(Object? value) => value?.toString().trim() ?? '';

int _int(Object? value, {required int fallback}) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
