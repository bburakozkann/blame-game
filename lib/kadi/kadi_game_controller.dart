import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../ai/ai_text_service.dart';
import '../core/game_step.dart';
import '../core/l10n.dart';

class KadiEntry {
  KadiEntry({
    required this.playerName,
    this.defense = '',
    this.accusation = '',
    this.question = '',
    this.finalAnswer = '',
  });

  final String playerName;
  String defense;
  String accusation;
  String question;
  String finalAnswer;
}

class KadiGameController extends ChangeNotifier {
  KadiGameController({required this.aiTextService});

  final AiTextService aiTextService;

  AppLanguage get _language => aiTextService.language;
  String get _languageInstruction => _language.aiLanguageInstruction;
  String get _languageName => _language.fullName;

  GameStep step = GameStep.kadiSetup;
  List<String> playerNames = [];
  String topic = '';
  List<KadiEntry> entries = [];
  String openingComment = '';
  String verdict = '';
  String winnerName = '';
  String loserName = '';
  String punishment = '';
  String closingLine = '';
  bool loading = false;

  bool get canSubmitRoundOne => entries.every(
        (entry) =>
            entry.defense.trim().isNotEmpty &&
            entry.accusation.trim().isNotEmpty,
      );

  bool get canSubmitAnswers =>
      entries.isNotEmpty &&
      entries.every((entry) =>
          entry.question.trim().isEmpty || entry.finalAnswer.trim().isNotEmpty);

  void setPlayers(List<String> names) {
    playerNames = [...names];
    entries = [for (final name in names) KadiEntry(playerName: name)];
    notifyListeners();
  }

  void begin(String disputeTopic) {
    topic = disputeTopic.trim();
    step = GameStep.kadiRoundOne;
    verdict = '';
    winnerName = '';
    loserName = '';
    punishment = '';
    closingLine = '';
    openingComment = '';
    for (final entry in entries) {
      entry.question = '';
      entry.finalAnswer = '';
    }
    notifyListeners();
  }

  void updateRoundOne({
    required String playerName,
    String? defense,
    String? accusation,
  }) {
    final entry = _entryFor(playerName);
    if (entry == null) return;
    if (defense != null) entry.defense = defense;
    if (accusation != null) entry.accusation = accusation;
    notifyListeners();
  }

  void updateFinalAnswer({
    required String playerName,
    required String answer,
  }) {
    final entry = _entryFor(playerName);
    if (entry == null) return;
    entry.finalAnswer = answer;
    notifyListeners();
  }

  Future<void> submitRoundOne() async {
    if (!canSubmitRoundOne) return;
    loading = true;
    step = GameStep.kadiQuestions;
    notifyListeners();

    try {
      final raw = await aiTextService.rawRequest(
        type: 'kadi_opening',
        systemPrompt:
            'Sen BLAME! içindeki Kadı Modusun. Hikaye modundaki anlatıcı kadar canlı, yaratıcı ve akıcı yaz; ama sesin tamamen modern, komik ve teatral bir kadı olsun. İnsanlar gerçek hukuki çözüm aramıyor, arkadaş arasında absürt bir anlaşmazlığı sana taşıyor. Kararların ve yorumların zekice, eğlenceli, alaycı ama sıcak olsun. $_languageInstruction Sadece JSON döndür.',
        prompt: _buildOpeningPrompt(),
      );
      _applyOpening(_extract(raw));
    } catch (_) {
      _applyOpeningFallback();
    }

    loading = false;
    notifyListeners();
  }

  Future<void> submitFinalAnswers() async {
    if (!canSubmitAnswers) return;
    loading = true;
    step = GameStep.kadiVerdict;
    notifyListeners();

    try {
      final raw = await aiTextService.rawRequest(
        type: 'kadi_verdict',
        systemPrompt:
            'Sen BLAME! içindeki Kadı Modusun. Hikaye modundaki anlatıcı kadar güçlü ve akıcı yazarsın ama sesin tamamen komik bir kadıdır: laf sokan, abartılı, yaratıcı, sosyal medya paylaşımına uygun ve unutulmaz. Bu mod gerçek sorun çözmek için değil, arkadaşlar arasındaki eğlenceli tartışmaları tatlı bir karara bağlamak için oynanır. Tarafları dinleyip komik ama net bir hüküm verirsin. $_languageInstruction Sadece JSON döndür.',
        prompt: _buildVerdictPrompt(),
      );
      _applyVerdict(_extract(raw));
    } catch (_) {
      _applyVerdictFallback();
    }

    loading = false;
    notifyListeners();
  }

  void reset() {
    step = GameStep.kadiSetup;
    playerNames = [];
    topic = '';
    entries = [];
    openingComment = '';
    verdict = '';
    winnerName = '';
    loserName = '';
    punishment = '';
    closingLine = '';
    loading = false;
    notifyListeners();
  }

