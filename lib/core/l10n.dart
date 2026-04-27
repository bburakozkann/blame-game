// ignore_for_file: lines_longer_than_80_chars

/// Supported languages
enum AppLanguage { tr, en, fr, de, zh, ko }

extension AppLanguageLabel on AppLanguage {
  String get label {
    switch (this) {
      case AppLanguage.tr:
        return 'TR';
      case AppLanguage.en:
        return 'EN';
      case AppLanguage.fr:
        return 'FR';
      case AppLanguage.de:
        return 'DE';
      case AppLanguage.zh:
        return '中文';
      case AppLanguage.ko:
        return '한국어';
    }
  }

  String get fullName {
    switch (this) {
      case AppLanguage.tr:
        return 'Türkçe';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.fr:
        return 'Français';
      case AppLanguage.de:
        return 'Deutsch';
      case AppLanguage.zh:
        return '中文';
      case AppLanguage.ko:
        return '한국어';
    }
  }

  // AI prompt için dil kodu
  String get aiLanguageInstruction {
    switch (this) {
      case AppLanguage.tr:
        return 'Türkçe yaz.';
      case AppLanguage.en:
        return 'Write in English.';
      case AppLanguage.fr:
        return 'Écris en français.';
      case AppLanguage.de:
        return 'Schreibe auf Deutsch.';
      case AppLanguage.zh:
        return '用中文写。';
      case AppLanguage.ko:
        return '한국어로 작성하세요.';
    }
  }
}

/// All UI strings in one place
class S {
  const S._(this.lang);
  final AppLanguage lang;

  static S of(AppLanguage lang) => S._(lang);

  // --- General ---
  String get appTitle => _t(
      tr: 'BLAME!',
      en: 'BLAME!',
      fr: 'BLAME!',
      de: 'BLAME!',
      zh: 'BLAME!',
      ko: 'BLAME!');
  String get fileNo => _t(
      tr: 'DOSYA NO',
      en: 'FILE NO',
      fr: 'DOSSIER N°',
      de: 'AKTE NR.',
      zh: '文件编号',
      ko: '파일 번호');
  String get secretDoc => _t(
      tr: 'GİZLİ BELGE',
      en: 'SECRET FILE',
      fr: 'DOCUMENT SECRET',
      de: 'GEHEIMAKTE',
      zh: '机密文件',
      ko: '비밀 문서');
  String get version => _t(
      tr: 'v1.0', en: 'v1.0', fr: 'v1.0', de: 'v1.0', zh: 'v1.0', ko: 'v1.0');

  // --- Mod İsimleri ---
  String get modeSuspect => _t(
      tr: 'Suçlu Kim?',
      en: 'Who Did It?',
      fr: 'Qui Est Coupable?',
      de: 'Wer war es?',
      zh: '谁是罪犯？',
      ko: '범인은 누구?');
  String get modeSuspectDesc => _t(
      tr: 'Bir kişi suçlu olur, biri hakim. Kalan herkes birbirini şüpheli göstermeye çalışır.',
      en: 'One player is guilty, one is the judge, and everyone else tries to look innocent.',
      fr: 'Un joueur est coupable, un autre est juge, et les autres se rendent mutuellement suspects.',
      de: 'Eine Person ist schuldig, eine ist Richter, und alle anderen machen sich gegenseitig verdächtig.',
      zh: '一人是罪犯，一人是法官，其他人都试着把嫌疑推给别人。',
      ko: '한 명은 범인, 한 명은 판사, 나머지는 서로를 의심스럽게 만듭니다.');
  String get modeStory => _t(
      tr: 'Hikaye Modu',
      en: 'Story Mode',
      fr: 'Mode Histoire',
      de: 'Geschichte Modus',
      zh: '故事模式',
      ko: '스토리 모드');
  String get modeStoryDesc => _t(
      tr: 'Yapay zeka size özel bir macera kurar, kararları siz verirsiniz. Tek kişiyle de oynanır.',
      en: 'AI builds a custom adventure for you, and you decide what happens next. Can be played solo.',
      fr: "L'IA crée une aventure sur mesure, et vous décidez de la suite. Jouable en solo.",
      de: 'Die KI baut ein eigenes Abenteuer für euch, und ihr entscheidet, was passiert. Auch solo spielbar.',
      zh: 'AI会为你生成专属冒险，而你来决定接下来会发生什么。也可单人游玩。',
      ko: 'AI가 맞춤형 모험을 만들고, 다음 전개는 여러분이 결정합니다. 혼자도 가능.');
  String get modeKadi => _t(
      tr: 'Kadı Modu',
      en: 'Kadi Mode',
      fr: 'Mode Kadi',
      de: 'Kadi Modus',
      zh: '卡迪模式',
      ko: '카디 모드');
  String get modeKadiDesc => _t(
      tr: 'Herkes kendi tarafını anlatır, kadı da komik bir hüküm verir. Günlük tartışmalar için ideal.',
      en: 'Everyone tells their side, and the Kadi delivers a funny verdict. Great for everyday arguments.',
      fr: 'Chacun raconte sa version, puis le Kadi rend un verdict comique. Idéal pour les petites disputes du quotidien.',
      de: 'Jede Seite erzählt ihre Version, und der Kadi fällt ein lustiges Urteil. Ideal für alltägliche Streitereien.',
      zh: '每个人讲述自己的版本，然后卡迪给出搞笑裁决。很适合日常小争论。',
      ko: '각자 자기 입장을 말하고, 카디가 웃긴 판결을 내립니다. 일상적인 티격태격에 잘 어울립니다.');

