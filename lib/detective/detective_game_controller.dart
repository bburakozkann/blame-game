import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../ai/ai_text_service.dart';
import '../core/l10n.dart';
import '../core/game_step.dart';

// ─── Veri modelleri ───────────────────────────────────────────────────────────

class DetectiveItem {
  DetectiveItem({required this.name, required this.detail, this.icon = '📦'});
  final String name;
  final String detail; // Hikayeye bağlı açıklama
  final String icon;
}

class DetectivePlayer {
  DetectivePlayer({required this.name, required this.className, required this.skillName,
    required this.skillDesc, required this.diceBonus, this.health = 3});
  final String name;
  final String className;
  final String skillName;
  final String skillDesc;
  final int diceBonus;
  int health;
  bool get isAlive => health > 0;
}

enum RiskLevel { safe, risky, dangerous, deadly }

class DetectiveOption {
  const DetectiveOption({
    required this.text,
    required this.needsDice,
    required this.threshold,
    required this.diceReason,
    required this.skillAdvantage,
    required this.risk,
    required this.failEffect,
  });
  final String text;
  final bool needsDice;
  final int threshold;
  final String diceReason;
  final String skillAdvantage; // "Burak(Kilit uzmanı): eşik 2 azalır"
  final RiskLevel risk;
  final String failEffect;

  bool get isDangerous => risk == RiskLevel.dangerous || risk == RiskLevel.deadly;
}

class DetectiveScene {
  DetectiveScene({required this.narrative, required this.options,
    this.foundItems = const [], this.lostItems = const []});
  final String narrative;
  final List<DetectiveOption> options;
  final List<DetectiveItem> foundItems;
  final List<String> lostItems;
  String? chosenOption;
  int? diceRoll;
  String? dicePlayer;
  bool? diceSuccess;
}

// ─── Controller ──────────────────────────────────────────────────────────────

class DetectiveGameController extends ChangeNotifier {
  DetectiveGameController({required this.aiTextService});
  final AiTextService aiTextService;

  AppLanguage get _language => aiTextService.language;
  String get _languageInstruction => _language.aiLanguageInstruction;
  String get _languageName => _language.fullName;

  // State
  GameStep step = GameStep.detectiveSetup;
  List<String> playerNames = [];
  String topic = '';
  String openingNarrative = '';
  List<DetectivePlayer> players = [];
  List<DetectiveScene> scenes = [];
  List<DetectiveItem> inventory = [];
  String endingText = '';
  bool loading = false;
  int skillRevealIdx = 0;

  // Zar bekleme
  DetectiveOption? pendingOption;
  String? pendingOptionText; // Manuel yazılan karar

  static const maxInventory = 6;
  static const maxScenes = 20;

  // Getters
  List<DetectivePlayer> get alive => players.where((p) => p.isAlive).toList();
  bool get gameOver => players.isNotEmpty && alive.isEmpty;
  DetectiveScene? get current => scenes.isEmpty ? null : scenes.last;

  // ─── Setup ─────────────────────────────────────────────────────────────────

  void setPlayers(List<String> names) {
    playerNames = [...names];
    notifyListeners();
  }

  Future<void> begin(String inputTopic) async {
    topic = inputTopic;
    loading = true;
    step = GameStep.detectiveIntro;
    notifyListeners();

    try {
      final raw = await aiTextService.rawRequest(
        type: 'detective_start',
        systemPrompt: 'Sen bir RPG Oyun Yöneticisisin. $_languageInstruction Sadece JSON döndür.',
        prompt: _buildIntroPrompt(),
      );
      _applyIntro(_extract(raw));
    } catch (e) {
      _fallbackIntro();
    }

    loading = false;
    skillRevealIdx = 0;
    step = GameStep.detectiveSkillReveal;
    notifyListeners();
  }

  void nextSkillReveal() {
    if (skillRevealIdx < players.length - 1) {
      skillRevealIdx++;
      notifyListeners();
    } else {
      _beginFirstScene();
    }
  }

