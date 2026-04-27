import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/game_controller.dart';
import '../../core/game_step.dart';
import '../../core/language_controller.dart';
import '../../core/models.dart';
import '../theme.dart';
import '../widgets/blame_widgets.dart';

class GameplayScreen extends StatelessWidget {
  const GameplayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final s = context.watch<LanguageController>().s;
    final phase = controller.currentPhase!;

    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: switch (controller.step) {
          GameStep.phaseStory =>
            _PhaseStory(controller: controller, phase: phase, s: s),
          GameStep.discussion => _Discussion(controller: controller, s: s),
          GameStep.writtenInput => _WrittenInput(controller: controller, s: s),
          GameStep.aiAnalysis =>
            _AiAnalysis(controller: controller, phase: phase, s: s),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

// ─── Phase Story ─────────────────────────────────────────────────────────────
class _PhaseStory extends StatelessWidget {
  const _PhaseStory(
      {required this.controller, required this.phase, required this.s});
  final GameController controller;
  final PhaseRecord phase;
  final dynamic s;

  @override
  Widget build(BuildContext context) {
    final loaded = phase.aiStory.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${s.step} 02 / 06',
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10,
                  letterSpacing: 2)),
          const BlameProgressDots(total: 6, current: 1),
        ]),
        const SizedBox(height: 16),
        BlamePhaseBadge(
            label: '${s.phase} ${phase.phaseNumber} / 4', stamp: s.evidence),
        const SizedBox(height: 16),
        // Kart — overflow düzeltmesi için Expanded + ClipRect + ScrollView
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: BlameColors.surface,
              border: Border.all(color: BlameColors.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: const BoxDecoration(
                    border: Border(
                        bottom:
                            BorderSide(color: BlameColors.border, width: 1.5)),
                  ),
                  child: Row(children: [
                    const Text('——',
                        style: TextStyle(
                            color: BlameColors.mutedDeeper,
                            fontFamily: 'Courier New',
                            fontSize: 11,
                            letterSpacing: -2)),
                    const SizedBox(width: 8),
                    Text(s.caseFile,
                        style: const TextStyle(
                            color: BlameColors.muted,
                            fontFamily: 'Courier New',
                            fontSize: 10,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w700)),
                  ]),
                ),
                Expanded(
                  child: loaded
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TypewriterText(
                                  phase.aiStory,
                                  style: const TextStyle(
                                    color: BlameColors.cream,
                                    fontFamily: 'Courier New',
                                    fontSize: 14,
                                    height: 1.8,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const _BlinkingCursor(),
                              ]),
                        )
                      : Center(child: BlameLogoLoader(label: s.preparing)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        BlamePrimaryButton(
            label: s.startDiscussion,
            onPressed: loaded ? controller.startDiscussion : null),
        const SizedBox(height: 8),
        Center(
            child: Text('—— ${s.fileNo}: 001 ——',
                style: const TextStyle(
                    color: BlameColors.mutedDeeper,
                    fontFamily: 'Courier New',
                    fontSize: 10,
                    letterSpacing: 2))),
      ]),
    );
  }
}

// ─── Discussion ──────────────────────────────────────────────────────────────
class _Discussion extends StatelessWidget {
  const _Discussion({required this.controller, required this.s});
  final GameController controller;
  final dynamic s;

  @override
  Widget build(BuildContext context) {
    final mins = (controller.remainingDiscussionSeconds ~/ 60)
        .toString()
        .padLeft(2, '0');
    final secs =
        (controller.remainingDiscussionSeconds % 60).toString().padLeft(2, '0');
    final urgent = controller.remainingDiscussionSeconds <= 30;
    final total = 180.0;
    final progress = controller.remainingDiscussionSeconds / total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${s.step} 03 / 06',
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10,
                  letterSpacing: 2)),
          const BlameProgressDots(total: 6, current: 2),
        ]),
        const SizedBox(height: 16),
        BlamePhaseBadge(label: '${s.phase} / 4', stamp: s.discussion),
        const SizedBox(height: 16),
        BlameCard(
            child: Column(children: [
          BlameLabel(s.timeLeft),
          const SizedBox(height: 12),
          Text('$mins:$secs',
              style: TextStyle(
                  color: urgent ? BlameColors.red : BlameColors.cream,
                  fontFamily: 'Courier New',
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4)),
          const SizedBox(height: 4),
          Text(controller.discussionComplete ? s.timeUp : s.discussionOngoing,
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10,
                  letterSpacing: 2)),
          const SizedBox(height: 12),
          ClipRect(
              child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: BlameColors.surface2,
                  color: BlameColors.red,
                  minHeight: 4)),
        ])),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: BlameColors.surface,
              border: Border.all(color: BlameColors.border, width: 1.5)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.aiNote,
                style: const TextStyle(
                    color: BlameColors.mutedDark,
                    fontFamily: 'Courier New',
                    fontSize: 9,
                    letterSpacing: 2)),
            const SizedBox(height: 8),
            Text(s.aiSilent,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 13,
                    height: 1.6)),
          ]),
        ),
        const Spacer(),
        BlamePrimaryButton(
            label: s.goToStatements,
            onPressed: controller.discussionComplete
                ? controller.startWrittenInput
                : null),
        const SizedBox(height: 8),
        BlameSecondaryButton(
            label: s.skipTime, onPressed: controller.skipDiscussionForMvp),
      ]),
    );
  }
}

