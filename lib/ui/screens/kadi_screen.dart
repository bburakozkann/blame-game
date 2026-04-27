import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/game_step.dart';
import '../../core/language_controller.dart';
import '../../kadi/kadi_game_controller.dart';
import '../theme.dart';
import '../widgets/blame_widgets.dart';

class KadiScreen extends StatelessWidget {
  const KadiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<KadiGameController>();
    return switch (ctrl.step) {
      GameStep.kadiRoundOne => const _RoundOneView(),
      GameStep.kadiQuestions =>
        ctrl.loading ? const _KadiLoading() : const _QuestionsView(),
      GameStep.kadiVerdict =>
        ctrl.loading ? const _KadiLoading() : const _VerdictView(),
      _ => const SizedBox.shrink(),
    };
  }
}

class _KadiLoading extends StatelessWidget {
  const _KadiLoading();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: Center(child: BlameLogoLoader(label: s.kadiThinking)),
    );
  }
}

class _RoundOneView extends StatefulWidget {
  const _RoundOneView();

  @override
  State<_RoundOneView> createState() => _RoundOneViewState();
}

class _RoundOneViewState extends State<_RoundOneView> {
  final Map<String, TextEditingController> _defenseControllers = {};
  final Map<String, TextEditingController> _accusationControllers = {};

