import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/game_controller.dart';
import '../../core/game_step.dart';
import '../../core/language_controller.dart';
import '../theme.dart';
import '../widgets/blame_widgets.dart';

class RoleRevealScreen extends StatelessWidget {
  const RoleRevealScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final s = context.watch<LanguageController>().s;
    final player = controller.players[controller.roleRevealIndex];
    final isPrivate = controller.step == GameStep.roleRevealPrivate;
    final total = controller.players.length;
    final current = controller.roleRevealIndex;
    final screenWidth = MediaQuery.of(context).size.width;
    final handoffNameSize = screenWidth < 380 ? 32.0 : 42.0;
    final roleTitleSize = screenWidth < 380 ? 22.0 : 26.0;

    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${s.step} ${current + 1} / $total',
                    style: const TextStyle(
                        color: BlameColors.muted,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 2)),
                BlameProgressDots(total: total, current: current),
              ]),
              const SizedBox(height: 20),
              if (!isPrivate) ...[
                // Handoff screen — sayfaya yayılmış
                Expanded(
                  child: BlameCard(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: BlameColors.border, width: 1.5)),
                            child: const Icon(Icons.phone_android,
                                color: BlameColors.muted, size: 36),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(s.givePhone.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: BlameColors.muted,
                                fontFamily: 'Courier New',
                                fontSize: 11,
                                letterSpacing: 3)),
                        const SizedBox(height: 12),
                        Text(player.name.toUpperCase(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: BlameColors.cream,
                                fontFamily: 'Courier New',
                                fontSize: handoffNameSize,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 3)),
                        const SizedBox(height: 16),
                        BlameDivider(),
                        const SizedBox(height: 16),
                        Text('${s.othersLookAway}\n${s.shouldRead}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: BlameColors.mutedDark,
                                fontFamily: 'Courier New',
                                fontSize: 13,
                                height: 1.7)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                BlamePrimaryButton(
                    label: s.seeRole, onPressed: controller.revealCurrentRole),
                const SizedBox(height: 8),
                Center(
                    child: Text('${current + 1} / $total ${s.playerOf}',
                        style: const TextStyle(
                            color: BlameColors.mutedDeeper,
                            fontFamily: 'Courier New',
                            fontSize: 10,
                            letterSpacing: 1))),
              ] else ...[
                // Role reveal screen
                Expanded(
                  child: SingleChildScrollView(
                    child: BlameCard(
                      borderColor: BlameColors.red,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(s.secretRole,
                                      style: const TextStyle(
                                          color: BlameColors.muted,
                                          fontFamily: 'Courier New',
                                          fontSize: 10,
                                          letterSpacing: 3)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                        color: BlameColors.redDeep,
                                        border:
                                            Border.all(color: BlameColors.red)),
                                    child: Text(player.name.toUpperCase(),
                                        style: const TextStyle(
                                            color: BlameColors.cream,
                                            fontFamily: 'Courier New',
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1)),
                                  ),
                                ]),
                            const SizedBox(height: 20),
                            Center(
                                child: Column(children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                    color: BlameColors.redDeep,
                                    border: Border.all(
                                        color: BlameColors.red, width: 2)),
                                child: Icon(_roleIcon(player.role?.id ?? ''),
                                    color: BlameColors.red, size: 36),
                              ),
                              const SizedBox(height: 12),
                              Text(_roleTitle(player.role?.id ?? '', context),
                                  style: TextStyle(
                                      color: BlameColors.red,
                                      fontFamily: 'Courier New',
                                      fontSize: roleTitleSize,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 3)),
                              const SizedBox(height: 4),
                              Text(s.secretIdentity,
                                  style: const TextStyle(
                                      color: BlameColors.mutedDark,
                                      fontFamily: 'Courier New',
                                      fontSize: 10,
                                      letterSpacing: 2)),
                            ])),
                            const SizedBox(height: 20),
                            BlameDivider(),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                  color: BlameColors.bg,
                                  border:
                                      Border.all(color: BlameColors.border)),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(s.yourMission,
                                        style: const TextStyle(
                                            color: BlameColors.mutedDark,
                                            fontFamily: 'Courier New',
                                            fontSize: 9,
                                            letterSpacing: 2)),
                                    const SizedBox(height: 10),
                                    Text(
                                        _roleInstruction(
                                            player.role?.id ?? '', context),
                                        style: const TextStyle(
                                            color: BlameColors.cream,
                                            fontFamily: 'Courier New',
                                            fontSize: 14,
                                            height: 1.7)),
                                  ]),
                            ),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Transform.rotate(
                                angle: -0.14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 3),
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: BlameColors.red, width: 1.5)),
                                  child: Text(s.secret,
                                      style: const TextStyle(
                                          color: BlameColors.red,
                                          fontFamily: 'Courier New',
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 3)),
                                ),
                              ),
                            ),
                          ]),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                BlamePrimaryButton(
                    label: s.seenRole, onPressed: controller.confirmRoleSeen),
                const SizedBox(height: 8),
                Center(
                    child: Text('${current + 1} / $total ${s.playerOf}',
                        style: const TextStyle(
                            color: BlameColors.mutedDeeper,
                            fontFamily: 'Courier New',
                            fontSize: 10,
                            letterSpacing: 1))),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _roleIcon(String id) {
    if (id.contains('culprit')) return Icons.person;
    if (id.contains('judge') || id.contains('authority')) return Icons.gavel;
    return Icons.shield_outlined;
  }

  String _roleTitle(String id, BuildContext context) {
    final s = context.read<LanguageController>().s;
    if (id.contains('culprit')) return s.roleCulprit;
    if (id.contains('judge') || id.contains('authority')) return s.roleJudge;
    return s.roleInnocent;
  }

  String _roleInstruction(String id, BuildContext context) {
    final s = context.read<LanguageController>().s;
    if (id.contains('culprit')) return s.culpritInstruction;
    if (id.contains('judge') || id.contains('authority'))
      return s.judgeInstruction;
    return s.innocentInstruction;
  }
}
