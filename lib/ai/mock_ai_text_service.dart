import 'ai_models.dart';
import 'ai_text_service.dart';
import '../core/l10n.dart';
import '../core/models.dart';

class MockAiTextService implements AiTextService {
  MockAiTextService({
    AppLanguage Function()? languageProvider,
  }) : _languageProvider = languageProvider ?? (() => AppLanguage.tr);

  final AppLanguage Function() _languageProvider;

  @override
  AppLanguage get language => _languageProvider();

  @override
  Future<AiPhaseResponse> buildPhaseStory(GameSession session) async {
    final phase = session.currentPhase.phaseNumber;
    final suspects = session.accusiblePlayers;
    final target = suspects[(phase - 1) % suspects.length].name;
    final judgeLine = session.judgeName.isEmpty ? '' : '${session.judgeName} hakim olarak masada; ona bulaşmak yok.';
    final seed = _seedFor(session);
    final inputLine = session.currentPhase.inputs.isEmpty
        ? ''
        : ' ${_nameOf(session, session.currentPhase.inputs.first.accusedPlayerId)} için "${session.currentPhase.inputs.first.reason}" denmiş; masa bu cümleyi kemiriyor.';

    final intro = phase == 1
        ? '$seed dosyası açıldı. Ortada büyük suç değil, küçük rezillik var; ama bu masada küçük rezillik bile anayasa meselesi.$inputLine'
        : '$seed hâlâ kapanmadı. Önceki turdaki laflar masanın üstünde kaldı ve kimse o lafları toplamaya gönüllü görünmüyor.$inputLine';

    return AiPhaseResponse(
      phaseIntro: intro,
      targetedPlayer: target,
      suspicionShift: '$target şu an gereksiz rahat duruyor; bu rahatlık ya masumiyet ya da ucuz bir tiyatro.',
      newStoryDetail: 'Yeni detay basit: konu aynı konu, herkesin tepkisi biraz daha yamuldu.',
      judgeLine: judgeLine,
      roastLines: ['Bu masada en güçlü delil, herkesin “ben değilim” derken fazla hevesli olması.'],
      memoryUpdate: StoryMemory(
        phaseSummary: '$seed üstünden tartışma büyüdü.',
        strongestSuspect: target,
        funniestReaction: '$target gereksiz rahat göründü.',
        biggestContradiction: 'Herkes emin konuştu ama nedenler hâlâ pamuk ipliği.',
        newlyAddedStoryDetail: 'Tepkiler konudan daha şüpheli hale geldi.',
        tensionLevel: phase.clamp(1, 5),
      ),
    );
  }

  @override
  Future<AiPhaseResponse> buildPhaseAnalysis(GameSession session) async {
    final inputs = session.currentPhase.inputs;
    final target = inputs.isEmpty
        ? session.accusiblePlayers.first.name
        : _nameOf(session, inputs.first.accusedPlayerId);
    final accuserLine = inputs.isEmpty
        ? 'Kimse doğru düzgün gerekçe yazmadı; bu da başlı başına bir toplu kaçış.'
        : '${_nameOf(session, inputs.first.playerId)}, "$target" diye bastı ve gerekçe olarak "${inputs.first.reason}" yazdı.';

    return AiPhaseResponse(
      phaseIntro: accuserLine,
      targetedPlayer: target,
      suspicionShift: '$target üzerine biraz fazla ışık düşüyor; suçlu da olabilir, sadece masanın kolay lokması da.',
      newStoryDetail: 'Hikaye aynı yerde kalıyor; komedi artık objede değil, insanların bahane kalitesinde.',
      judgeLine: session.judgeName.isEmpty ? '' : '${session.judgeName} hakim olarak doğru yerden soruyu sıkıştırabilir.',
      roastLines: ['Bazı gerekçeler o kadar zayıf ki, ayakta durması için sandalye lazım.'],
      memoryUpdate: StoryMemory(
        phaseSummary: 'Suçlamalar $target etrafında toplandı.',
        strongestSuspect: target,
        funniestReaction: inputs.isEmpty ? 'Toplu suskunluk.' : inputs.first.reason,
        biggestContradiction: 'Herkes emin, kimse sağlam değil.',
        newlyAddedStoryDetail: 'Sosyal baskı $target üstüne kaydı.',
        tensionLevel: (session.currentPhase.phaseNumber + 1).clamp(1, 5),
      ),
    );
  }

  @override
  Future<AiFinalResponse> buildFinalReveal(GameSession session) async {
    final accused = session.players.firstWhere(
      (player) => player.id == session.finalDecision?.accusedPlayerId,
      orElse: () => session.accusiblePlayers.first,
    );
    final groupWon = session.mode.didGroupWin(accused: accused, culprit: session.culprit);

    return AiFinalResponse(
      finalStory: 'Dosya boyunca ${session.storyMemory.take(2).map((memory) => memory.phaseSummary).join(' ')}',
      guiltyReveal: 'Gerçek suçlu: ${session.culprit.name}. ${groupWon ? 'Masa doğru kişiyi yakaladı.' : 'Masa yanlış kişiye çöktü, suçlu da içeride kıs kıs güldü.'}',
      playerTitles: [
        for (final player in session.players)
          PlayerTitle(
            player: player.name,
            title: player.canBeAccused ? 'Bahane Ekonomisi Bakanı' : 'Masayı Toparlamaya Çalışan Hakim',
          ),
      ],
      closingRoast: 'Bu masada adalet değil, özgüven yargılandı.',
    );
  }

  String _seedFor(GameSession session) {
    final existing = session.phaseRecords.first.aiStory;
    if (existing.isNotEmpty) return 'Aynı küçük rezillik';
    return 'Kayıp kumanda';
  }

  String _nameOf(GameSession session, String playerId) {
    return session.players.firstWhere((player) => player.id == playerId).name;
  }

  @override
  Future<String> rawRequest({
    required String type,
    required String systemPrompt,
    required String prompt,
  }) async {
    return '';
  }
}
