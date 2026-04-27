import '../core/models.dart';

enum FinalDecisionType { judgeVerdict, majorityVote }

abstract class GameMode {
  const GameMode({
    required this.id,
    required this.title,
    required this.description,
    required this.finalDecisionType,
    required this.aiChaosLevel,
  });

  final String id;
  final String title;
  final String description;
  final FinalDecisionType finalDecisionType;
  final int aiChaosLevel;

  List<RoleDefinition> assignRoles(List<String> playerIds);
  String phaseInstruction(int phaseNumber);
  bool didGroupWin({required Player accused, required Player culprit});
}

class JudgeMode extends GameMode {
  const JudgeMode()
      : super(
          id: 'judge',
          title: 'Suçlu Kim?',
          description: 'Bir hakim, bir suclu, bolca gereksiz ozguven.',
          finalDecisionType: FinalDecisionType.judgeVerdict,
          aiChaosLevel: 3,
        );

  @override
  List<RoleDefinition> assignRoles(List<String> playerIds) {
    return [
      const RoleDefinition(
        id: 'judge',
        title: 'Hakim',
        publicHint: 'Kendini aciklayabilirsin.',
        secretInstruction: 'Son kararda masayi toparla veya daha beter dagit.',
        isAuthority: true,
      ),
      const RoleDefinition(
        id: 'culprit',
        title: 'Suclu',
        publicHint: 'Kimseye soyleme.',
        secretInstruction: 'Rahat gorun, baskasini akla yatkin sekilde batir.',
        isCulprit: true,
      ),
      ...List.generate(
        playerIds.length - 2,
        (_) => const RoleDefinition(
          id: 'innocent',
          title: 'Sucsuz',
          publicHint: 'Ben sucsuzum diyebilirsin, ama kim inanir bilinmez.',
          secretInstruction: 'Sucluyu bul veya kendini cok masum goster.',
        ),
      ),
    ];
  }

  @override
  String phaseInstruction(int phaseNumber) {
    return 'Hakimin otoritesini sarsmadan herkesi supheli gosteren yeni bir detay ekle.';
  }

  @override
  bool didGroupWin({required Player accused, required Player culprit}) {
    return accused.id == culprit.id;
  }
}

class DetectiveMode extends GameMode {
  const DetectiveMode()
      : super(
          id: 'detective',
          title: 'Hikaye Modu',
          description: 'Yapay zeka anlatıyor, siz yaşıyorsunuz. Tek kişiyle de oynanır.',
          finalDecisionType: FinalDecisionType.majorityVote,
          aiChaosLevel: 2,
        );

  @override
  List<RoleDefinition> assignRoles(List<String> playerIds) {
    return List.generate(
      playerIds.length,
      (_) => const RoleDefinition(
        id: 'adventurer',
        title: 'Maceracı',
        publicHint: 'Hikaye seni bekliyor.',
        secretInstruction: 'Karakterine sadık kal.',
      ),
    );
  }

  @override
  String phaseInstruction(int phaseNumber) => '';

  @override
  bool didGroupWin({required Player accused, required Player culprit}) => true;
}

class ChaosMode extends GameMode {
  const ChaosMode()
      : super(
          id: 'kadi',
          title: 'Kadı Modu',
          description: 'İki taraf, bir kadı, bir komik karar. Gerçek kavgalar için.',
          finalDecisionType: FinalDecisionType.majorityVote,
          aiChaosLevel: 5,
        );

  @override
  List<RoleDefinition> assignRoles(List<String> playerIds) {
    return List.generate(
      playerIds.length,
      (_) => const RoleDefinition(
        id: 'party',
        title: 'Taraf',
        publicHint: 'Savunmanı hazırla.',
        secretInstruction: 'Haklı olduğunu kanıtla.',
      ),
    );
  }

  @override
  String phaseInstruction(int phaseNumber) => '';

  @override
  bool didGroupWin({required Player accused, required Player culprit}) => true;
}

const availableModes = <GameMode>[
  JudgeMode(),
  DetectiveMode(),
  ChaosMode(),
];