  // ─── Oyun akışı ────────────────────────────────────────────────────────────

  Future<void> _beginFirstScene() async {
    loading = true;
    step = GameStep.detectiveScene;
    notifyListeners();
    await _fetchScene(decision: null, roll: null, rollSuccess: null, rollPlayer: null);
    loading = false;
    notifyListeners();
  }

  Future<void> choose(DetectiveOption option) async {
    current?.chosenOption = option.text;
    if (option.needsDice) {
      pendingOption = option;
      step = GameStep.detectiveDice;
      notifyListeners();
    } else {
      loading = true;
      step = GameStep.detectiveScene;
      notifyListeners();
      await _fetchScene(decision: option.text, roll: null, rollSuccess: null, rollPlayer: null);
      loading = false;
      notifyListeners();
    }
  }

  Future<void> chooseCustom(String text) async {
    current?.chosenOption = text;
    loading = true;
    step = GameStep.detectiveScene;
    notifyListeners();
    // Manuel karar — zarsız, direkt hikayeye yansıt
    await _fetchScene(decision: text, roll: null, rollSuccess: null, rollPlayer: null, isCustom: true);
    loading = false;
    notifyListeners();
  }

  Future<void> submitRoll(int roll, String rollerName) async {
    final option = pendingOption;
    if (option == null) return;

    current?.diceRoll = roll;
    current?.dicePlayer = rollerName;

    // Eşik hesapla — zarı atan oyuncunun uzmanlığı varsa bonus uygula
    int effectiveThreshold = option.threshold;
    if (option.skillAdvantage.isNotEmpty) {
      final roller = players.firstWhere((p) => p.name == rollerName, orElse: () => players.first);
      effectiveThreshold = (option.threshold - roller.diceBonus).clamp(1, 6);
    }

    final success = roll >= effectiveThreshold;
    current?.diceSuccess = success;

    // Başarısız — zarı atan oyuncunun canı gider
    if (!success) {
      _applyDamage(rollerName, option.risk, roll);
      notifyListeners(); // Can barı hemen güncellenir
    }

    if (gameOver) {
      endingText = 'Tüm maceraperestler hayatını kaybetti...';
      step = GameStep.detectiveEnding;
      notifyListeners();
      return;
    }

    loading = true;
    step = GameStep.detectiveScene;
    notifyListeners();

    if (scenes.length >= maxScenes) {
      await _fetchEnding();
    } else {
      await _fetchScene(
        decision: option.text,
        roll: roll,
        rollSuccess: success,
        rollPlayer: rollerName,
      );
      loading = false;
      notifyListeners();
    }
  }

  void _applyDamage(String playerName, RiskLevel risk, int roll) {
    final p = players.firstWhere((pl) => pl.name == playerName, orElse: () => players.first);
    if (!p.isAlive) return;
    switch (risk) {
      case RiskLevel.deadly:
        p.health = roll == 1 ? 0 : (p.health - 2).clamp(0, 3);
      case RiskLevel.dangerous:
        p.health = (p.health - 1).clamp(0, 3);
      default:
        break;
    }
  }

  // Envanter
  void dropItem(int index) {
    if (index >= 0 && index < inventory.length) {
      inventory.removeAt(index);
      notifyListeners();
    }
  }

  DetectiveItem? pendingNewItem;

  void acceptSwap(int replaceIndex) {
    final item = pendingNewItem;
    if (item == null) return;
    if (replaceIndex >= 0 && replaceIndex < inventory.length) {
      inventory[replaceIndex] = item;
    }
    pendingNewItem = null;
    notifyListeners();
  }

  void rejectNewItem() {
    pendingNewItem = null;
    notifyListeners();
  }

  void endGame() => _fetchEnding();