// ─── Written Input ───────────────────────────────────────────────────────────
class _WrittenInput extends StatefulWidget {
  const _WrittenInput({required this.controller, required this.s});
  final GameController controller;
  final dynamic s;
  @override
  State<_WrittenInput> createState() => _WrittenInputState();
}

class _WrittenInputState extends State<_WrittenInput> {
  final reasons = <String, TextEditingController>{};
  final defenses = <String, TextEditingController>{};
  final accused = <String, String>{};
  late List inputPlayers;
  late List suspects;
  int currentIdx = 0;
  int completed = 0;

  @override
  void initState() {
    super.initState();
    suspects = widget.controller.session?.accusiblePlayers ??
        widget.controller.players;
    inputPlayers =
        widget.controller.players.where((p) => p.canBeAccused).toList();
    for (final player in inputPlayers) {
      reasons[player.id] = TextEditingController();
      defenses[player.id] = TextEditingController();
      accused[player.id] = suspects.first.id;
    }
  }

  @override
  void dispose() {
    for (final c in [...reasons.values, ...defenses.values]) c.dispose();
    super.dispose();
  }

  void saveAndNext() {
    final inputs = <PlayerInput>[];
    for (final p in inputPlayers) {
      inputs.add(PlayerInput(
        playerId: p.id,
        accusedPlayerId: accused[p.id] ?? suspects.first.id,
        reason: reasons[p.id]?.text.trim() ?? '',
        defense: defenses[p.id]?.text.trim() ?? '',
        suspiciousBehavior: '',
      ));
    }
    if (currentIdx < inputPlayers.length - 1) {
      setState(() {
        completed++;
        currentIdx++;
      });
    } else {
      widget.controller.submitPhaseInputs(inputs);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    if (inputPlayers.isEmpty) return const SizedBox.shrink();
    final player = inputPlayers[currentIdx];
    final nextPlayer = currentIdx < inputPlayers.length - 1
        ? inputPlayers[currentIdx + 1]
        : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${s.step} 04 / 06',
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10,
                  letterSpacing: 2)),
          const BlameProgressDots(total: 6, current: 3),
        ]),
        const SizedBox(height: 16),
        BlamePhaseBadge(label: player.name.toUpperCase(), stamp: s.statements),
        const SizedBox(height: 16),
        BlameCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.whoisGuilty,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 9,
                    letterSpacing: 2)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: accused[player.id],
              dropdownColor: BlameColors.surface,
              style: const TextStyle(
                  color: BlameColors.cream, fontFamily: 'Courier New'),
              decoration: const InputDecoration(),
              items: suspects
                  .map<DropdownMenuItem<String>>((suspect) => DropdownMenuItem(
                        value: suspect.id,
                        child: Text(suspect.name),
                      ))
                  .toList(),
              onChanged: (value) => setState(
                  () => accused[player.id] = value ?? suspects.first.id),
            ),
            const SizedBox(height: 14),
            Text(s.why,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 9,
                    letterSpacing: 2)),
            const SizedBox(height: 6),
            TextField(
                controller: reasons[player.id],
                minLines: 2,
                maxLines: 4,
                style: const TextStyle(
                    color: BlameColors.cream,
                    fontFamily: 'Courier New',
                    fontSize: 13),
                decoration: InputDecoration(hintText: s.yourReason)),
            const SizedBox(height: 14),
            Text(s.yourDefense,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 9,
                    letterSpacing: 2)),
            const SizedBox(height: 6),
            TextField(
                controller: defenses[player.id],
                minLines: 1,
                maxLines: 3,
                style: const TextStyle(
                    color: BlameColors.cream,
                    fontFamily: 'Courier New',
                    fontSize: 13),
                decoration: InputDecoration(hintText: s.defenseHint)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Text('$completed/${inputPlayers.length}',
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10)),
          const SizedBox(width: 12),
          Expanded(
              child: ClipRect(
                  child: LinearProgressIndicator(
                      value: inputPlayers.isEmpty
                          ? 0
                          : completed / inputPlayers.length,
                      backgroundColor: BlameColors.surface2,
                      color: BlameColors.gold,
                      minHeight: 3))),
          const SizedBox(width: 12),
          Text(s.completed,
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10)),
        ]),
        const SizedBox(height: 14),
        if (nextPlayer != null)
          BlamePrimaryButton(
              label: '${s.saveNext} ${nextPlayer.name.toUpperCase()}',
              onPressed: saveAndNext)
        else
          BlamePrimaryButton(label: s.sendToAi, onPressed: saveAndNext),
      ],
    );
  }
}