  // --- Setup Screen ---
  String get players => _t(
      tr: 'OYUNCULAR',
      en: 'PLAYERS',
      fr: 'JOUEURS',
      de: 'SPIELER',
      zh: '玩家',
      ko: '플레이어');
  String get addPlayer => _t(
      tr: 'İsim ekle...',
      en: 'Add name...',
      fr: 'Ajouter un nom...',
      de: 'Name hinzufügen...',
      zh: '添加名字...',
      ko: '이름 추가...');
  String get addPlayerCta => _t(
      tr: 'OYUNCU EKLE',
      en: 'ADD PLAYER',
      fr: 'AJOUTER UN JOUEUR',
      de: 'SPIELER HINZUFÜGEN',
      zh: '添加玩家',
      ko: '플레이어 추가');
  String get addBtn => _t(tr: '+', en: '+', fr: '+', de: '+', zh: '+', ko: '+');
  String get noPlayers => _t(
      tr: 'Henüz oyuncu yok. Bu bile şüpheli.',
      en: 'No players yet. That itself is suspicious.',
      fr: 'Aucun joueur. C\'est déjà suspect.',
      de: 'Noch keine Spieler. Das ist verdächtig.',
      zh: '还没有玩家。这本身就很可疑。',
      ko: '아직 플레이어 없음. 그것 자체가 의심스럽다.');
  String get playerCount => _t(
      tr: 'oyuncu',
      en: 'players',
      fr: 'joueurs',
      de: 'Spieler',
      zh: '名玩家',
      ko: '명');
  String get playerCountIdeal => _t(
      tr: '3-8 arası ideal',
      en: '3-8 is ideal',
      fr: '3-8 est idéal',
      de: '3-8 ist ideal',
      zh: '3-8人最佳',
      ko: '3-8명이 이상적');
  String get gameMode => _t(
      tr: 'OYUN MODU',
      en: 'GAME MODE',
      fr: 'MODE DE JEU',
      de: 'SPIELMODUS',
      zh: '游戏模式',
      ko: '게임 모드');
  String get startGame => _t(
      tr: 'OYUNA BAŞLA',
      en: 'START GAME',
      fr: 'COMMENCER',
      de: 'SPIEL STARTEN',
      zh: '开始游戏',
      ko: '게임 시작');
  String get minPlayersError => _t(
      tr: 'En az 3 kişi lazım.',
      en: 'At least 3 players required.',
      fr: 'Il faut au moins 3 joueurs.',
      de: 'Mindestens 3 Spieler erforderlich.',
      zh: '至少需要3名玩家。',
      ko: '최소 3명의 플레이어가 필요합니다.');
  String get kadiMinPlayersError => _t(
      tr: 'Kadı modu için en az 2 taraf lazım.',
      en: 'Kadi Mode needs at least 2 sides.',
      fr: 'Le mode Kadi nécessite au moins 2 camps.',
      de: 'Für den Kadi-Modus braucht ihr mindestens 2 Seiten.',
      zh: '卡迪模式至少需要2方。',
      ko: '카디 모드는 최소 2명이 필요합니다.');
  String playersRequired(int count) => _t(
      tr: 'En az $count kişi lazım.',
      en: 'At least $count players required.',
      fr: 'Il faut au moins $count joueurs.',
      de: 'Mindestens $count Spieler erforderlich.',
      zh: '至少需要$count名玩家。',
      ko: '최소 $count명의 플레이어가 필요합니다.');
  String playersRequirementBadge(int count) => _t(
      tr: '$count+ OYUNCU',
      en: '$count+ PLAYERS',
      fr: '$count+ JOUEURS',
      de: '$count+ SPIELER',
      zh: '$count+ 玩家',
      ko: '$count+ 플레이어');
  String get active => _t(
      tr: 'AKTİF', en: 'ACTIVE', fr: 'ACTIF', de: 'AKTIV', zh: '激活', ko: '활성');
  String get locked => _t(
      tr: 'KİLİTLİ',
      en: 'LOCKED',
      fr: 'VERROUILLÉ',
      de: 'GESPERRT',
      zh: '已锁定',
      ko: '잠김');
  String get comingSoon => _t(
      tr: 'YAKINDA',
      en: 'COMING SOON',
      fr: 'BIENTÔT',
      de: 'DEMNÄCHST',
      zh: '即将推出',
      ko: '곧 출시');

  // --- Role Reveal ---
  String get givePhone => _t(
      tr: 'telefonu ver',
      en: 'pass the phone',
      fr: 'passer le téléphone',
      de: 'Handy weitergeben',
      zh: '传递手机',
      ko: '폰 전달');
  String get othersLookAway => _t(
      tr: 'Diğerleri bakmasın. Sadece',
      en: 'Others look away. Only',
      fr: 'Les autres regardent ailleurs. Seulement',
      de: 'Andere wegschauen. Nur',
      zh: '其他人请勿偷看。只有',
      ko: '다른 사람들은 눈을 돌려라. 오직');
  String get shouldRead => _t(
      tr: 'okusun.',
      en: 'should read.',
      fr: 'doit lire.',
      de: 'soll lesen.',
      zh: '可以看。',
      ko: '만 읽으세요.');
  String get seeRole => _t(
      tr: 'ROLÜMÜ GÖR',
      en: 'SEE MY ROLE',
      fr: 'VOIR MON RÔLE',
      de: 'MEINE ROLLE',
      zh: '查看我的角色',
      ko: '내 역할 보기');
  String get secretRole => _t(
      tr: 'Gizli Rol',
      en: 'Secret Role',
      fr: 'Rôle Secret',
      de: 'Geheimrolle',
      zh: '秘密角色',
      ko: '비밀 역할');
  String get secretIdentity => _t(
      tr: '— gizli kimlik —',
      en: '— secret identity —',
      fr: '— identité secrète —',
      de: '— geheime Identität —',
      zh: '— 秘密身份 —',
      ko: '— 비밀 정체 —');
  String get yourMission => _t(
      tr: '// görevin',
      en: '// your mission',
      fr: '// ta mission',
      de: '// deine Aufgabe',
      zh: '// 你的任务',
      ko: '// 당신의 임무');
  String get seenRole => _t(
      tr: 'GÖRDÜM, TELEFONU GERİ VER',
      en: 'SEEN IT, PASS BACK',
      fr: 'VU, REPASSER LE TÉLÉPHONE',
      de: 'GESEHEN, ZURÜCKGEBEN',
      zh: '已看，传回手机',
      ko: '확인함, 폰 돌려줘');
  String get playerOf => _t(
      tr: 'oyuncu',
      en: 'player',
      fr: 'joueur',
      de: 'Spieler',
      zh: '玩家',
      ko: '플레이어');
  String get secret => _t(
      tr: 'GİZLİ',
      en: 'SECRET',
      fr: 'SECRET',
      de: 'GEHEIM',
      zh: '机密',
      ko: '비밀');