  void reset() {
    step = GameStep.detectiveSetup;
    playerNames = [];
    topic = '';
    openingNarrative = '';
    players = [];
    scenes = [];
    inventory = [];
    endingText = '';
    loading = false;
    skillRevealIdx = 0;
    pendingOption = null;
    pendingOptionText = null;
    pendingNewItem = null;
    notifyListeners();
  }

  // ─── Sahne fetch ───────────────────────────────────────────────────────────

  Future<void> _fetchScene({
    required String? decision,
    required int? roll,
    required bool? rollSuccess,
    required String? rollPlayer,
    bool isCustom = false,
  }) async {
    try {
      final raw = await aiTextService.rawRequest(
        type: 'detective_scene',
        systemPrompt: _buildSceneSystem(),
        prompt: _buildScenePrompt(
          decision: decision,
          roll: roll,
          rollSuccess: rollSuccess,
          rollPlayer: rollPlayer,
          isCustom: isCustom,
        ),
      );
      final json = _extract(raw);
      if (json == null) { scenes.add(_fallbackScene()); return; }
      _applyScene(json);
    } catch (_) {
      scenes.add(_fallbackScene());
    }
  }

  Future<void> _fetchEnding() async {
    loading = true;
    step = GameStep.detectiveEnding;
    notifyListeners();
    try {
      final raw = await aiTextService.rawRequest(
        type: 'detective_ending',
        systemPrompt: 'Sen bir RPG Oyun Yöneticisisin. $_languageInstruction Sadece JSON döndür.',
        prompt: _buildEndingPrompt(),
      );
      final json = _extract(raw);
      endingText = json?['ending'] as String? ?? 'Macera sona erdi.';
      final epilogue = json?['epilogue'] as String? ?? '';
      if (epilogue.isNotEmpty) endingText += '\n\n── Epilog ──\n\n$epilogue';
    } catch (_) {
      endingText = 'Macera sona erdi.';
    }
    loading = false;
    notifyListeners();
  }

  // ─── Prompt builders ───────────────────────────────────────────────────────

  String _buildIntroPrompt() {
    return jsonEncode({
      'language': _language.name,
      'output_language': _languageName,
      'görev': 'RPG macerasını başlat',
      'konu': topic,
      'oyuncular': playerNames,
      'talimatlar': [
        'Her oyuncuya konuya uygun bir sınıf ve özel yetenek ver',
        'Başlangıç eşyaları konuya doğrudan bağlı olsun',
        'Açılış sahnesi: atmosferik, yavaş tempolu, gerilim kurucu. Aksiyon hemen başlamasın.',
        'Eşya detail alanı: o eşyanın hikayedeki anlamı, içinde ne var, neden önemli',
        'Gerçek oyuncu isimlerini ASLA değiştirme; players listesindeki isimleri aynen koru.',
        'Ama senin ürettiğin yeni isimler, lakaplar, sınıf adları, eşya adları ve flavor terimleri output_language ile aynı dil/kültür tonunda olsun.',
        'output_language English ise Elif, Burak gibi Türkçe NPC adı veya kültürel isim uydurma; bunun yerine English-compatible adlar ve terimler kullan.',
      ],
      'çıktı_formatı': {
        'opening': '200-250 word opening scene in $_languageName, use all player names',
        'setting': 'Yer ve zaman (1 cümle)',
        'players': [
          {
            'name': 'oyuncu adı (players listesinden)',
            'class_name': 'class name in the selected language',
            'skill_name': 'specialty name in the selected language (3-4 words)',
            'skill_desc': 'what this skill does in the selected language (1 sentence)',
            'dice_bonus': 1,
          }
        ],
        'starting_items': [
          {
            'name': 'item name in the selected language',
            'detail': 'the importance and story meaning of this item in the selected language',
            'icon': 'emoji',
          }
        ],
      },
    });
  }