// ─── AI Analysis ─────────────────────────────────────────────────────────────
class _AiAnalysis extends StatelessWidget {
  const _AiAnalysis(
      {required this.controller, required this.phase, required this.s});
  final GameController controller;
  final PhaseRecord phase;
  final dynamic s;

  @override
  Widget build(BuildContext context) {
    final loaded = phase.aiAnalysis.isNotEmpty;
    final isFinalPhase = phase.phaseNumber >= 4;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('${s.step} 05 / 06',
              style: const TextStyle(
                  color: BlameColors.muted,
                  fontFamily: 'Courier New',
                  fontSize: 10,
                  letterSpacing: 2)),
          const BlameProgressDots(total: 6, current: 4),
        ]),
        const SizedBox(height: 16),
        BlamePhaseBadge(
            label: '${s.phase} ${phase.phaseNumber} / 4',
            stamp: s.analysis,
            stampColor: BlameColors.purple),
        const SizedBox(height: 16),
        BlameCard(
          stamp: loaded ? s.aiOpinion : s.aiAnalyzing,
          borderColor: loaded ? BlameColors.border : BlameColors.surface2,
          child: loaded
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  TypewriterText(
                    phase.aiAnalysis,
                    style: const TextStyle(
                      color: BlameColors.cream,
                      fontFamily: 'Courier New',
                      fontSize: 13,
                      height: 1.8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  BlameDivider(),
                  const SizedBox(height: 14),
                  Text(s.suspicionHeat,
                      style: const TextStyle(
                          color: BlameColors.mutedDark,
                          fontFamily: 'Courier New',
                          fontSize: 9,
                          letterSpacing: 2)),
                  const SizedBox(height: 10),
                  ..._heatBars(context),
                ])
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    _LoadingDot(delay: 0, color: BlameColors.purple),
                    _LoadingDot(delay: 200, color: BlameColors.purple),
                    _LoadingDot(delay: 400, color: BlameColors.purple),
                  ]),
                  const SizedBox(height: 12),
                  Text(s.analyzing,
                      style: const TextStyle(
                          color: BlameColors.muted,
                          fontFamily: 'Courier New',
                          fontSize: 11,
                          letterSpacing: 2)),
                ]),
        ),
        const SizedBox(height: 16),
        BlamePrimaryButton(
          label: isFinalPhase ? s.finalPhase : s.nextPhase,
          onPressed: loaded ? controller.continueAfterAnalysis : null,
        ),
        if (!isFinalPhase) ...[
          const SizedBox(height: 10),
          BlameSecondaryButton(
              label: s.earlyFinal,
              onPressed: loaded ? controller.startEarlyFinalDecision : null),
        ],
        const SizedBox(height: 8),
        Center(
            child: Text('—— ${s.fileNo}: 001 ——',
                style: const TextStyle(
                    color: BlameColors.mutedDeeper,
                    fontFamily: 'Courier New',
                    fontSize: 10,
                    letterSpacing: 2))),
      ],
    );
  }

  List<Widget> _heatBars(BuildContext context) {
    final session = controller.session;
    if (session == null) return [];
    final suspects = session.accusiblePlayers;
    final inputs = controller.currentPhase?.inputs ?? [];
    return suspects.map((player) {
      final accuseCount =
          inputs.where((i) => i.accusedPlayerId == player.id).length;
      final total = inputs.isEmpty ? 0 : inputs.length;
      final ratio = total == 0 ? 0.0 : accuseCount / total;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          SizedBox(
              width: 70,
              child: Text(player.name,
                  style: const TextStyle(
                      color: BlameColors.cream,
                      fontFamily: 'Courier New',
                      fontSize: 12,
                      fontWeight: FontWeight.w700))),
          Expanded(
              child: ClipRect(
                  child: LinearProgressIndicator(
                      value: ratio,
                      backgroundColor: BlameColors.surface2,
                      color: ratio > 0.5
                          ? BlameColors.red
                          : ratio > 0.25
                              ? BlameColors.gold
                              : BlameColors.mutedDark,
                      minHeight: 6))),
          const SizedBox(width: 10),
          SizedBox(
              width: 36,
              child: Text('${(ratio * 100).round()}%',
                  style: const TextStyle(
                      color: BlameColors.muted,
                      fontFamily: 'Courier New',
                      fontSize: 10),
                  textAlign: TextAlign.right)),
        ]),
      );
    }).toList();
  }
}

// ─── Helpers ─────────────────────────────────────────────────────────────────
class _BlinkingCursor extends StatefulWidget {
  const _BlinkingCursor();
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
      opacity: _c,
      child: Container(width: 2, height: 16, color: BlameColors.red));
}

class _LoadingDot extends StatefulWidget {
  const _LoadingDot({required this.delay, this.color = BlameColors.red});
  final int delay;
  final Color color;
  @override
  State<_LoadingDot> createState() => _LoadingDotState();
}

class _LoadingDotState extends State<_LoadingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    if (widget.delay > 0)
      Future.delayed(Duration(milliseconds: widget.delay), () {
        if (mounted) _c.forward();
      });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  Color.lerp(BlameColors.surface2, widget.color, _c.value))));
}
