import 'dart:convert';

import 'ai_models.dart';

class AiResponseParser {
  const AiResponseParser();

  AiPhaseResponse parsePhase(String raw, {required AiPhaseResponse fallback}) {
    final json = _decodeJson(raw);
    if (json == null) return fallback;

    final memoryJson = json['memory_update'];
    return AiPhaseResponse(
      phaseIntro: _string(json['phase_intro']),
      targetedPlayer: _string(json['targeted_player']),
      suspicionShift: _string(json['suspicion_shift']),
      newStoryDetail: _string(json['new_story_detail']),
      judgeLine: _string(json['judge_line']),
      roastLines: _stringList(json['roast_lines']),
      memoryUpdate: memoryJson is Map<String, dynamic>
          ? StoryMemory.fromJson(memoryJson)
          : fallback.memoryUpdate,
    );
  }

  AiFinalResponse parseFinal(String raw, {required AiFinalResponse fallback}) {
    final json = _decodeJson(raw);
    if (json == null) return fallback;

    final titles = json['player_titles'];
    return AiFinalResponse(
      finalStory: _string(json['final_story']),
      guiltyReveal: _string(json['guilty_reveal']),
      playerTitles: titles is List
          ? [
              for (final item in titles)
                if (item is Map<String, dynamic>) PlayerTitle.fromJson(item),
            ]
          : fallback.playerTitles,
      closingRoast: _string(json['closing_roast']),
    );
  }

  Map<String, dynamic>? _decodeJson(String raw) {
    // 1. Direkt JSON dene
    try {
      final direct = jsonDecode(raw);
      if (direct is Map<String, dynamic>) return direct;
    } catch (_) {}

    // 2. {"text": "..."} formatı — backend böyle dönüyor
    try {
      final outer = jsonDecode(raw);
      if (outer is Map && outer['text'] is String) {
        final inner = jsonDecode(outer['text'] as String);
        if (inner is Map<String, dynamic>) return inner;
      }
    } catch (_) {}

    // 3. Markdown code fence temizle
    final trimmed = raw.trim();
    final fenced = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(trimmed);
    final candidate = fenced?.group(1)?.trim() ?? trimmed;
    final start = candidate.indexOf('{');
    final end = candidate.lastIndexOf('}');
    if (start < 0 || end <= start) return null;

    try {
      final decoded = jsonDecode(candidate.substring(start, end + 1));
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  String _string(Object? value) => value?.toString().trim() ?? '';

  List<String> _stringList(Object? value) {
    if (value is List) {
      return [
        for (final item in value)
          if (item.toString().trim().isNotEmpty) item.toString().trim(),
      ];
    }
    return const [];
  }
}