  String _buildSceneSystem() {
    final playerStatus = players.map((p) {
      final hp = p.isAlive ? '${p.health}/3❤' : '💀ÖLMÜŞ';
      return '${p.name}[${p.className}, yetenek="${p.skillName}"(+${p.diceBonus}), $hp]';
    }).join(' | ');

    final inv = inventory.isEmpty
        ? 'Boş'
        : inventory.map((i) => '"${i.name}": ${i.detail}').join('; ');

    final history = scenes.isEmpty ? 'Henüz sahne yok' : scenes.asMap().entries.map((e) {
      final s = e.value;
      final dice = s.diceRoll != null
          ? ' → ${s.dicePlayer} zar:${s.diceRoll}(${s.diceSuccess == true ? "✓" : "✗"})'
          : '';
      return 'S${e.key + 1}: ${s.narrative.length > 120 ? s.narrative.substring(0, 120) + "…" : s.narrative} | Karar: ${s.chosenOption ?? "-"}$dice';
    }).join('\n');

    return '''Sen BLAME! RPG modunun Oyun Yöneticisisin.
KONU: $topic
SAHNE: ${scenes.length + 1}/$maxScenes

OYUNCULAR: $playerStatus

ENVANTER: $inv

HİKAYE GEÇMİŞİ:
$history

ZORUNLU KURALLAR:
1. Hikayeyi GEÇMİŞLE TUTARLI sürdür. Önceki olayları, kararları ve eşyaları hatırla.
2. Önceki KARAR ne idiyse sahnenin BAŞINDA bunun sonucunu anlat.
3. Envanterdeki eşyaları hikayeye DOĞAL biçimde dahil et.
4. Seçenekler her sahnede FARKLI yaklaşımlar sunsun. Aynı yeteneği arka arkaya kullandırma.
5. Zar SADECE gerçek risk/çatışma anlarında gerekli. Basit eylemler için zar isteme.
6. ZAR EŞİKLERİ ZORUNLU: risky=4, dangerous=5, deadly=6. Uzmanlık bonusu eşiği yalnızca 1 düşürür.
7. Zarı atan oyuncunun uzmanlığı konuyla ilgiliyse skill_advantage alanına yaz.
8. Eşya ÇOK NADİR bulunur — ortalama her 5 sahnede bir, SADECE mantıklı fiziksel eylemde (sandık açmak, ceset aramak, oda karıştırmak vb). items_found genellikle BOŞ bırak.
8. Eşya kaybı SADECE hikayede geçen olaydan olur, items_lost'a yaz.
9. Manuel karar gelirse (is_custom:true) o kararı HİKAYEYE DOĞRUDAN YANSIT.
10. En az 2, en fazla 4 seçenek sun.
11. players listesindeki gerçek oyuncu isimlerini değiştirme. Ama yeni ürettiğin NPC/yer/eşya/sınıf/rol adları output_language ile uyumlu olsun.
$_languageInstruction Sadece JSON döndür.''';
  }

  String _buildScenePrompt({
    required String? decision,
    required int? roll,
    required bool? rollSuccess,
    required String? rollPlayer,
    required bool isCustom,
  }) {
    String context = '';

    if (isCustom && decision != null) {
      context = 'OYUNCU ÖZEL KARAR VERDİ: "$decision" — Bu kararı sahnenin başında doğrudan anlat ve sonucunu göster.';
    } else if (decision != null) {
      context = 'Önceki karar: "$decision"';
    }

    if (roll != null && rollPlayer != null) {
      final result = rollSuccess == true
          ? '$rollPlayer BAŞARDI ($roll geldi) — olumlu sonucu sahnenin başında anlat'
          : '$rollPlayer BAŞARISIZ OLDU ($roll geldi) — $rollPlayer zarar gördü/başarısız oldu, bunu sahnenin BAŞINDA mutlaka ve dramatik biçimde anlat';
      context += '\nZAR SONUCU: $result';
    }

    return jsonEncode({
      'language': _language.name,
      'output_language': _languageName,
      'naming_rules': [
        'Keep real player names exactly as provided.',
        'Any newly invented NPC names, labels, class names, place names, item names, and dramatic titles must fit output_language.',
        'If output_language is English, do not invent Turkish-style names unless the topic explicitly requires that culture.',
      ],
      'karar_bağlamı': context.isEmpty ? 'İlk sahne — ortamı ve atmosferi tanıt' : context,
      'is_custom': isCustom,
      'çıktı_formatı': {
        'narrative': '150-220 words in $_languageName, cinematic. Start directly with the consequence of the previous decision. Use all senses.',
        'items_found': [],
        'items_lost': ['kayıp eşya adı'],
        'options': [
          {
            'text': 'Option text in the selected language — clear and concrete action',
            'needs_dice': false,
            'threshold': 5,
            'dice_reason': 'What the roll is testing in the selected language — only if there is real risk',
            'skill_advantage': 'Whose skill helps this roll, in the selected language',
            'risk': 'safe',
            'fail_effect': 'Concrete failure result in the selected language',
          }
        ],
      },
    });
  }