  // --- Roles ---
  String get roleCulprit => _t(
      tr: 'SUÇLU',
      en: 'CULPRIT',
      fr: 'COUPABLE',
      de: 'TÄTER',
      zh: '罪犯',
      ko: '범인');
  String get roleInnocent => _t(
      tr: 'MASUM',
      en: 'INNOCENT',
      fr: 'INNOCENT',
      de: 'UNSCHULDIG',
      zh: '无辜者',
      ko: '무고한');
  String get roleJudge => _t(
      tr: 'HAKİM', en: 'JUDGE', fr: 'JUGE', de: 'RICHTER', zh: '法官', ko: '판사');
  String get roleDetective => _t(
      tr: 'DEDEKTİF',
      en: 'DETECTIVE',
      fr: 'DÉTECTIVE',
      de: 'DETEKTIV',
      zh: '侦探',
      ko: '탐정');
  String get culpritInstruction => _t(
        tr: 'Sen suçlusun ama kimse bilmiyor. Tartışmada kendini savun, şüpheyi başkalarına yönelt. Fazla rahat durma — bu seni ele verir.',
        en: 'You are the culprit but no one knows. Defend yourself, redirect suspicion. Don\'t be too relaxed — it gives you away.',
        fr: 'Tu es coupable mais personne ne le sait. Défends-toi, redirige les soupçons. Ne sois pas trop détendu — ça te trahit.',
        de: 'Du bist der Täter, aber niemand weiß es. Verteidige dich, lenke den Verdacht. Sei nicht zu entspannt — das verrät dich.',
        zh: '你是罪犯，但没人知道。为自己辩护，转移嫌疑。不要太放松——这会出卖你。',
        ko: '당신이 범인이지만 아무도 모릅니다. 자신을 변호하고 의심을 다른 곳으로 돌리세요. 너무 여유롭게 굴지 마세요 — 들킬 수 있어요.',
      );
  String get innocentInstruction => _t(
        tr: 'Sen masumssun ama bunu kanıtlaman lazım. Gerçek suçluyu bul, argümanlarını güçlü tut.',
        en: 'You are innocent but you need to prove it. Find the real culprit, keep your arguments strong.',
        fr: 'Tu es innocent mais tu dois le prouver. Trouve le vrai coupable, garde tes arguments solides.',
        de: 'Du bist unschuldig, musst es aber beweisen. Finde den echten Täter, halte deine Argumente stark.',
        zh: '你是无辜的，但你需要证明这一点。找出真正的罪犯，保持你的论点有力。',
        ko: '당신은 무고하지만 증명해야 합니다. 진짜 범인을 찾고 논거를 강하게 유지하세요.',
      );
  String get judgeInstruction => _t(
        tr: 'Sen hakimsin. Tartışmayı yönet, kimseyi suçlama, sadece gözlemle ve masayı dengede tut.',
        en: 'You are the judge. Moderate the discussion, don\'t accuse anyone, just observe and keep the table balanced.',
        fr: 'Tu es le juge. Modère la discussion, n\'accuse personne, observe et garde l\'équilibre.',
        de: 'Du bist der Richter. Moderiere die Diskussion, beschuldige niemanden, beobachte nur.',
        zh: '你是法官。主持讨论，不要指责任何人，只是观察并保持平衡。',
        ko: '당신은 판사입니다. 토론을 진행하고, 아무도 비난하지 말고, 관찰하며 균형을 유지하세요.',
      );

  // --- Phase Story ---
  String get step => _t(
      tr: 'ADIM', en: 'STEP', fr: 'ÉTAPE', de: 'SCHRITT', zh: '步骤', ko: '단계');
  String get phase =>
      _t(tr: 'Faz', en: 'Phase', fr: 'Phase', de: 'Phase', zh: '阶段', ko: '페이즈');
  String get evidence => _t(
      tr: 'KANIT',
      en: 'EVIDENCE',
      fr: 'PREUVE',
      de: 'BEWEIS',
      zh: '证据',
      ko: '증거');
  String get caseFile => _t(
      tr: 'Olay dosyası',
      en: 'Case file',
      fr: 'Dossier',
      de: 'Fallakte',
      zh: '案件档案',
      ko: '사건 파일');
  String get aiWriting => _t(
      tr: 'AI YAZIYOR',
      en: 'AI WRITING',
      fr: 'IA ÉCRIT',
      de: 'KI SCHREIBT',
      zh: 'AI写作中',
      ko: 'AI 작성중');
  String get preparing => _t(
      tr: 'SORGU HAZIRLANIYOR...',
      en: 'PREPARING CASE...',
      fr: 'PRÉPARATION...',
      de: 'VORBEREITUNG...',
      zh: '准备中...',
      ko: '준비중...');
  String get startDiscussion => _t(
      tr: 'TARTIŞMAYI BAŞLAT',
      en: 'START DISCUSSION',
      fr: 'COMMENCER LA DISCUSSION',
      de: 'DISKUSSION STARTEN',
      zh: '开始讨论',
      ko: '토론 시작');
  String get phaseIntro => _t(
      tr: 'FAZ GİRİŞİ',
      en: 'PHASE INTRO',
      fr: 'INTRO DE PHASE',
      de: 'PHASEN-INTRO',
      zh: '阶段介绍',
      ko: '페이즈 소개');

  // --- Discussion ---
  String get discussion => _t(
      tr: 'TARTIŞMA',
      en: 'DISCUSSION',
      fr: 'DISCUSSION',
      de: 'DISKUSSION',
      zh: '讨论',
      ko: '토론');
  String get timeLeft => _t(
      tr: 'Kalan süre',
      en: 'Time left',
      fr: 'Temps restant',
      de: 'Verbleibende Zeit',
      zh: '剩余时间',
      ko: '남은 시간');
  String get discussionOngoing => _t(
      tr: 'TARTIŞMA DEVAM EDİYOR',
      en: 'DISCUSSION ONGOING',
      fr: 'DISCUSSION EN COURS',
      de: 'DISKUSSION LÄUFT',
      zh: '讨论进行中',
      ko: '토론 진행중');
  String get timeUp => _t(
      tr: 'SÜRE DOLDU',
      en: 'TIME UP',
      fr: 'TEMPS ÉCOULÉ',
      de: 'ZEIT ABGELAUFEN',
      zh: '时间到',
      ko: '시간 종료');
  String get aiNote => _t(
      tr: '// AI notu',
      en: '// AI note',
      fr: '// Note IA',
      de: '// KI-Notiz',
      zh: '// AI备注',
      ko: '// AI 메모');
  String get aiSilent => _t(
      tr: 'AI susuyor. Şimdi sıra sizde.',
      en: 'AI is silent. Now it\'s your turn.',
      fr: 'L\'IA se tait. C\'est votre tour.',
      de: 'KI schweigt. Jetzt seid ihr dran.',
      zh: 'AI保持沉默。现在轮到你们了。',
      ko: 'AI가 침묵합니다. 이제 당신 차례입니다.');
  String get skipTime => _t(
      tr: 'Süreyi bitir',
      en: 'Skip timer',
      fr: 'Passer le temps',
      de: 'Zeit überspringen',
      zh: '跳过计时',
      ko: '타이머 건너뛰기');
  String get goToStatements => _t(
      tr: 'YAZILI İFADEYE GEÇ',
      en: 'GO TO STATEMENTS',
      fr: 'PASSER AUX DÉCLARATIONS',
      de: 'ZU AUSSAGEN',
      zh: '进入书面陈述',
      ko: '서면 진술로 이동');