  String buildShareText(S s) {
    final winner = winnerName.isEmpty ? s.kadiNoWinner : winnerName;
    final loser = loserName.isEmpty ? s.kadiNoLoser : loserName;
    return '${s.modeKadi} — $topic\n'
        '${s.kadiWinner}: $winner\n'
        '${s.kadiLoser}: $loser\n'
        '${s.kadiPunishmentLabel}: $punishment\n\n'
        '$verdict\n\n'
        '${s.shareHashtag} ${s.shareWebsite}';
  }

  KadiEntry? _entryFor(String playerName) {
    for (final entry in entries) {
      if (entry.playerName == playerName) return entry;
    }
    return null;
  }

  String _buildOpeningPrompt() {
    return jsonEncode({
      'language': _language.name,
      'output_language': _languageName,
      'mode': 'kadi',
      'topic': topic,
      'case_file': [
        for (final entry in entries)
          {
            'speaker': entry.playerName,
            'self_defense': entry.defense,
            'complaint_about_the_other_side': entry.accusation,
          }
      ],
      'instructions': [
        'Summarize the conflict in a funny but fair way.',
        'Speak explicitly in the voice of a witty Kadı, as if announcing the first hearing.',
        'Use playful courtroom phrasing, short punchy observations, and specific callbacks to what each player wrote.',
        'Do not rename any real player names.',
        'Ask one short, sharp clarification question for each player.',
        'Questions should help identify who is more justified.',
        'Keep the tone playful and social-media-friendly, not cruel.',
        'Avoid bland generic mediator language. Make it sound like an entertaining mini-trial.',
        'Be easy to read. Prefer short sentences over long tangled paragraphs.',
        'Never swap roles between players. If Burak says "Ilgın kept me waiting", that complaint belongs to Burak and must not be retold as if Ilgın said it.',
        'When you summarize each side, clearly anchor the claim to the same speaker who wrote it.',
        'If the facts are thin or one-sided, admit the ambiguity instead of inventing motives.',
      ],
      'hard_rules': {
        'do_not_mix_up_speaker_and_target': true,
        'do_not_invent_new_conflict_details': true,
        'always_name_the_speaker_before_their_claim': true,
      },
      'output_schema': {
        'opening_comment':
            '85-120 words in $_languageName, vivid, funny, easy to scan, and clearly spoken by a Kadı',
        'questions': [
          {
            'player': 'exact player name',
            'question':
                'one short clarification question in $_languageName, written in playful Kadı voice',
          }
        ],
      },
    });
  }

  String _buildVerdictPrompt() {
    return jsonEncode({
      'language': _language.name,
      'output_language': _languageName,
      'mode': 'kadi',
      'topic': topic,
      'round_one': [
        for (final entry in entries)
          {
            'speaker': entry.playerName,
            'self_defense': entry.defense,
            'complaint_about_the_other_side': entry.accusation,
            'question': entry.question,
            'final_answer': entry.finalAnswer,
          }
      ],
      'instructions': [
        'Name who is more right and who is more wrong.',
        'If the situation is mixed, still pick a primary winner and loser.',
        'Give a funny punishment that matches the topic.',
        'Keep it witty, memorable, and shareable.',
        'Write like a charismatic Kadı delivering a theatrical but affectionate ruling.',
        'Reference specific contradictions or funny details from the players whenever possible.',
        'Make the punishment feel topical and annoyingly fair, like something friends would actually laugh and do.',
        'Do not be mean, hateful, or humiliating.',
        'Never confuse who complained about what. Keep each accusation attached to the same speaker who originally wrote it.',
        'Be concise and readable. Strong short jokes beat long messy paragraphs.',
      ],
      'hard_rules': {
        'do_not_mix_up_speaker_and_target': true,
        'do_not_invent_new_conflict_details': true,
        'the_loser_must_match_the_reasoning_in_the_verdict': true,
      },
      'output_schema': {
        'winner': 'exact player name',
        'loser': 'exact player name',
        'verdict':
            '110-170 words in $_languageName, clearly in Kadı voice, with setup, judgment, and punchy finish',
        'punishment': 'one short funny punishment in $_languageName',
        'closing_line':
            'one short punchline in $_languageName that sounds quoteable',
      },
    });
  }