  String _buildEndingPrompt() {
    final history = scenes.map((s) {
      return '${s.narrative.substring(0, s.narrative.length.clamp(0, 80))}… [${s.chosenOption ?? "-"}]';
    }).join(' → ');

    return jsonEncode({
      'language': _language.name,
      'output_language': _languageName,
      'naming_rules': [
        'Keep real player names exactly as provided.',
        'Any newly invented names, epithets, item references, or world labels must fit output_language.',
      ],
      'konu': topic,
      'oyuncular': players.map((p) => '${p.name}(${p.isAlive ? "hayatta" : "ölmüş"})').join(', '),
      'envanter': inventory.map((i) => i.name).join(', '),
      'hikaye': history,
      'çıktı_formatı': {
        'ending': '200-300 word epic ending in $_languageName. Tie together all decisions, items, and deaths.',
        'epilogue': '2-3 sentence epilogue for each player in $_languageName',
      },
    });
  }

  // ─── Apply helpers ─────────────────────────────────────────────────────────

  void _applyIntro(Map<String, dynamic>? json) {
    if (json == null) { _fallbackIntro(); return; }

    openingNarrative = json['opening'] as String? ?? '';
    final playersRaw = json['players'] as List? ?? [];
    players = playerNames.map((name) {
      final data = playersRaw.firstWhere(
        (p) => (p['name'] as String? ?? '').toLowerCase() == name.toLowerCase(),
        orElse: () => <String, dynamic>{},
      );
      return DetectivePlayer(
        name: name,
        className: data['class_name'] as String? ?? 'Araştırmacı',
        skillName: data['skill_name'] as String? ?? 'Gözlem',
        skillDesc: data['skill_desc'] as String? ?? 'Çevresini gözlemler.',
        diceBonus: (data['dice_bonus'] as num?)?.toInt() ?? 1,
      );
    }).toList();

    inventory.clear();
    final items = json['starting_items'] as List? ?? [];
    for (final item in items) {
      if (item is Map<String, dynamic> && inventory.length < maxInventory) {
        final name = (item['name'] as String? ?? '').trim();
        if (name.isNotEmpty) {
          inventory.add(DetectiveItem(
            name: name,
            detail: item['detail'] as String? ?? '',
            icon: item['icon'] as String? ?? '📦',
          ));
        }
      }
    }
  }