  // --- Written Input ---
  String get statements => _t(
      tr: 'İFADE',
      en: 'STATEMENT',
      fr: 'DÉCLARATION',
      de: 'AUSSAGE',
      zh: '陈述',
      ko: '진술');
  String get writtenStatements => _t(
      tr: 'Yazılı İfadeler',
      en: 'Written Statements',
      fr: 'Déclarations Écrites',
      de: 'Schriftliche Aussagen',
      zh: '书面陈述',
      ko: '서면 진술');
  String get whoisGuilty => _t(
      tr: 'Suçlu kim?',
      en: 'Who is guilty?',
      fr: 'Qui est coupable?',
      de: 'Wer ist schuldig?',
      zh: '谁有罪？',
      ko: '누가 유죄입니까?');
  String get why => _t(
      tr: 'Neden?',
      en: 'Why?',
      fr: 'Pourquoi?',
      de: 'Warum?',
      zh: '为什么？',
      ko: '왜요?');
  String get yourReason => _t(
      tr: 'gerekçeni yaz...',
      en: 'write your reason...',
      fr: 'écris ta raison...',
      de: 'Begründung eingeben...',
      zh: '写下你的理由...',
      ko: '이유를 적으세요...');
  String get yourDefense => _t(
      tr: 'Kendi savunman',
      en: 'Your defense',
      fr: 'Ta défense',
      de: 'Deine Verteidigung',
      zh: '你的辩护',
      ko: '당신의 변호');
  String get defenseHint => _t(
      tr: 'masadaki tavrın neydi?...',
      en: 'how did you act at the table?...',
      fr: 'comment as-tu agi à table?...',
      de: 'wie hast du dich verhalten?...',
      zh: '你在桌上的态度是什么？...',
      ko: '테이블에서 어떻게 행동했나요?...');
  String get saveNext => _t(
      tr: 'KAYDET → SIRA:',
      en: 'SAVE → NEXT:',
      fr: 'SAUVER → SUIVANT:',
      de: 'SPEICHERN → NÄCHSTER:',
      zh: '保存 → 下一位:',
      ko: '저장 → 다음:');
  String get sendToAi => _t(
      tr: 'AI ANALİZİNE GÖNDER',
      en: 'SEND TO AI ANALYSIS',
      fr: 'ENVOYER À L\'ANALYSE IA',
      de: 'ZUR KI-ANALYSE SENDEN',
      zh: '发送给AI分析',
      ko: 'AI 분석에 보내기');
  String get completed => _t(
      tr: 'tamamlandı',
      en: 'completed',
      fr: 'terminé',
      de: 'abgeschlossen',
      zh: '已完成',
      ko: '완료');

  // --- AI Analysis ---
  String get analysis => _t(
      tr: 'ANALİZ',
      en: 'ANALYSIS',
      fr: 'ANALYSE',
      de: 'ANALYSE',
      zh: '分析',
      ko: '분석');
  String get aiAnalyzing => _t(
      tr: 'AI analiz ediyor',
      en: 'AI analyzing',
      fr: 'IA en analyse',
      de: 'KI analysiert',
      zh: 'AI分析中',
      ko: 'AI 분석중');
  String get analyzing => _t(
      tr: 'DOSYA İNCELENİYOR...',
      en: 'ANALYZING FILE...',
      fr: 'ANALYSE EN COURS...',
      de: 'DATEI WIRD ANALYSIERT...',
      zh: '正在分析文件...',
      ko: '파일 분석중...');
  String get working => _t(
      tr: 'ÇALIŞIYOR',
      en: 'WORKING',
      fr: 'EN COURS',
      de: 'LÄUFT',
      zh: '运行中',
      ko: '작동중');
  String get aiOpinion => _t(
      tr: 'AI yorumu',
      en: 'AI opinion',
      fr: 'Opinion IA',
      de: 'KI-Meinung',
      zh: 'AI意见',
      ko: 'AI 의견');
  String get suspicionHeat => _t(
      tr: '// şüphe ısısı',
      en: '// suspicion heat',
      fr: '// chaleur du soupçon',
      de: '// Verdachtshitze',
      zh: '// 怀疑热度',
      ko: '// 의심 강도');
  String get nextPhase => _t(
      tr: 'SONRAKI FAZA GEÇ',
      en: 'NEXT PHASE',
      fr: 'PHASE SUIVANTE',
      de: 'NÄCHSTE PHASE',
      zh: '下一阶段',
      ko: '다음 페이즈');
  String get finalPhase => _t(
      tr: 'FİNAL KARARA GEÇ',
      en: 'GO TO FINAL',
      fr: 'ALLER AU FINAL',
      de: 'ZUM FINALE',
      zh: '进入最终决定',
      ko: '최종 결정으로');
  String get earlyFinal => _t(
      tr: 'Erken Final Kararı Ver',
      en: 'Early Final Decision',
      fr: 'Décision Finale Anticipée',
      de: 'Frühes Finale',
      zh: '提前最终决定',
      ko: '조기 최종 결정');
  String get phaseAnalysis => _t(
      tr: 'FAZ ANALİZİ',
      en: 'PHASE ANALYSIS',
      fr: 'ANALYSE DE PHASE',
      de: 'PHASENANALYSE',
      zh: '阶段分析',
      ko: '페이즈 분석');

  // --- Final Screen ---
  String get result => _t(
      tr: 'SONUÇ',
      en: 'RESULT',
      fr: 'RÉSULTAT',
      de: 'ERGEBNIS',
      zh: '结果',
      ko: '결과');
  String get solved => _t(
      tr: 'ÇÖZÜLDÜ',
      en: 'SOLVED',
      fr: 'RÉSOLU',
      de: 'GELÖST',
      zh: '已解决',
      ko: '해결됨');
  String get finalDecision => _t(
      tr: 'KARAR',
      en: 'VERDICT',
      fr: 'VERDICT',
      de: 'URTEIL',
      zh: '裁决',
      ko: '판결');
  String get lastDecision => _t(
      tr: 'Son karar',
      en: 'Final verdict',
      fr: 'Verdict final',
      de: 'Endurteil',
      zh: '最终裁决',
      ko: '최종 판결');
  String get closeFile => _t(
      tr: 'DOSYAYI KAPAT',
      en: 'CLOSE THE FILE',
      fr: 'FERMER LE DOSSIER',
      de: 'AKTE SCHLIESSEN',
      zh: '关闭案件',
      ko: '파일 닫기');
  String get realCulprit => _t(
      tr: 'gerçek suçlu',
      en: 'real culprit',
      fr: 'vrai coupable',
      de: 'echter Täter',
      zh: '真正的罪犯',
      ko: '진짜 범인');
  String get culpritIdentified => _t(
      tr: 'SUÇLU — TESPİT EDİLDİ',
      en: 'CULPRIT — IDENTIFIED',
      fr: 'COUPABLE — IDENTIFIÉ',
      de: 'TÄTER — IDENTIFIZIERT',
      zh: '罪犯 — 已确认',
      ko: '범인 — 확인됨');
  String get fileClosed => _t(
      tr: 'dosya kapatıldı',
      en: 'file closed',
      fr: 'dossier fermé',
      de: 'Akte geschlossen',
      zh: '案件已关闭',
      ko: '파일 닫힘');
  String get aiLastNote => _t(
      tr: '// AI son notu',
      en: '// AI final note',
      fr: '// Note finale IA',
      de: '// KI-Abschlussnote',
      zh: '// AI最终备注',
      ko: '// AI 최종 메모');
  String get titles => _t(
      tr: '// unvanlar',
      en: '// titles',
      fr: '// titres',
      de: '// Titel',
      zh: '// 称号',
      ko: '// 칭호');
  String get share => _t(
      tr: 'PAYLAŞ',
      en: 'SHARE',
      fr: 'PARTAGER',
      de: 'TEILEN',
      zh: '分享',
      ko: '공유');
  String get newGame => _t(
      tr: 'YENİ OYUN',
      en: 'NEW GAME',
      fr: 'NOUVEAU JEU',
      de: 'NEUES SPIEL',
      zh: '新游戏',
      ko: '새 게임');
  String get mainMenu => _t(
      tr: 'Ana Menüye Dön',
      en: 'Back to Menu',
      fr: 'Retour au Menu',
      de: 'Zurück zum Menü',
      zh: '返回主菜单',
      ko: '메인 메뉴로');
  String get shareHashtag => _t(
      tr: '#BLAME',
      en: '#BLAME',
      fr: '#BLAME',
      de: '#BLAME',
      zh: '#BLAME',
      ko: '#BLAME');
  String get shareWebsite => _t(
      tr: 'blame-game.app',
      en: 'blame-game.app',
      fr: 'blame-game.app',
      de: 'blame-game.app',
      zh: 'blame-game.app',
      ko: 'blame-game.app');
  String get copied => _t(
      tr: 'Paylaşım kopyalandı!',
      en: 'Copied to clipboard!',
      fr: 'Copié!',
      de: 'Kopiert!',
      zh: '已复制!',
      ko: '복사됨!');
  String get or =>
      _t(tr: 'veya', en: 'or', fr: 'ou', de: 'oder', zh: '或者', ko: '또는');