  void _applyOpening(Map<String, dynamic>? json) {
    if (json == null) {
      _applyOpeningFallback();
      return;
    }

    openingComment = ((json['opening_comment'] as String?) ?? '').trim();
    if (openingComment.isEmptyOrNull) {
      openingComment = _language == AppLanguage.en
          ? 'This honorable court has heard the first wave of melodrama. The facts are blurry, the confidence levels are unreasonable, and someone here is clearly overacting.'
          : 'Muhterem mahkeme ilk tur melodramı dinledi. Deliller bulanık, özgüvenler haddinden fazla ve burada biri net biçimde gereğinden fazla rol kesiyor.';
    }

    final questions = json['questions'] as List? ?? const [];
    for (final entry in entries) {
      entry.question = '';
      entry.finalAnswer = '';
      for (final item in questions) {
        if (item is Map<String, dynamic> &&
            (item['player'] as String?)?.trim().toLowerCase() ==
                entry.playerName.toLowerCase()) {
          entry.question = (item['question'] as String? ?? '').trim();
        }
      }
      if (entry.question.isEmpty) {
        entry.question = _language == AppLanguage.en
            ? 'What exactly did you do, with full confidence, that made this nonsense worse?'
            : 'Tam bir özgüvenle, bu saçmalığı daha da büyütmek için tam olarak ne yaptın?';
      }
    }
  }

  void _applyVerdict(Map<String, dynamic>? json) {
    if (json == null) {
      _applyVerdictFallback();
      return;
    }

    winnerName =
        _validatedName(json['winner'] as String?) ?? entries.first.playerName;
    loserName = _validatedName(json['loser'] as String?) ??
        entries
            .firstWhere((entry) => entry.playerName != winnerName,
                orElse: () => entries.first)
            .playerName;
    verdict = (json['verdict'] as String?)?.trim() ?? '';
    punishment = (json['punishment'] as String?)?.trim() ?? '';
    closingLine = (json['closing_line'] as String?)?.trim() ?? '';

    if (verdict.isEmpty) {
      _applyVerdictFallback();
      return;
    }

    if (punishment.isEmpty) {
      punishment = _language == AppLanguage.en
          ? 'The loser must buy snacks and publicly admit the other side had a point.'
          : 'Haksız taraf atıştırmalık alacak ve karşı tarafın bir noktada haklı olduğunu kabul edecek.';
    }
  }

  String? _validatedName(String? value) {
    if (value == null) return null;
    final lower = value.trim().toLowerCase();
    for (final entry in entries) {
      if (entry.playerName.toLowerCase() == lower) return entry.playerName;
    }
    return null;
  }

  void _applyOpeningFallback() {
    openingComment = _language == AppLanguage.en
        ? 'The honorable Kadı has reviewed the opening chaos. Everyone sounds both innocent and suspicious, which is an impressive level of social confusion.'
        : 'Muhterem Kadı açılış kaosunu dinledi. Herkes aynı anda hem masum hem de şüpheli görünmeyi başarmış; bu da özel bir sosyal beceri sayılır.';
    for (final entry in entries) {
      entry.question = _language == AppLanguage.en
          ? 'In one sentence, what should this glorious court know about your side before it loses patience?'
          : 'Tek cümlede, bu yüce mahkemenin sabrı taşmadan önce senin tarafın hakkında neyi bilmesi gerekir?';
      entry.finalAnswer = '';
    }
  }

  void _applyVerdictFallback() {
    winnerName = entries.isNotEmpty ? entries.first.playerName : '';
    loserName = entries.length > 1 ? entries[1].playerName : winnerName;
    verdict = _language == AppLanguage.en
        ? 'After reviewing the evidence, the speeches, and the completely unnecessary confidence levels, this court rules that $winnerName is more right. $loserName did not merely join the chaos, but upgraded it to premium nonsense.'
        : 'Mahkeme; delilleri, savunmaları ve tamamen gereksiz özgüven seviyelerini dikkatle inceledi. Buna göre $winnerName daha haklı bulundu. $loserName ise kaosa katılmakla kalmayıp onu premium seviyeye yükseltti.';
    punishment = _language == AppLanguage.en
        ? '$loserName must bring snacks, deliver an apology with ridiculous theatrical sincerity, and let $winnerName choose the next plan without a single complaint.'
        : '$loserName atıştırmalık getirecek, gereğinden fazla tiyatral bir samimiyetle özür dileyecek ve bir sonraki planı $winnerName tek bir itiraz duymadan seçecek.';
    closingLine = _language == AppLanguage.en
        ? 'Court dismissed. The group chat may now continue its noble mockery.'
        : 'Duruşma bitmiştir. Grup sohbeti asil alay faaliyetlerine devam edebilir.';
  }

  Map<String, dynamic>? _extract(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      final match = RegExp(r'\{[\s\S]*\}').firstMatch(raw);
      if (match != null) {
        try {
          final decoded = jsonDecode(match.group(0)!);
          if (decoded is Map<String, dynamic>) return decoded;
        } catch (_) {}
      }
    }
    return null;
  }
}

extension on String? {
  bool get isEmptyOrNull => this == null || this!.trim().isEmpty;
}
