import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/game_controller.dart';
import '../../core/game_step.dart';
import '../../core/language_controller.dart';
import '../theme.dart';
import '../widgets/blame_widgets.dart';

class FinalScreen extends StatefulWidget {
  const FinalScreen({super.key});
  @override
  State<FinalScreen> createState() => _FinalScreenState();
}

class _FinalScreenState extends State<FinalScreen> {
  String? selectedSuspectId;

  void _showToast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg,
          style: const TextStyle(
              fontFamily: 'Courier New', color: BlameColors.cream)),
      backgroundColor: BlameColors.surface,
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(20),
      shape: const RoundedRectangleBorder(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final s = context.watch<LanguageController>().s;
    final screenWidth = MediaQuery.of(context).size.width;
    final culpritNameSize = screenWidth < 380 ? 30.0 : 40.0;
    final session = controller.session!;
    final suspects = session.accusiblePlayers;

    if (controller.step == GameStep.finalDecision) {
      selectedSuspectId ??= suspects.first.id;
      return Scaffold(
        backgroundColor: BlameColors.bg,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${s.step} 06 / 06',
                    style: const TextStyle(
                        color: BlameColors.muted,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 2)),
                const BlameProgressDots(total: 6, current: 5),
              ]),
              const SizedBox(height: 16),
              BlamePhaseBadge(label: s.result, stamp: s.finalDecision),
              const SizedBox(height: 16),
              BlameCard(
                stamp: s.lastDecision,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final player in suspects) ...[
                        GestureDetector(
                          onTap: () =>
                              setState(() => selectedSuspectId = player.id),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              color: selectedSuspectId == player.id
                                  ? BlameColors.redDeep
                                  : Colors.transparent,
                              border: Border.all(
                                  color: selectedSuspectId == player.id
                                      ? BlameColors.red
                                      : BlameColors.border,
                                  width:
                                      selectedSuspectId == player.id ? 2 : 1.5),
                            ),
                            child: Row(children: [
                              Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: BlameColors.red, width: 1.5)),
                                  child: selectedSuspectId == player.id
                                      ? Center(
                                          child: Container(
                                              width: 8,
                                              height: 8,
                                              decoration: const BoxDecoration(
                                                  color: BlameColors.red,
                                                  shape: BoxShape.circle)))
                                      : null),
                              const SizedBox(width: 12),
                              Text(player.name.toUpperCase(),
                                  style: const TextStyle(
                                      color: BlameColors.cream,
                                      fontFamily: 'Courier New',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1)),
                            ]),
                          ),
                        ),
                      ],
                    ]),
              ),
              const SizedBox(height: 16),
              BlameDivider(),
              const SizedBox(height: 16),
              BlamePrimaryButton(
                label: s.closeFile,
                onPressed: selectedSuspectId != null
                    ? () => controller.submitFinalDecision(selectedSuspectId!)
                    : null,
              ),
              const SizedBox(height: 8),
              Center(
                  child: Text('—— ${s.fileNo}: 001 ——',
                      style: const TextStyle(
                          color: BlameColors.mutedDeeper,
                          fontFamily: 'Courier New',
                          fontSize: 10,
                          letterSpacing: 2))),
            ],
          ),
        ),
      );
    }

    final culprit = session.culprit;
    final finalText = controller.finalRevealText ?? '';
    final aiTitles = controller.finalPlayerTitles;

    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            BlamePhaseBadge(label: s.result, stamp: s.solved),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.red, width: 2)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Center(child: BlameLogo(width: 220)),
                    ),

                    // Damga efekti
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Column(children: [
                        Text(s.realCulprit.toUpperCase(),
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
                              child: Text(culprit.name.toUpperCase(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: BlameColors.cream,
                                    fontFamily: 'Courier New',
                                    fontSize: culpritNameSize,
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
                                child: Text('SUÇLU — TESPİT EDİLDİ',
                                    style: TextStyle(
                                      color: BlameColors.red.withOpacity(0.6),
                                      fontFamily: 'Courier New',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 2,
                                    )),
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

                    if (finalText.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.aiLastNote,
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
                                            color: BlameColors.red, width: 2))),
                                child: Text(finalText,
                                    style: const TextStyle(
                                        color: BlameColors.cream,
                                        fontFamily: 'Courier New',
                                        fontSize: 12,
                                        height: 1.6,
                                        fontStyle: FontStyle.italic)),
                              ),
                            ]),
                      ),

                    const SizedBox(height: 14),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: BlameDivider()),
                    const SizedBox(height: 12),

                    // Unvanlar — AI'dan geliyor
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
                            for (final player in session.players) ...[
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(player.name,
                                          style: const TextStyle(
                                              color: BlameColors.cream,
                                              fontFamily: 'Courier New',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700)),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: Text(
                                          _titleFor(player.name, aiTitles,
                                              player.isCulprit, s),
                                          textAlign: TextAlign.right,
                                          style: TextStyle(
                                            color: player.isCulprit
                                                ? BlameColors.red
                                                : BlameColors.gold,
                                            fontFamily: 'Courier New',
                                            fontSize: 10,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ]),
                              ),
                              if (player != session.players.last)
                                BlameDivider(),
                            ],
                          ]),
                    ),

                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: const BoxDecoration(
                          border: Border(
                              top: BorderSide(color: BlameColors.surface2))),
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
                          ]),
                    ),
                  ]),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () {
                final shareText =
                    '${s.appTitle} — ${s.realCulprit}: ${culprit.name.toUpperCase()}\n${s.shareHashtag} ${s.shareWebsite}';
                Clipboard.setData(ClipboardData(text: shareText));
                _showToast(s.copied);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: const BoxDecoration(
                    color: BlameColors.red,
                    border: Border(
                        bottom:
                            BorderSide(color: BlameColors.redDark, width: 5))),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.ios_share,
                      color: BlameColors.cream, size: 16),
                  const SizedBox(width: 10),
                  Text(s.share,
                      style: const TextStyle(
                          color: BlameColors.cream,
                          fontFamily: 'Courier New',
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3)),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                  child: _SocialBtn(
                      color: BlameColors.instagram,
                      icon: Icons.camera_alt_outlined,
                      onTap: () {
                        Clipboard.setData(const ClipboardData(text: '#BLAME'));
                        _showToast('Instagram');
                      })),
              const SizedBox(width: 8),
              Expanded(
                  child: _SocialBtn(
                      color: BlameColors.twitter,
                      icon: Icons.alternate_email,
                      onTap: () {
                        Clipboard.setData(const ClipboardData(text: '#BLAME'));
                        _showToast('X / Twitter');
                      })),
              const SizedBox(width: 8),
              Expanded(
                  child: _SocialBtn(
                      color: BlameColors.whatsapp,
                      icon: Icons.message_outlined,
                      onTap: () {
                        Clipboard.setData(const ClipboardData(text: '#BLAME'));
                        _showToast('WhatsApp');
                      })),
            ]),
            const SizedBox(height: 16),
            BlameDivider(),
            const SizedBox(height: 16),
            BlamePrimaryButton(label: s.newGame, onPressed: controller.reset),
            const SizedBox(height: 8),
            BlameSecondaryButton(
                label: s.mainMenu, onPressed: controller.reset),
            const SizedBox(height: 12),
            Center(
                child: Text('${s.version} — ${s.secretDoc}',
                    style: const TextStyle(
                        color: BlameColors.mutedDeeper,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 2))),
          ],
        ),
      ),
    );
  }

  String _titleFor(
      String playerName, List aiTitles, bool isCulprit, dynamic s) {
    // AI'dan gelen unvanı bul
    for (final t in aiTitles) {
      if (t.player.toLowerCase() == playerName.toLowerCase()) {
        return t.title;
      }
    }
    // AI unvanı yoksa fallback
    return isCulprit ? s.roleCulprit : s.roleInnocent;
  }
}

class _SocialBtn extends StatelessWidget {
  const _SocialBtn(
      {required this.color, required this.icon, required this.onTap});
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
            color: BlameColors.surface,
            border: Border.all(color: color, width: 1.5)),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}