  // --- Detective Mode ---
  String get minOnePlayerError => _t(
      tr: 'En az 1 oyuncu gerekli.',
      en: 'At least 1 player required.',
      fr: 'Au moins 1 joueur requis.',
      de: 'Mindestens 1 Spieler erforderlich.',
      zh: '至少需要1名玩家。',
      ko: '최소 1명의 플레이어가 필요합니다.');
  String startMode(String modeName) => _t(
        tr: '$modeName BAŞLAT',
        en: 'START $modeName',
        fr: 'COMMENCER $modeName',
        de: '$modeName STARTEN',
        zh: '开始$modeName',
        ko: '$modeName 시작',
      );
  String get detectiveModeTitle => _t(
      tr: 'DEDEKTİF MODU',
      en: 'DETECTIVE MODE',
      fr: 'MODE DÉTECTIVE',
      de: 'DETEKTIVMODUS',
      zh: '侦探模式',
      ko: '탐정 모드');
  String get storyTopic => _t(
      tr: 'HİKAYE KONUSU',
      en: 'STORY TOPIC',
      fr: 'SUJET DE L’HISTOIRE',
      de: 'GESCHICHTENTHEMA',
      zh: '故事主题',
      ko: '스토리 주제');
  String get topicGuidance => _t(
      tr: 'Yapay zeka hikayeyi, karakterleri ve eşyaları bu konuya göre kuracak.',
      en: 'AI will build the story, characters, and items around this topic.',
      fr: 'L’IA construira l’histoire, les personnages et les objets autour de ce thème.',
      de: 'Die KI baut Geschichte, Figuren und Gegenstände um dieses Thema auf.',
      zh: 'AI会围绕这个主题构建故事、角色和物品。',
      ko: 'AI가 이 주제를 바탕으로 이야기, 캐릭터, 아이템을 구성합니다.');
  String get kadiTopicTitle => _t(
      tr: 'DAVA KONUSU',
      en: 'CASE TOPIC',
      fr: 'SUJET DE L’AFFAIRE',
      de: 'STREITTHEMA',
      zh: '案件主题',
      ko: '사건 주제');
  String get kadiTopicGuidance => _t(
      tr: 'Gerçek hayattaki anlaşmazlığı kısa ama net yaz. Kadı, buna göre tarafları sorgulayacak.',
      en: 'Write the real-life disagreement clearly and briefly. The Kadi will question everyone based on it.',
      fr: 'Décris le désaccord réel de façon claire et brève. Le Kadi interrogera ensuite les parties.',
      de: 'Beschreibt den echten Streit kurz und klar. Der Kadi wird danach alle dazu befragen.',
      zh: '请简明清楚地写下现实中的分歧，卡迪会据此提问。',
      ko: '현실의 다툼을 짧고 명확하게 적어 주세요. 카디가 이를 바탕으로 질문합니다.');
  String get kadiTopicHint => _t(
      tr: 'Örn: Kim yüzünden tatile geç çıkıldı?\nYa da: Son dilim pizzayı kim hak ediyordu?',
      en: 'Ex: Who caused the vacation to start late?\nOr: Who really deserved the last slice of pizza?',
      fr: 'Ex : Qui a retardé le départ en vacances ?\nOu : Qui méritait vraiment la dernière part de pizza ?',
      de: 'Bsp.: Wer hat den Urlaubsstart verzögert?\nOder: Wer hat das letzte Pizzastück wirklich verdient?',
      zh: '例如：是谁害得旅行出发晚了？\n或者：最后一块披萨到底该归谁？',
      ko: '예: 누가 여행 출발을 늦췄나요?\n또는: 마지막 피자 한 조각은 누가 받아야 했나요?');
  String get kadiStartCase => _t(
      tr: 'DAVAYI AÇ',
      en: 'OPEN THE CASE',
      fr: 'OUVRIR L’AFFAIRE',
      de: 'FALL ERÖFFNEN',
      zh: '开始审理',
      ko: '사건 시작');
  String get detectiveTopicHint => _t(
      tr: 'Örn: Ortaçağ şatosunda bir suikast soruşturması...\nYa da: Silahlı çeteden kaçış...',
      en: 'Ex: A murder investigation in a medieval castle...\nOr: Escaping from an armed gang...',
      fr: 'Ex : Une enquête pour meurtre dans un château médiéval...\nOu : Une fuite face à un gang armé...',
      de: 'Bsp.: Eine Mordermittlung in einer mittelalterlichen Burg...\nOder: Flucht vor einer bewaffneten Bande...',
      zh: '例如：在中世纪城堡中调查一场谋杀案……\n或者：逃离一伙武装帮派……',
      ko: '예: 중세 성에서 벌어진 살인 사건 수사...\n또는: 무장 갱단으로부터의 탈출...');
  String get detectiveTopicHintShort => _t(
      tr: 'Örn: Terk edilmiş bir manastırda cinayeti çözün...',
      en: 'Ex: Solve a murder in an abandoned monastery...',
      fr: 'Ex : Résolvez un meurtre dans un monastère abandonné...',
      de: 'Bsp.: Löst einen Mord in einem verlassenen Kloster...',
      zh: '例如：在一座废弃修道院中破解一场谋杀案……',
      ko: '예: 버려진 수도원에서 벌어진 살인 사건을 해결하세요...');
  String get startStory => _t(
      tr: 'HİKAYEYİ BAŞLAT',
      en: 'START THE STORY',
      fr: 'COMMENCER L’HISTOIRE',
      de: 'GESCHICHTE STARTEN',
      zh: '开始故事',
      ko: '스토리 시작');
  String get back => _t(
      tr: 'Geri Dön',
      en: 'Go Back',
      fr: 'Retour',
      de: 'Zurück',
      zh: '返回',
      ko: '뒤로 가기');
  String get backToMainMenu => _t(
      tr: 'Ana Menüye Dön',
      en: 'Back to Main Menu',
      fr: 'Retour au Menu Principal',
      de: 'Zurück zum Hauptmenü',
      zh: '返回主菜单',
      ko: '메인 메뉴로 돌아가기');
  String get storyBuilding => _t(
      tr: 'HİKAYE KURULUYOR...',
      en: 'BUILDING THE STORY...',
      fr: 'CRÉATION DE L’HISTOIRE...',
      de: 'GESCHICHTE WIRD AUFGEBAUT...',
      zh: '正在构建故事...',
      ko: '이야기 생성 중...');
  String get loading => _t(
      tr: 'YÜKLENİYOR...',
      en: 'LOADING...',
      fr: 'CHARGEMENT...',
      de: 'LÄDT...',
      zh: '加载中...',
      ko: '로딩 중...');
  String get storyBegins => _t(
      tr: '// HİKAYE BAŞLIYOR',
      en: '// THE STORY BEGINS',
      fr: '// L’HISTOIRE COMMENCE',
      de: '// DIE GESCHICHTE BEGINNT',
      zh: '// 故事开始',
      ko: '// 이야기가 시작된다');
  String get startingInventory => _t(
      tr: '// BAŞLANGIÇ ENVANTERİ',
      en: '// STARTING INVENTORY',
      fr: '// INVENTAIRE DE DÉPART',
      de: '// STARTINVENTAR',
      zh: '// 初始背包',
      ko: '// 시작 인벤토리');
  String get viewCharacters => _t(
      tr: 'KARAKTERLERİ GÖR →',
      en: 'VIEW CHARACTERS →',
      fr: 'VOIR LES PERSONNAGES →',
      de: 'CHARAKTERE ANZEIGEN →',
      zh: '查看角色 →',
      ko: '캐릭터 보기 →');
  String characterProgress(int current, int total) => _t(
      tr: 'KARAKTER $current / $total',
      en: 'CHARACTER $current / $total',
      fr: 'PERSONNAGE $current / $total',
      de: 'CHARAKTER $current / $total',
      zh: '角色 $current / $total',
      ko: '캐릭터 $current / $total');
  String get classLabel => _t(
      tr: '// SINIF',
      en: '// CLASS',
      fr: '// CLASSE',
      de: '// KLASSE',
      zh: '// 职业',
      ko: '// 클래스');
  String get skillLabel => _t(
      tr: '// UZMANLIK',
      en: '// SPECIALTY',
      fr: '// SPÉCIALITÉ',
      de: '// SPEZIALGEBIET',
      zh: '// 专长',
      ko: '// 전문성');
  String expertiseDice(int bonus) => _t(
      tr: 'Uzmanlık zarı: eşik $bonus azalır',
      en: 'Expertise die: threshold reduced by $bonus',
      fr: 'Dé d’expertise : seuil réduit de $bonus',
      de: 'Spezialwürfel: Schwelle um $bonus reduziert',
      zh: '专长骰：阈值减少 $bonus',
      ko: '전문성 주사위: 기준치 $bonus 감소');
  String get healthLabel => _t(
      tr: 'CAN: ', en: 'HP: ', fr: 'PV : ', de: 'LP: ', zh: '生命值：', ko: '체력: ');
  String get seenNext => _t(
      tr: 'GÖRDÜM → SONRAKI',
      en: 'SEEN IT → NEXT',
      fr: 'VU → SUIVANT',
      de: 'GESEHEN → WEITER',
      zh: '已查看 → 下一位',
      ko: '확인함 → 다음');
  String get startAdventure => _t(
      tr: 'MACERAYA BAŞLA',
      en: 'START THE ADVENTURE',
      fr: 'COMMENCER L’AVENTURE',
      de: 'ABENTEUER STARTEN',
      zh: '开始冒险',
      ko: '모험 시작');
  String get sceneLoading => _t(
      tr: 'SAHNE YÜKLENİYOR...',
      en: 'LOADING SCENE...',
      fr: 'CHARGEMENT DE LA SCÈNE...',
      de: 'SZENE WIRD GELADEN...',
      zh: '场景加载中...',
      ko: '장면 로딩 중...');
  String sceneNumber(int number) => _t(
      tr: 'SAHNE $number',
      en: 'SCENE $number',
      fr: 'SCÈNE $number',
      de: 'SZENE $number',
      zh: '场景 $number',
      ko: '장면 $number');
  String get sceneLabel => _t(
      tr: '// SAHNE',
      en: '// SCENE',
      fr: '// SCÈNE',
      de: '// SZENE',
      zh: '// 场景',
      ko: '// 장면');
  String get risky => _t(
      tr: '⚠ RİSKLİ',
      en: '⚠ RISKY',
      fr: '⚠ RISQUÉ',
      de: '⚠ RISKANT',
      zh: '⚠ 有风险',
      ko: '⚠ 위험');
  String get dangerous => _t(
      tr: '☠ TEHLİKELİ',
      en: '☠ DANGEROUS',
      fr: '☠ DANGEREUX',
      de: '☠ GEFÄHRLICH',
      zh: '☠ 危险',
      ko: '☠ 위험');
  String get deadly => _t(
      tr: '💀 ÖLÜM RİSKİ',
      en: '💀 DEADLY',
      fr: '💀 MORTEL',
      de: '💀 TÖDLICH',
      zh: '💀 致命',
      ko: '💀 치명적');
  String failEffect(String text) => _t(
      tr: 'Başarısız: $text',
      en: 'On failure: $text',
      fr: 'En cas d’échec : $text',
      de: 'Bei Fehlschlag: $text',
      zh: '失败时：$text',
      ko: '실패 시: $text');
  String get writeYourOwnDecision => _t(
      tr: 'Kendi kararını yaz...',
      en: 'Write your own decision...',
      fr: 'Écris ta propre décision...',
      de: 'Schreibe deine eigene Entscheidung...',
      zh: '写下你自己的决定...',
      ko: '직접 결정을 입력하세요...');
  String get whatDoYouWantToDo => _t(
      tr: 'Ne yapmak istiyorsunuz?',
      en: 'What do you want to do?',
      fr: 'Que voulez-vous faire ?',
      de: 'Was möchtet ihr tun?',
      zh: '你们想做什么？',
      ko: '무엇을 하고 싶나요?');
  String get decide => _t(
      tr: 'KARAR VER',
      en: 'DECIDE',
      fr: 'DÉCIDER',
      de: 'ENTSCHEIDEN',
      zh: '做出决定',
      ko: '결정하기');
  String get cancel => _t(
      tr: 'İPTAL',
      en: 'CANCEL',
      fr: 'ANNULER',
      de: 'ABBRECHEN',
      zh: '取消',
      ko: '취소');
  String get endStory => _t(
      tr: 'HİKAYEYİ SONLANDIR →',
      en: 'END THE STORY →',
      fr: 'TERMINER L’HISTOIRE →',
      de: 'GESCHICHTE BEENDEN →',
      zh: '结束故事 →',
      ko: '이야기 종료 →');
  String get diceRoll => _t(
      tr: 'ZAR ATMA',
      en: 'DICE ROLL',
      fr: 'LANCER DE DÉS',
      de: 'WÜRFELWURF',
      zh: '掷骰子',
      ko: '주사위 굴리기');
  String thresholdLabel(int threshold) => _t(
      tr: 'EŞİK: $threshold+',
      en: 'THRESHOLD: $threshold+',
      fr: 'SEUIL : $threshold+',
      de: 'SCHWELLE: $threshold+',
      zh: '阈值：$threshold+',
      ko: '기준치: $threshold+');
  String get whoRolls => _t(
      tr: '// ZAR KİMİN ATACAK?',
      en: '// WHO ROLLS?',
      fr: '// QUI LANCE ?',
      de: '// WER WÜRFELT?',
      zh: '// 谁来掷骰子？',
      ko: '// 누가 주사위를 굴리나요?');
  String ifFails(String text) => _t(
      tr: 'Başarısız olursa: $text',
      en: 'If it fails: $text',
      fr: 'En cas d’échec : $text',
      de: 'Wenn es fehlschlägt: $text',
      zh: '如果失败：$text',
      ko: '실패하면: $text');
  String get tap => _t(
      tr: 'DOKUN', en: 'TAP', fr: 'TOUCHE', de: 'TIPPEN', zh: '点击', ko: '터치');
  String successThreshold(int threshold) => _t(
      tr: '✓ BAŞARILI — $threshold veya üzeri gerekiyordu',
      en: '✓ SUCCESS — needed $threshold or higher',
      fr: '✓ RÉUSSI — il fallait $threshold ou plus',
      de: '✓ ERFOLG — $threshold oder höher nötig',
      zh: '✓ 成功——需要 $threshold 或更高',
      ko: '✓ 성공 — $threshold 이상 필요');
  String failThreshold(int threshold) => _t(
      tr: '✗ BAŞARISIZ — $threshold veya üzeri gerekiyordu',
      en: '✗ FAILED — needed $threshold or higher',
      fr: '✗ ÉCHEC — il fallait $threshold ou plus',
      de: '✗ FEHLGESCHLAGEN — $threshold oder höher nötig',
      zh: '✗ 失败——需要 $threshold 或更高',
      ko: '✗ 실패 — $threshold 이상 필요');
  String get applyResult => _t(
      tr: 'SONUCU UYGULA',
      en: 'APPLY RESULT',
      fr: 'APPLIQUER LE RÉSULTAT',
      de: 'ERGEBNIS ANWENDEN',
      zh: '应用结果',
      ko: '결과 적용');
  String get tapToRoll => _t(
      tr: 'Zarı atmak için dokunun',
      en: 'Tap to roll the die',
      fr: 'Touchez pour lancer le dé',
      de: 'Tippe, um zu würfeln',
      zh: '点击掷骰子',
      ko: '주사위를 굴리려면 터치하세요');
  String get storyWrappingUp => _t(
      tr: 'HİKAYE TAMAMLANIYOR...',
      en: 'WRAPPING UP THE STORY...',
      fr: 'FIN DE L’HISTOIRE...',
      de: 'GESCHICHTE WIRD ABGESCHLOSSEN...',
      zh: '故事即将结束...',
      ko: '이야기를 마무리하는 중...');
  String get adventureEnded => _t(
      tr: '— MACERA SONA ERDİ —',
      en: '— THE ADVENTURE HAS ENDED —',
      fr: '— L’AVENTURE EST TERMINÉE —',
      de: '— DAS ABENTEUER IST ZU ENDE —',
      zh: '— 冒险结束了 —',
      ko: '— 모험이 끝났습니다 —');
  String get outcome => _t(
      tr: '// SONUÇ',
      en: '// OUTCOME',
      fr: '// RÉSULTAT',
      de: '// ERGEBNIS',
      zh: '// 结果',
      ko: '// 결과');
  String get finale => _t(
      tr: '// FİNAL',
      en: '// FINALE',
      fr: '// FINALE',
      de: '// FINALE',
      zh: '// 结局',
      ko: '// 피날레');
  String get newStory => _t(
      tr: 'YENİ HİKAYE',
      en: 'NEW STORY',
      fr: 'NOUVELLE HISTOIRE',
      de: 'NEUE GESCHICHTE',
      zh: '新故事',
      ko: '새 이야기');
  String get inventory => _t(
      tr: '// ENVANTER',
      en: '// INVENTORY',
      fr: '// INVENTAIRE',
      de: '// INVENTAR',
      zh: '// 背包',
      ko: '// 인벤토리');
  String get drop => _t(
      tr: 'BIRAK',
      en: 'DROP',
      fr: 'LÂCHER',
      de: 'ABLEGEN',
      zh: '丢弃',
      ko: '버리기');
  String get close => _t(
      tr: 'KAPAT',
      en: 'CLOSE',
      fr: 'FERMER',
      de: 'SCHLIESSEN',
      zh: '关闭',
      ko: '닫기');
  String get inventoryHint => _t(
      tr: 'Eşyaya dokun → detay | Bırak → sil',
      en: 'Tap item → details | Drop → remove',
      fr: 'Touchez un objet → détails | Lâcher → supprimer',
      de: 'Objekt antippen → Details | Ablegen → entfernen',
      zh: '点击物品 → 详情 | 丢弃 → 删除',
      ko: '아이템 터치 → 상세 | 버리기 → 제거');
  String get inventoryFullPrompt => _t(
      tr: 'ENVANTER DOLU\nHangisini bırakıyorsunuz?',
      en: 'INVENTORY FULL\nWhich one do you drop?',
      fr: 'INVENTAIRE PLEIN\nLequel lâchez-vous ?',
      de: 'INVENTAR VOLL\nWelches legst du ab?',
      zh: '背包已满\n你要丢弃哪一个？',
      ko: '인벤토리가 가득 찼습니다\n무엇을 버리시겠습니까?');
  String get rejectItem => _t(
      tr: 'ALMA',
      en: 'LEAVE IT',
      fr: 'LAISSER',
      de: 'LIEGENLASSEN',
      zh: '不要拿',
      ko: '줍지 않기');