  @override
  void dispose() {
    for (final controller in _defenseControllers.values) {
      controller.dispose();
    }
    for (final controller in _accusationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _defenseFor(KadiEntry entry) {
    return _defenseControllers.putIfAbsent(
      entry.playerName,
      () => TextEditingController(text: entry.defense),
    );
  }

  TextEditingController _accusationFor(KadiEntry entry) {
    return _accusationControllers.putIfAbsent(
      entry.playerName,
      () => TextEditingController(text: entry.accusation),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    final ctrl = context.watch<KadiGameController>();
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text(
              s.modeKadi,
              style: const TextStyle(
                color: BlameColors.muted,
                fontFamily: 'Courier New',
                fontSize: 10,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 12),
            BlameCard(
              stamp: s.kadiCaseTopic,
              showTape: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctrl.topic,
                    style: const TextStyle(
                      color: BlameColors.cream,
                      fontFamily: 'Courier New',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.kadiRoundOneHint,
                    style: const TextStyle(
                      color: BlameColors.muted,
                      fontFamily: 'Courier New',
                      fontSize: 12,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final entry in ctrl.entries) ...[
              BlameCard(
                stamp: entry.playerName.toUpperCase(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.kadiDefenseLabel,
                      style: const TextStyle(
                        color: BlameColors.mutedDark,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _defenseFor(entry),
                      maxLines: 3,
                      onChanged: (value) => ctrl.updateRoundOne(
                        playerName: entry.playerName,
                        defense: value,
                      ),
                      style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(hintText: s.kadiDefenseHint),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.kadiAccusationLabel,
                      style: const TextStyle(
                        color: BlameColors.mutedDark,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _accusationFor(entry),
                      maxLines: 3,
                      onChanged: (value) => ctrl.updateRoundOne(
                        playerName: entry.playerName,
                        accusation: value,
                      ),
                      style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13,
                      ),
                      decoration:
                          InputDecoration(hintText: s.kadiAccusationHint),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            BlamePrimaryButton(
              label: s.kadiCallTheJudge,
              onPressed: ctrl.canSubmitRoundOne ? ctrl.submitRoundOne : null,
            ),
            const SizedBox(height: 8),
            BlameSecondaryButton(
              label: s.backToMainMenu,
              onPressed: () => context.read<KadiGameController>().reset(),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionsView extends StatefulWidget {
  const _QuestionsView();

  @override
  State<_QuestionsView> createState() => _QuestionsViewState();
}

class _QuestionsViewState extends State<_QuestionsView> {
  final Map<String, TextEditingController> _answerControllers = {};

  @override
  void dispose() {
    for (final controller in _answerControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _answerFor(KadiEntry entry) {
    return _answerControllers.putIfAbsent(
      entry.playerName,
      () => TextEditingController(text: entry.finalAnswer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    final ctrl = context.watch<KadiGameController>();
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            BlamePhaseBadge(label: s.modeKadi, stamp: s.kadiQuestionsStage),
            const SizedBox(height: 16),
            BlameCard(
              stamp: s.kadiOpeningComment,
              child: TypewriterText(
                ctrl.openingComment,
                style: const TextStyle(
                  color: BlameColors.cream,
                  fontFamily: 'Courier New',
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: 16),
            for (final entry in ctrl.entries) ...[
              BlameCard(
                stamp: entry.playerName.toUpperCase(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.question,
                      style: const TextStyle(
                        color: BlameColors.gold,
                        fontFamily: 'Courier New',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _answerFor(entry),
                      maxLines: 3,
                      onChanged: (value) => ctrl.updateFinalAnswer(
                        playerName: entry.playerName,
                        answer: value,
                      ),
                      style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(hintText: s.kadiAnswerHint),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            BlamePrimaryButton(
              label: s.kadiGiveVerdict,
              onPressed: ctrl.canSubmitAnswers ? ctrl.submitFinalAnswers : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _VerdictView extends StatelessWidget {
  const _VerdictView();

  void _copyShareText(BuildContext context, String text, String toast) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          toast,
          style: const TextStyle(
            fontFamily: 'Courier New',
            color: BlameColors.cream,
          ),
        ),
        backgroundColor: BlameColors.surface,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    final ctrl = context.watch<KadiGameController>();
    final shareText = ctrl.buildShareText(s);
    final winner = ctrl.winnerName.isEmpty ? s.kadiNoWinner : ctrl.winnerName;
    final loser = ctrl.loserName.isEmpty ? s.kadiNoLoser : ctrl.loserName;
    final screenWidth = MediaQuery.of(context).size.width;
    final headlineNameSize = screenWidth < 380 ? 28.0 : 34.0;
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            BlamePhaseBadge(label: s.modeKadi, stamp: s.kadiVerdictStage),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: BlameColors.surface,
                border: Border.all(color: BlameColors.red, width: 2),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Center(child: BlameLogo(width: 220)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Column(children: [
                        Text(s.kadiLoser.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: BlameColors.muted,
                                fontFamily: 'Courier New',
                                fontSize: 10,
                                letterSpacing: 3)),
                        const SizedBox(height: 10),
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 18, horizontal: 16),
                              decoration: BoxDecoration(
                                color: BlameColors.redDeep,
                                border: Border.all(
                                    color: BlameColors.red, width: 2.5),
                              ),
                              child: Text(loser.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: BlameColors.cream,
                                    fontFamily: 'Courier New',
                                    fontSize: headlineNameSize,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4,
                                  )),
                            ),
                            Transform.rotate(
                              angle: -0.18,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: BlameColors.red, width: 2.5),
                                ),
                                child: Text(
                                  '${s.kadiVerdictStage.toUpperCase()} — ${s.kadiFinalDecree.toUpperCase()}',
                                  style: TextStyle(
                                    color: BlameColors.red.withOpacity(0.6),
                                    fontFamily: 'Courier New',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: BlameDivider()),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.kadiOpeningComment,
                                style: const TextStyle(
                                    color: BlameColors.mutedDark,
                                    fontFamily: 'Courier New',
                                    fontSize: 9,
                                    letterSpacing: 2)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: BlameColors.bg,
                                border: const Border(
                                  left: BorderSide(
                                      color: BlameColors.red, width: 2),
                                ),
                              ),
                              child: TypewriterText(
                                ctrl.verdict,
                                style: const TextStyle(
                                  color: BlameColors.cream,
                                  fontFamily: 'Courier New',
                                  fontSize: 12,
                                  height: 1.7,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ]),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: BlameDivider()),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.titles,
                                style: const TextStyle(
                                    color: BlameColors.mutedDark,
                                    fontFamily: 'Courier New',
                                    fontSize: 9,
                                    letterSpacing: 2)),
                            const SizedBox(height: 8),
                            _SummaryLine(
                                name: s.kadiLoser,
                                value: loser,
                                valueColor: BlameColors.red),
                            BlameDivider(),
                            _SummaryLine(
                                name: s.kadiWinner,
                                value: winner,
                                valueColor: BlameColors.gold),
                            BlameDivider(),
                            _SummaryLine(
                              name: s.kadiPunishmentLabel,
                              value: ctrl.punishment,
                              valueColor: BlameColors.cream,
                            ),
                          ]),
                    ),
                    if (ctrl.closingLine.trim().isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          ctrl.closingLine,
                          style: const TextStyle(
                            color: BlameColors.gold,
                            fontFamily: 'Courier New',
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: const BoxDecoration(
                        border: Border(
                            top: BorderSide(color: BlameColors.surface2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(s.shareWebsite,
                              style: const TextStyle(
                                  color: BlameColors.mutedDark,
                                  fontFamily: 'Courier New',
                                  fontSize: 10)),
                          Text(s.shareHashtag,
                              style: const TextStyle(
                                  color: BlameColors.mutedDark,
                                  fontFamily: 'Courier New',
                                  fontSize: 10)),
                        ],
                      ),
                    ),
                  ]),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _copyShareText(context, shareText, s.copied),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: const BoxDecoration(
                  color: BlameColors.red,
                  border: Border(
                      bottom: BorderSide(color: BlameColors.redDark, width: 5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.ios_share,
                        color: BlameColors.cream, size: 16),
                    const SizedBox(width: 10),
                    Text(
                      s.share,
                      style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _SocialBtn(
                      color: BlameColors.instagram,
                      icon: Icons.camera_alt_outlined,
                      onTap: () =>
                          _copyShareText(context, shareText, 'Instagram'))),
              const SizedBox(width: 8),
              Expanded(
                  child: _SocialBtn(
                      color: BlameColors.twitter,
                      icon: Icons.alternate_email,
                      onTap: () =>
                          _copyShareText(context, shareText, 'X / Twitter'))),
              const SizedBox(width: 8),
              Expanded(
                  child: _SocialBtn(
                      color: BlameColors.whatsapp,
                      icon: Icons.message_outlined,
                      onTap: () =>
                          _copyShareText(context, shareText, 'WhatsApp'))),
            ]),
            const SizedBox(height: 16),
            BlameDivider(),
            const SizedBox(height: 12),
            BlamePrimaryButton(
              label: s.newGame,
              onPressed: () => context.read<KadiGameController>().reset(),
            ),
            const SizedBox(height: 8),
            BlameSecondaryButton(
              label: s.mainMenu,
              onPressed: () => context.read<KadiGameController>().reset(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
    required this.name,
    required this.value,
    required this.valueColor,
  });

  final String name;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name,
              style: const TextStyle(
                color: BlameColors.cream,
                fontFamily: 'Courier New',
                fontSize: 12,
                fontWeight: FontWeight.w700,
              )),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor,
                fontFamily: 'Courier New',
                fontSize: 10,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialBtn extends StatelessWidget {
  const _SocialBtn({
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color,
          border: Border(
              bottom: BorderSide(color: color.withOpacity(0.65), width: 4)),
        ),
        child: Icon(icon, color: BlameColors.cream, size: 18),
      ),
    );
  }
}