  void _applyScene(Map<String, dynamic> json) {
    final narrative = json['narrative'] as String? ?? '';
    final optionsRaw = json['options'] as List? ?? [];

    final options = optionsRaw.whereType<Map<String, dynamic>>().map((o) {
      final riskStr = o['risk'] as String? ?? 'safe';
      final risk = {
        'safe': RiskLevel.safe,
        'risky': RiskLevel.risky,
        'dangerous': RiskLevel.dangerous,
        'deadly': RiskLevel.deadly,
      }[riskStr] ?? RiskLevel.safe;

      return DetectiveOption(
        text: o['text'] as String? ?? '',
        needsDice: o['needs_dice'] == true,
        threshold: (o['threshold'] as num?)?.toInt() ?? 4,
        diceReason: o['dice_reason'] as String? ?? '',
        skillAdvantage: o['skill_advantage'] as String? ?? '',
        risk: risk,
        failEffect: o['fail_effect'] as String? ?? '',
      );
    }).where((o) => o.text.isNotEmpty).toList();

    if (options.isEmpty) { scenes.add(_fallbackScene()); return; }

    // Bulunan eşyalar
    final foundRaw = json['items_found'] as List? ?? [];
    final found = foundRaw.whereType<Map<String, dynamic>>().map((i) {
      final name = (i['name'] as String? ?? '').trim();
      if (name.isEmpty) return null;
      return DetectiveItem(name: name, detail: i['detail'] as String? ?? '', icon: i['icon'] as String? ?? '📦');
    }).whereType<DetectiveItem>().toList();

    // Kaybedilen eşyalar
    final lostRaw = json['items_lost'] as List? ?? [];
    final lost = lostRaw.map((e) => e.toString().trim()).where((s) => s.isNotEmpty).toList();

    // Eşyaları uygula
    for (final l in lost) {
      inventory.removeWhere((i) => i.name.toLowerCase() == l.toLowerCase());
    }
    for (final f in found) {
      if (inventory.length < maxInventory) {
        inventory.add(f);
      } else {
        pendingNewItem = f;
      }
    }

    scenes.add(DetectiveScene(narrative: narrative, options: options, foundItems: found, lostItems: lost));
  }

  void _fallbackIntro() {
    openingNarrative = _language == AppLanguage.en ? 'The adventure begins...' : 'Macera başlıyor...';
    players = playerNames.map((n) => DetectivePlayer(
      name: n,
      className: _language == AppLanguage.en ? 'Investigator' : 'Araştırmacı',
      skillName: _language == AppLanguage.en ? 'Observation' : 'Gözlem',
      skillDesc: _language == AppLanguage.en ? 'Observes the environment carefully.' : 'Çevresini iyi gözlemler.',
      diceBonus: 1,
    )).toList();
  }

  DetectiveScene _fallbackScene() => DetectiveScene(
    narrative: _language == AppLanguage.en ? 'The team is considering the next move.' : 'Ekip bir sonraki adımı değerlendiriyor.',
    options: [
      DetectiveOption(
        text: _language == AppLanguage.en ? 'Search the area carefully' : 'Çevreyi dikkatlice tara',
        needsDice: false,
        threshold: 4,
        diceReason: '',
        skillAdvantage: '',
        risk: RiskLevel.safe,
        failEffect: '',
      ),
      DetectiveOption(
        text: _language == AppLanguage.en ? 'Try the dangerous path' : 'Tehlikeli yolu dene',
        needsDice: true,
        threshold: 4,
        diceReason: _language == AppLanguage.en ? 'High risk' : 'Yüksek risk',
        skillAdvantage: '',
        risk: RiskLevel.dangerous,
        failEffect: _language == AppLanguage.en ? 'You get injured' : 'Yaralanırsın',
      ),
    ],
  );

  Map<String, dynamic>? _extract(String raw) {
    String candidate = raw.trim();
    try {
      final outer = jsonDecode(candidate);
      if (outer is Map && outer['text'] is String) candidate = outer['text'] as String;
    } catch (_) {}
    try {
      final d = jsonDecode(candidate);
      if (d is Map<String, dynamic>) return d;
    } catch (_) {}
    final s = candidate.indexOf('{');
    final e = candidate.lastIndexOf('}');
    if (s < 0 || e <= s) return null;
    try {
      final d = jsonDecode(candidate.substring(s, e + 1));
      if (d is Map<String, dynamic>) return d;
    } catch (_) {}
    return null;
  }
}