  // --- Kadi Mode ---
  String get kadiThinking => _t(
      tr: 'KADI DÜŞÜNÜYOR...',
      en: 'THE KADI IS THINKING...',
      fr: 'LE KADI RÉFLÉCHIT...',
      de: 'DER KADI DENKT NACH...',
      zh: '卡迪正在思考...',
      ko: '카디가 생각 중입니다...');
  String get kadiCaseTopic => _t(
      tr: 'DAVA KONUSU',
      en: 'CASE TOPIC',
      fr: 'SUJET DE L’AFFAIRE',
      de: 'STREITTHEMA',
      zh: '案件主题',
      ko: '사건 주제');
  String get kadiRoundOneHint => _t(
      tr: 'Herkes önce kendi savunmasını, sonra karşı tarafa suçlamasını yazsın. Kadı ilk turdan sonra sorguya geçecek.',
      en: 'Each side should first write a defense, then an accusation. After the first round, the Kadi will begin questioning.',
      fr: 'Chaque camp écrit d’abord sa défense, puis son accusation. Après ce premier tour, le Kadi commencera l’interrogatoire.',
      de: 'Jede Seite schreibt zuerst ihre Verteidigung und dann ihre Anschuldigung. Danach beginnt der Kadi mit der Befragung.',
      zh: '每一方先写自己的辩护，再写对对方的指控。第一轮后卡迪会开始质询。',
      ko: '각자 먼저 자기 변론을 쓰고, 그다음 상대를 고발하세요. 1라운드 후 카디가 질문합니다.');
  String get kadiDefenseLabel => _t(
      tr: 'SAVUNMA',
      en: 'DEFENSE',
      fr: 'DÉFENSE',
      de: 'VERTEIDIGUNG',
      zh: '辩护',
      ko: '변론');
  String get kadiDefenseHint => _t(
      tr: 'Neden haklısın?',
      en: 'Why are you in the right?',
      fr: 'Pourquoi as-tu raison ?',
      de: 'Warum bist du im Recht?',
      zh: '你为什么有理？',
      ko: '왜 네가 옳은가요?');
  String get kadiAccusationLabel => _t(
      tr: 'SUÇLAMA',
      en: 'ACCUSATION',
      fr: 'ACCUSATION',
      de: 'BESCHULDIGUNG',
      zh: '指控',
      ko: '고발');
  String get kadiAccusationHint => _t(
      tr: 'Karşı taraf neyi batırdı?',
      en: 'What exactly did the other side mess up?',
      fr: 'Qu’est-ce que l’autre camp a raté exactement ?',
      de: 'Was hat die andere Seite genau vermasselt?',
      zh: '对方到底把什么搞砸了？',
      ko: '상대는 정확히 무엇을 망쳤나요?');
  String get kadiCallTheJudge => _t(
      tr: 'KADIYI ÇAĞIR',
      en: 'CALL THE KADI',
      fr: 'APPELER LE KADI',
      de: 'KADI RUFEN',
      zh: '召唤卡迪',
      ko: '카디 호출');
  String get kadiQuestionsStage => _t(
      tr: 'SORGULAMA',
      en: 'QUESTIONING',
      fr: 'INTERROGATOIRE',
      de: 'BEFRAGUNG',
      zh: '质询',
      ko: '신문');
  String get kadiOpeningComment => _t(
      tr: 'KADININ İLK YORUMU',
      en: 'THE KADI’S FIRST COMMENT',
      fr: 'PREMIER COMMENTAIRE DU KADI',
      de: 'ERSTE ANMERKUNG DES KADI',
      zh: '卡迪的第一点评',
      ko: '카디의 첫 코멘트');
  String get kadiAnswerHint => _t(
      tr: 'Kadıya son cevabını yaz...',
      en: 'Write your final answer to the Kadi...',
      fr: 'Écris ta réponse finale au Kadi...',
      de: 'Schreibe deine letzte Antwort an den Kadi...',
      zh: '写下你对卡迪的最终回答...',
      ko: '카디에게 마지막 답변을 적어주세요...');
  String get kadiGiveVerdict => _t(
      tr: 'HÜKMÜ AÇIKLA',
      en: 'DELIVER THE VERDICT',
      fr: 'RENDRE LE VERDICT',
      de: 'URTEIL VERKÜNDEN',
      zh: '宣布裁决',
      ko: '판결 내리기');
  String get kadiVerdictStage => _t(
      tr: 'HÜKÜM',
      en: 'VERDICT',
      fr: 'VERDICT',
      de: 'URTEIL',
      zh: '裁决',
      ko: '판결');
  String get kadiFinalDecree => _t(
      tr: 'SON HÜKÜM',
      en: 'FINAL DECREE',
      fr: 'DÉCRET FINAL',
      de: 'ENDGÜLTIGES URTEIL',
      zh: '最终判决',
      ko: '최종 판결');
  String get kadiWinner => _t(
      tr: 'HAKLI TARAF',
      en: 'WINNING SIDE',
      fr: 'PARTIE GAGNANTE',
      de: 'GEWINNENDE SEITE',
      zh: '胜方',
      ko: '이긴 쪽');
  String get kadiLoser => _t(
      tr: 'HAKSIZ TARAF',
      en: 'LOSING SIDE',
      fr: 'PARTIE PERDANTE',
      de: 'UNTERLEGENE SEITE',
      zh: '败方',
      ko: '진 쪽');
  String get kadiPunishmentLabel => _t(
      tr: 'CEZA',
      en: 'PUNISHMENT',
      fr: 'PUNITION',
      de: 'STRAFE',
      zh: '惩罚',
      ko: '벌칙');
  String get kadiNoWinner => _t(
      tr: 'Taraflar',
      en: 'The parties',
      fr: 'Les parties',
      de: 'Die Parteien',
      zh: '双方',
      ko: '양측');
  String get kadiNoLoser => _t(
      tr: 'Taraflar',
      en: 'The parties',
      fr: 'Les parties',
      de: 'Die Parteien',
      zh: '双方',
      ko: '양측');

  String _t({
    required String tr,
    required String en,
    required String fr,
    required String de,
    required String zh,
    required String ko,
  }) {
    switch (lang) {
      case AppLanguage.tr:
        return tr;
      case AppLanguage.en:
        return en;
      case AppLanguage.fr:
        return fr;
      case AppLanguage.de:
        return de;
      case AppLanguage.zh:
        return zh;
      case AppLanguage.ko:
        return ko;
    }
  }
}
