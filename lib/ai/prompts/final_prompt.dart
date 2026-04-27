import '../../core/l10n.dart';

class FinalPrompt {
  const FinalPrompt();

  String buildContract(AppLanguage language) {
    return '''
Create the final response using this JSON schema exactly:
{
  "final_story": "tie together at least two story_memory details from previous phases",
  "guilty_reveal": "reveal guilty_player and whether the final decision was correct",
  "player_titles": [
    {"player": "player name", "title": "funny title based on their comments and behavior"}
  ],
  "closing_roast": "one short closing roast for the whole table"
}

Hard rules:
- Mention at least two previous phase details from story_memory.
- Judge may receive only a moderator-style title, never a suspicious/guilty title.
- Titles must be personalized: angry accuser, overdefensive lawyer, empty-confidence minister, quiet chaos intern, weak-excuse champion, etc.
- No generic finale.
''';
  }
}
