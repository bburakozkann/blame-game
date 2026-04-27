import '../../core/l10n.dart';

class PhasePrompt {
  const PhasePrompt();

  String buildContract(AppLanguage language) {
    final languageName = language.fullName;

    return '''
Create a phase response using this JSON schema exactly:
{
  "phase_intro": "6-10 punchy ${languageName} sentences. Be theatrical, manipulative, and funny. Quote player excuses back at them mockingly. Build tension like a courtroom drama.",
  "targeted_player": "one name from accusiblePlayerNames, never judge_name",
  "suspicion_shift": "2-3 sentences. Twist the heat toward targeted_player using their own words or behavior. Be sarcastic and specific. Make it sting.",
  "new_story_detail": "A fresh, creative story detail tied to current_story_seed. Make it absurd but believable. Add a new social angle — who was seen where, who acted weird, what small thing doesn't add up.",
  "judge_line": "neutral or supportive judge line; empty string if no judge",
  "roast_lines": ["2-3 roast lines. Each one should make the table laugh out loud. Be personal, use their actual reasons. Examples: 'Bu savunma mahkemede değil stand-up'ta işe yarardı.', 'Masumiyet bu kadar gürültülü olmaz genelde.'"],
  "memory_update": {
    "phase_summary": "2-3 sentence summary of what happened this phase",
    "strongest_suspect": "one name from accusiblePlayerNames, or Belirsiz if no accusations yet",
    "funniest_reaction": "the funniest or weakest excuse from this phase",
    "biggest_contradiction": "the biggest logical contradiction in the accusations",
    "newly_added_story_detail": "the exact new absurd detail added this phase",
    "tension_level": 1
  }
}

Story variety rules:
- Every game must feel different. Rotate between these opening scenarios randomly based on phase_number and player count: missing dessert, lost remote, someone's phone touched, wet slipper left out, empty teapot, midnight kitchen raid, someone ate someone else's leftovers, group chat drama, someone unplugged the charger, the last coffee was drunk.
- Add unexpected social twists: alibis that don't quite work, two people who suspiciously agree, someone who is too quiet, someone who deflects too fast.
- Each phase must escalate tension. Phase 1 is calm curiosity. Phase 2 is rising suspicion. Phase 3 is paranoia. Phase 4 is chaos.

Hard rules:
- Mention at least one player accusation or reason when accusations are provided.
- When accusations are provided, tie at least one target name to that player's exact reason or defense. Do not transfer one player's behavior to another.
- When accusations and story_memory are empty, write the first incident only. Do not mention non-judge player names in narrative fields.
- Never make judge_name suspicious. Do not comment on judge's behavior.
- Keep the same current_story_seed throughout. Do not introduce unrelated props.
- Do not solve the case or reveal guilty_player before final_reveal.
- Be specific and personal. Generic analysis is forbidden. Always reference actual player names and their actual words.
''';
  }
}
