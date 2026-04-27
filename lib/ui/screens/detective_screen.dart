import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/game_step.dart';
import '../../core/language_controller.dart';
import '../theme.dart';
import '../widgets/blame_widgets.dart';
import '../../detective/detective_game_controller.dart';

class DetectiveScreen extends StatelessWidget {
  const DetectiveScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DetectiveGameController>();
    final s = context.watch<LanguageController>().s;
    return switch (ctrl.step) {
      GameStep.detectiveSetup => const _Setup(),
      GameStep.detectiveIntro => _Loading(s.storyBuilding),
      GameStep.detectiveSkillReveal => const _SkillReveal(),
      GameStep.detectiveScene => const _Scene(),
      GameStep.detectiveDice => const _Dice(),
      GameStep.detectiveEnding => const _Ending(),
      _ => const _Setup(),
    };
  }
}

// ─── Setup ───────────────────────────────────────────────────────────────────
class _Setup extends StatefulWidget {
  const _Setup();
  @override
  State<_Setup> createState() => _SetupState();
}

class _SetupState extends State<_Setup> {
  final _topic = TextEditingController();
  final _name = TextEditingController();
  final _players = <String>[];

  @override
  void dispose() {
    _topic.dispose();
    _name.dispose();
    super.dispose();
  }

  void _add() {
    final n = _name.text.trim();
    if (n.isEmpty || _players.length >= 6) return;
    setState(() {
      _players.add(n);
      _name.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    final ok = _players.isNotEmpty && _topic.text.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
            Center(
                child:
                    BlameLogo(width: MediaQuery.of(context).size.width - 40)),
            const SizedBox(height: 4),
            Center(
                child: Text('— ${s.detectiveModeTitle} —',
                    style: const TextStyle(
                        color: BlameColors.muted,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 4))),
            const SizedBox(height: 24),
            BlameCard(
                stamp: s.players,
                showTape: true,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_players.isNotEmpty) ...[
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final p in _players)
                            _Chip(
                                name: p,
                                onDelete: () =>
                                    setState(() => _players.remove(p))),
                        ]),
                        const SizedBox(height: 10),
                      ] else
                        Text(s.minOnePlayerError,
                            style: const TextStyle(
                                color: BlameColors.mutedDark,
                                fontFamily: 'Courier New',
                                fontSize: 12)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: TextField(
                                controller: _name,
                                onSubmitted: (_) => _add(),
                                style: const TextStyle(
                                    color: BlameColors.cream,
                                    fontFamily: 'Courier New'),
                                decoration:
                                    InputDecoration(hintText: s.addPlayer))),
                        const SizedBox(width: 8),
                        GestureDetector(
                            onTap: _add,
                            child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                decoration: const BoxDecoration(
                                    color: BlameColors.red,
                                    border: Border(
                                        bottom: BorderSide(
                                            color: BlameColors.redDark,
                                            width: 3))),
                                child: const Text('+',
                                    style: TextStyle(
                                        color: BlameColors.cream,
                                        fontFamily: 'Courier New',
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900)))),
                      ]),
                    ])),
            const SizedBox(height: 16),
            BlameCard(
                stamp: s.storyTopic,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.topicGuidance,
                          style: const TextStyle(
                              color: BlameColors.mutedDark,
                              fontFamily: 'Courier New',
                              fontSize: 11,
                              height: 1.6)),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _topic,
                          maxLines: 3,
                          onChanged: (_) => setState(() {}),
                          style: const TextStyle(
                              color: BlameColors.cream,
                              fontFamily: 'Courier New',
                              fontSize: 13),
                          decoration: InputDecoration(
                              hintText: s.detectiveTopicHintShort)),
                    ])),
            const SizedBox(height: 24),
            BlamePrimaryButton(
                label: s.startStory,
                onPressed: ok
                    ? () {
                        context.read<DetectiveGameController>()
                          ..setPlayers(_players)
                          ..begin(_topic.text.trim());
                      }
                    : null),
            const SizedBox(height: 8),
            BlameSecondaryButton(
                label: s.backToMainMenu,
                onPressed: () =>
                    context.read<DetectiveGameController>().reset()),
          ])),
    );
  }
}

// ─── Loading ─────────────────────────────────────────────────────────────────
class _Loading extends StatelessWidget {
  const _Loading(this.msg);
  final String msg;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: BlameColors.bg,
        body: Center(child: BlameLogoLoader(label: msg)),
      );
}

// ─── Skill reveal ─────────────────────────────────────────────────────────────
class _SkillReveal extends StatefulWidget {
  const _SkillReveal();
  @override
  State<_SkillReveal> createState() => _SkillRevealState();
}

class _SkillRevealState extends State<_SkillReveal> {
  bool _introSeen = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    final ctrl = context.watch<DetectiveGameController>();
    if (ctrl.players.isEmpty) return _Loading(s.loading);

    // Açılış narratif sayfası
    if (!_introSeen) {
      return Scaffold(
        backgroundColor: BlameColors.bg,
        body: SafeArea(
            child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(s.storyBegins,
                style: const TextStyle(
                    color: BlameColors.mutedDark,
                    fontFamily: 'Courier New',
                    fontSize: 9,
                    letterSpacing: 2)),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.border, width: 1.5),
                ),
                child: SingleChildScrollView(
                  child: TypewriterText(
                    ctrl.openingNarrative,
                    typingSpeedMs: 45,
                    style: const TextStyle(
                      color: BlameColors.cream,
                      fontFamily: 'Courier New',
                      fontSize: 14,
                      height: 1.8,
                    ),
                  ),
                ),
              ),
            ),
            if (ctrl.inventory.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: BlameColors.surface,
                    border: Border.all(color: BlameColors.gold)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.startingInventory,
                          style: const TextStyle(
                              color: BlameColors.gold,
                              fontFamily: 'Courier New',
                              fontSize: 9,
                              letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, runSpacing: 6, children: [
                        for (final i in ctrl.inventory)
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                  color: BlameColors.bg,
                                  border:
                                      Border.all(color: BlameColors.border)),
                              child: Text('${i.icon} ${i.name}',
                                  style: const TextStyle(
                                      color: BlameColors.cream,
                                      fontFamily: 'Courier New',
                                      fontSize: 11))),
                      ]),
                    ]),
              ),
            ],
            const SizedBox(height: 20),
            BlamePrimaryButton(
                label: s.viewCharacters,
                onPressed: () => setState(() => _introSeen = true)),
          ]),
        )),
      );
    }

    // Karakter kartı
    final idx = ctrl.skillRevealIdx;
    final total = ctrl.players.length;
    final p = ctrl.players[idx];

    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(s.characterProgress(idx + 1, total),
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 10,
                    letterSpacing: 2)),
            BlameProgressDots(total: total, current: idx),
          ]),
          const SizedBox(height: 16),
          Expanded(
              child: BlameCard(
            borderColor: BlameColors.red,
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                      child: Icon(Icons.phone_android,
                          color: BlameColors.muted, size: 36)),
                  const SizedBox(height: 14),
                  Text(s.givePhone.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: BlameColors.muted,
                          fontFamily: 'Courier New',
                          fontSize: 10,
                          letterSpacing: 3)),
                  const SizedBox(height: 6),
                  Text(p.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: BlameColors.cream,
                          fontFamily: 'Courier New',
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3)),
                  const SizedBox(height: 16),
                  BlameDivider(),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: BlameColors.bg,
                        border: Border.all(color: BlameColors.red, width: 1.5)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.classLabel,
                              style: const TextStyle(
                                  color: BlameColors.mutedDark,
                                  fontFamily: 'Courier New',
                                  fontSize: 9,
                                  letterSpacing: 2)),
                          const SizedBox(height: 4),
                          Text(p.className.toUpperCase(),
                              style: const TextStyle(
                                  color: BlameColors.red,
                                  fontFamily: 'Courier New',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2)),
                          const SizedBox(height: 12),
                          Text(s.skillLabel,
                              style: const TextStyle(
                                  color: BlameColors.mutedDark,
                                  fontFamily: 'Courier New',
                                  fontSize: 9,
                                  letterSpacing: 2)),
                          const SizedBox(height: 4),
                          Text(p.skillName,
                              style: const TextStyle(
                                  color: BlameColors.cream,
                                  fontFamily: 'Courier New',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(p.skillDesc,
                              style: const TextStyle(
                                  color: BlameColors.muted,
                                  fontFamily: 'Courier New',
                                  fontSize: 12,
                                  height: 1.5)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                                color: BlameColors.surface2,
                                border: Border.all(color: BlameColors.gold)),
                            child: Row(children: [
                              const Icon(Icons.casino_outlined,
                                  color: BlameColors.gold, size: 14),
                              const SizedBox(width: 8),
                              Text(s.expertiseDice(p.diceBonus),
                                  style: const TextStyle(
                                      color: BlameColors.gold,
                                      fontFamily: 'Courier New',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                            ]),
                          ),
                          const SizedBox(height: 10),
                          Row(children: [
                            Text(s.healthLabel,
                                style: const TextStyle(
                                    color: BlameColors.mutedDark,
                                    fontFamily: 'Courier New',
                                    fontSize: 9,
                                    letterSpacing: 2)),
                            for (int i = 0; i < 3; i++)
                              Icon(
                                  i < p.health
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: i < p.health
                                      ? BlameColors.red
                                      : BlameColors.surface2,
                                  size: 16),
                          ]),
                        ]),
                  ),
                ]),
          )),
          const SizedBox(height: 16),
          BlamePrimaryButton(
              label: idx < total - 1 ? s.seenNext : s.startAdventure,
              onPressed: ctrl.nextSkillReveal),
        ]),
      )),
    );
  }
}

// ─── Scene ───────────────────────────────────────────────────────────────────
class _Scene extends StatefulWidget {
  const _Scene();
  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  final _custom = TextEditingController();
  bool _showCustom = false;
  bool _showInv = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  Color _riskColor(RiskLevel r) => switch (r) {
        RiskLevel.safe => BlameColors.border,
        RiskLevel.risky => BlameColors.gold,
        RiskLevel.dangerous => Colors.orange,
        RiskLevel.deadly => BlameColors.red,
      };

  String _riskLabel(RiskLevel r) => switch (r) {
        RiskLevel.safe => '',
        RiskLevel.risky => context.read<LanguageController>().s.risky,
        RiskLevel.dangerous => context.read<LanguageController>().s.dangerous,
        RiskLevel.deadly => context.read<LanguageController>().s.deadly,
      };

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DetectiveGameController>();
    final s = context.watch<LanguageController>().s;

    // Envanter taşma dialog
    if (ctrl.pendingNewItem != null) {
      return Scaffold(
          backgroundColor: BlameColors.bg,
          body: SafeArea(child: _InvFullDialog(ctrl: ctrl)));
    }

    if (ctrl.loading) return _Loading(s.sceneLoading);
    final scene = ctrl.current;
    if (scene == null) return _Loading(s.loading);

    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
          child: Stack(children: [
        Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.sceneNumber(ctrl.scenes.length),
                      style: const TextStyle(
                          color: BlameColors.muted,
                          fontFamily: 'Courier New',
                          fontSize: 10,
                          letterSpacing: 2)),
                  Row(children: [
                    // Can barları — direkt players listesinden okur
                    for (final p in ctrl.players) ...[
                      _HP(player: p),
                      const SizedBox(width: 6),
                    ],
                    // Envanter butonu
                    GestureDetector(
                      onTap: () => setState(() => _showInv = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: BlameColors.surface,
                            border: Border.all(
                                color: ctrl.inventory.isNotEmpty
                                    ? BlameColors.gold
                                    : BlameColors.border)),
                        child: Row(children: [
                          Icon(Icons.backpack_outlined,
                              color: ctrl.inventory.isNotEmpty
                                  ? BlameColors.gold
                                  : BlameColors.mutedDark,
                              size: 14),
                          const SizedBox(width: 4),
                          Text(
                              '${ctrl.inventory.length}/${DetectiveGameController.maxInventory}',
                              style: TextStyle(
                                  color: ctrl.inventory.isNotEmpty
                                      ? BlameColors.gold
                                      : BlameColors.mutedDark,
                                  fontFamily: 'Courier New',
                                  fontSize: 9)),
                        ]),
                      ),
                    ),
                  ]),
                ]),
          ),
          const SizedBox(height: 8),

          // Narrative
          Expanded(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.border, width: 1.5)),
              child: Column(children: [
                Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                color: BlameColors.border, width: 1.5))),
                    child: Text(s.sceneLabel,
                        style: const TextStyle(
                            color: BlameColors.muted,
                            fontFamily: 'Courier New',
                            fontSize: 10,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w700))),
                Expanded(
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Text(scene.narrative,
                            style: const TextStyle(
                                color: BlameColors.cream,
                                fontFamily: 'Courier New',
                                fontSize: 14,
                                height: 1.8)))),
              ]),
            ),
          )),
          const SizedBox(height: 8),

          // Seçenekler
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(children: [
              for (final opt in scene.options)
                Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => ctrl.choose(opt),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                            color: opt.isDangerous
                                ? const Color(0xFF1A0D0D)
                                : BlameColors.surface,
                            border: Border.all(
                                color: _riskColor(opt.risk),
                                width: opt.isDangerous ? 2 : 1.5)),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                if (opt.needsDice)
                                  const Padding(
                                      padding: EdgeInsets.only(right: 6),
                                      child: Icon(Icons.casino_outlined,
                                          color: BlameColors.gold, size: 13)),
                                Expanded(
                                    child: Text(opt.text,
                                        style: TextStyle(
                                            color: opt.isDangerous
                                                ? BlameColors.cream
                                                : BlameColors.muted,
                                            fontFamily: 'Courier New',
                                            fontSize: 13,
                                            height: 1.4))),
                                if (_riskLabel(opt.risk).isNotEmpty)
                                  Text(_riskLabel(opt.risk),
                                      style: TextStyle(
                                          color: _riskColor(opt.risk),
                                          fontFamily: 'Courier New',
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900)),
                              ]),
                              if (opt.needsDice &&
                                  opt.diceReason.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(opt.diceReason,
                                    style: const TextStyle(
                                        color: BlameColors.gold,
                                        fontFamily: 'Courier New',
                                        fontSize: 10,
                                        fontStyle: FontStyle.italic)),
                              ],
                              if (opt.skillAdvantage.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text('★ ${opt.skillAdvantage}',
                                    style: const TextStyle(
                                        color: BlameColors.gold,
                                        fontFamily: 'Courier New',
                                        fontSize: 10)),
                              ],
                              if (opt.failEffect.isNotEmpty &&
                                  opt.needsDice) ...[
                                const SizedBox(height: 2),
                                Text(s.failEffect(opt.failEffect),
                                    style: TextStyle(
                                        color: _riskColor(opt.risk),
                                        fontFamily: 'Courier New',
                                        fontSize: 10)),
                              ],
                            ]),
                      ),
                    )),

              // Manuel karar
              if (!_showCustom)
                GestureDetector(
                    onTap: () => setState(() => _showCustom = true),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 6),
                      decoration: BoxDecoration(
                          border: Border.all(
                              color: BlameColors.mutedDeeper, width: 1)),
                      child: Row(children: [
                        Icon(Icons.edit_outlined,
                            color: BlameColors.mutedDeeper, size: 13),
                        SizedBox(width: 8),
                        Text(s.writeYourOwnDecision,
                            style: TextStyle(
                                color: BlameColors.mutedDeeper,
                                fontFamily: 'Courier New',
                                fontSize: 12,
                                fontStyle: FontStyle.italic)),
                      ]),
                    ))
              else ...[
                TextField(
                    controller: _custom,
                    autofocus: true,
                    maxLines: 2,
                    style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13),
                    decoration: InputDecoration(hintText: s.whatDoYouWantToDo)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                      child: BlamePrimaryButton(
                          label: s.decide,
                          onPressed: () {
                            final t = _custom.text.trim();
                            if (t.isEmpty) return;
                            setState(() {
                              _showCustom = false;
                              _custom.clear();
                            });
                            ctrl.chooseCustom(t);
                          })),
                  const SizedBox(width: 8),
                  GestureDetector(
                      onTap: () => setState(() {
                            _showCustom = false;
                            _custom.clear();
                          }),
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 18),
                          decoration: BoxDecoration(
                              border: Border.all(color: BlameColors.border)),
                          child: Text(s.cancel,
                              style: const TextStyle(
                                  color: BlameColors.muted,
                                  fontFamily: 'Courier New',
                                  fontSize: 11)))),
                ]),
              ],

              const SizedBox(height: 4),
              GestureDetector(
                  onTap: ctrl.endGame,
                  child: Text(s.endStory,
                      style: const TextStyle(
                          color: BlameColors.mutedDeeper,
                          fontFamily: 'Courier New',
                          fontSize: 9,
                          letterSpacing: 1))),
              const SizedBox(height: 8),
            ]),
          ),
        ]),
        if (_showInv)
          _InvOverlay(onClose: () => setState(() => _showInv = false)),
      ])),
    );
  }
}

// ─── Dice ─────────────────────────────────────────────────────────────────────
class _Dice extends StatefulWidget {
  const _Dice();
  @override
  State<_Dice> createState() => _DiceState();
}

class _DiceState extends State<_Dice> {
  int _show = 1;
  int? _final;
  bool _rolling = false;
  bool _done = false;
  String? _selected;

  void _roll() async {
    if (_rolling || _done) return;
    setState(() => _rolling = true);
    final result = Random().nextInt(6) + 1;
    final sequence = <int>[];
    int previous = _show;

    int nextFace({int? avoid}) {
      var face = Random().nextInt(6) + 1;
      while (face == previous || (avoid != null && face == avoid)) {
        face = Random().nextInt(6) + 1;
      }
      previous = face;
      return face;
    }

    for (int i = 0; i < 10; i++) {
      sequence.add(nextFace());
    }
    for (int i = 0; i < 4; i++) {
      sequence.add(nextFace(avoid: result));
    }
    sequence.add(result);

    final delays = <int>[
      45,
      55,
      65,
      75,
      90,
      105,
      120,
      140,
      160,
      185,
      220,
      260,
      310,
      370,
      470,
    ];

    for (int i = 0; i < sequence.length; i++) {
      await Future.delayed(Duration(milliseconds: delays[i]));
      if (!mounted) return;
      setState(() => _show = sequence[i]);
    }

    if (!mounted) return;
    setState(() {
      _show = result;
      _final = result;
      _rolling = false;
      _done = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DetectiveGameController>();
    final s = context.watch<LanguageController>().s;
    final opt = ctrl.pendingOption;
    if (opt == null) return const SizedBox.shrink();

    final alive = ctrl.alive;
    _selected ??= alive.isNotEmpty ? alive.first.name : null;

    // Eşik hesabı
    int thresh = opt.threshold;
    if (_selected != null && opt.skillAdvantage.isNotEmpty) {
      final roller = ctrl.players.firstWhere((p) => p.name == _selected,
          orElse: () => ctrl.players.first);
      thresh = (opt.threshold - roller.diceBonus).clamp(1, 6);
    }
    final success = _final != null && _final! >= thresh;

    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(s.diceRoll,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 10,
                    letterSpacing: 3)),
            Text(s.thresholdLabel(thresh),
                style: const TextStyle(
                    color: BlameColors.gold,
                    fontFamily: 'Courier New',
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2)),
          ]),
          const SizedBox(height: 12),

          // Oyuncu seçimi
          if (alive.length > 1 && !_done) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.border)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.whoRolls,
                        style: const TextStyle(
                            color: BlameColors.mutedDark,
                            fontFamily: 'Courier New',
                            fontSize: 9,
                            letterSpacing: 2)),
                    const SizedBox(height: 8),
                    Row(children: [
                      for (final p in alive)
                        Expanded(
                            child: GestureDetector(
                          onTap: () => setState(() => _selected = p.name),
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                                color: _selected == p.name
                                    ? BlameColors.redDeep
                                    : Colors.transparent,
                                border: Border.all(
                                    color: _selected == p.name
                                        ? BlameColors.red
                                        : BlameColors.border)),
                            child: Column(children: [
                              Text(p.name,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: _selected == p.name
                                          ? BlameColors.cream
                                          : BlameColors.muted,
                                      fontFamily: 'Courier New',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (int i = 0; i < 3; i++)
                                      Icon(
                                          i < p.health
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: i < p.health
                                              ? BlameColors.red
                                              : BlameColors.surface2,
                                          size: 10),
                                  ]),
                            ]),
                          ),
                        )),
                    ]),
                  ]),
            ),
            const SizedBox(height: 10),
          ],

          BlameCard(
              borderColor: BlameColors.gold,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(opt.text,
                        style: const TextStyle(
                            color: BlameColors.mutedDark,
                            fontFamily: 'Courier New',
                            fontSize: 11,
                            fontStyle: FontStyle.italic)),
                    const SizedBox(height: 8),
                    Text(opt.diceReason,
                        style: const TextStyle(
                            color: BlameColors.cream,
                            fontFamily: 'Courier New',
                            fontSize: 13,
                            height: 1.6)),
                    if (opt.failEffect.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      BlameDivider(),
                      const SizedBox(height: 8),
                      Text(s.ifFails(opt.failEffect),
                          style: TextStyle(
                              color: opt.risk == RiskLevel.deadly
                                  ? BlameColors.red
                                  : Colors.orange,
                              fontFamily: 'Courier New',
                              fontSize: 11,
                              fontWeight: FontWeight.w700)),
                    ],
                    if (opt.skillAdvantage.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.star,
                            color: BlameColors.gold, size: 13),
                        const SizedBox(width: 6),
                        Expanded(
                            child: Text(opt.skillAdvantage,
                                style: const TextStyle(
                                    color: BlameColors.gold,
                                    fontFamily: 'Courier New',
                                    fontSize: 11,
                                    fontStyle: FontStyle.italic))),
                      ]),
                    ],
                  ])),
          const SizedBox(height: 24),

          Expanded(
              child: Center(
                  child: GestureDetector(
            onTap: (!_rolling && !_done) ? _roll : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                  color: _done
                      ? (success
                          ? const Color(0xFF0D2010)
                          : const Color(0xFF200D0D))
                      : (_rolling
                          ? const Color(0xFF1A1400)
                          : BlameColors.surface),
                  border: Border.all(
                      color: _done
                          ? (success ? Colors.green : BlameColors.red)
                          : (_rolling ? BlameColors.gold : BlameColors.border),
                      width: _done ? 3 : 2)),
              child: Center(
                  child: _rolling || _done
                      ? Text('$_show',
                          style: TextStyle(
                              color: _done
                                  ? (success ? Colors.green : BlameColors.red)
                                  : BlameColors.gold,
                              fontFamily: 'Courier New',
                              fontSize: 72,
                              fontWeight: FontWeight.w900))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                              Icon(Icons.casino_outlined,
                                  color: BlameColors.gold, size: 44),
                              SizedBox(height: 6),
                              Text(s.tap,
                                  style: const TextStyle(
                                      color: BlameColors.gold,
                                      fontFamily: 'Courier New',
                                      fontSize: 11,
                                      letterSpacing: 2)),
                            ])),
            ),
          ))),

          const SizedBox(height: 12),
          if (_done) ...[
            Text(success ? s.successThreshold(thresh) : s.failThreshold(thresh),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: success ? Colors.green : BlameColors.red,
                    fontFamily: 'Courier New',
                    fontSize: 12,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            BlamePrimaryButton(
                label: s.applyResult,
                onPressed: () {
                  ctrl.submitRoll(_final!, _selected ?? ctrl.alive.first.name);
                }),
          ] else if (!_rolling)
            Text(s.tapToRoll,
                style: const TextStyle(
                    color: BlameColors.mutedDark,
                    fontFamily: 'Courier New',
                    fontSize: 11)),
        ]),
      )),
    );
  }
}

// ─── Ending ──────────────────────────────────────────────────────────────────
class _Ending extends StatelessWidget {
  const _Ending();
  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DetectiveGameController>();
    final s = context.watch<LanguageController>().s;
    if (ctrl.loading) return _Loading(s.storyWrappingUp);
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
            Center(child: BlameLogo(width: 200)),
            const SizedBox(height: 8),
            Center(
                child: Text(s.adventureEnded,
                    style: const TextStyle(
                        color: BlameColors.muted,
                        fontFamily: 'Courier New',
                        fontSize: 10,
                        letterSpacing: 3))),
            const SizedBox(height: 16),
            if (ctrl.players.isNotEmpty)
              BlameCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(s.outcome,
                        style: const TextStyle(
                            color: BlameColors.mutedDark,
                            fontFamily: 'Courier New',
                            fontSize: 9,
                            letterSpacing: 2)),
                    const SizedBox(height: 8),
                    for (final p in ctrl.players)
                      Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _HP(player: p, large: true)),
                  ])),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.red, width: 2)),
              child: Column(children: [
                Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: const BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: BlameColors.border))),
                    child: Text(s.finale,
                        style: const TextStyle(
                            color: BlameColors.muted,
                            fontFamily: 'Courier New',
                            fontSize: 10,
                            letterSpacing: 3))),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TypewriterText(
                    ctrl.endingText,
                    style: const TextStyle(
                      color: BlameColors.cream,
                      fontFamily: 'Courier New',
                      fontSize: 13,
                      height: 1.8,
                    ),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 24),
            BlamePrimaryButton(label: s.newStory, onPressed: ctrl.reset),
          ])),
    );
  }
}

// ─── Envanter overlay ─────────────────────────────────────────────────────────
class _InvOverlay extends StatelessWidget {
  const _InvOverlay({required this.onClose});
  final VoidCallback onClose;

  String _icon(String name, String existing) {
    if (existing.isNotEmpty && existing != '📦') return existing;
    final l = name.toLowerCase();
    if (l.contains('kağıt') || l.contains('not') || l.contains('mektup'))
      return '📄';
    if (l.contains('silah') || l.contains('bıçak') || l.contains('tabanca'))
      return '🔫';
    if (l.contains('anahtar')) return '🔑';
    if (l.contains('fener') || l.contains('lamba')) return '🔦';
    if (l.contains('harita')) return '🗺';
    if (l.contains('ilaç') || l.contains('şırınga')) return '💊';
    if (l.contains('telefon')) return '📱';
    if (l.contains('ip') || l.contains('halat')) return '🪢';
    if (l.contains('kitap') || l.contains('defter')) return '📖';
    if (l.contains('su') || l.contains('matara')) return '💧';
    if (l.contains('saat')) return '⌚';
    return '📦';
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<DetectiveGameController>();
    final s = context.watch<LanguageController>().s;
    return GestureDetector(
      onTap: onClose,
      child: Container(
          color: Colors.black87,
          child: Center(
              child: GestureDetector(
            onTap: () {},
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.border, width: 2)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.inventory,
                          style: const TextStyle(
                              color: BlameColors.muted,
                              fontFamily: 'Courier New',
                              fontSize: 10,
                              letterSpacing: 3)),
                      Text(
                          '${ctrl.inventory.length}/${DetectiveGameController.maxInventory}',
                          style: const TextStyle(
                              color: BlameColors.mutedDark,
                              fontFamily: 'Courier New',
                              fontSize: 10)),
                    ]),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1),
                  itemCount: DetectiveGameController.maxInventory,
                  itemBuilder: (_, i) {
                    final has = i < ctrl.inventory.length;
                    final item = has ? ctrl.inventory[i] : null;
                    return GestureDetector(
                      onTap: has
                          ? () => showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                    backgroundColor: BlameColors.surface,
                                    shape: const RoundedRectangleBorder(),
                                    title: Row(children: [
                                      Text(_icon(item!.name, item.icon),
                                          style: const TextStyle(fontSize: 24)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                          child: Text(item.name,
                                              style: const TextStyle(
                                                  color: BlameColors.cream,
                                                  fontFamily: 'Courier New',
                                                  fontSize: 14,
                                                  fontWeight:
                                                      FontWeight.w700))),
                                    ]),
                                    content: Text(
                                        item!.detail.isNotEmpty
                                            ? item.detail
                                            : '—',
                                        style: const TextStyle(
                                            color: BlameColors.cream,
                                            fontFamily: 'Courier New',
                                            fontSize: 13,
                                            height: 1.6)),
                                    actions: [
                                      TextButton(
                                          onPressed: () {
                                            Navigator.pop(context);
                                            ctrl.dropItem(i);
                                          },
                                          child: Text(s.drop,
                                              style: const TextStyle(
                                                  color: BlameColors.red,
                                                  fontFamily: 'Courier New'))),
                                      TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: Text(s.close,
                                              style: const TextStyle(
                                                  color: BlameColors.muted,
                                                  fontFamily: 'Courier New'))),
                                    ],
                                  ))
                          : null,
                      child: Container(
                        decoration: BoxDecoration(
                            color: has ? BlameColors.bg : BlameColors.surface2,
                            border: Border.all(
                                color: has
                                    ? BlameColors.border
                                    : BlameColors.surface2,
                                width: 1.5)),
                        child: has
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                    Text(_icon(item!.name, item.icon),
                                        style: const TextStyle(fontSize: 26)),
                                    const SizedBox(height: 4),
                                    Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        child: Text(item.name,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                color: BlameColors.cream,
                                                fontFamily: 'Courier New',
                                                fontSize: 9))),
                                  ])
                            : const Center(
                                child: Text('—',
                                    style: TextStyle(
                                        color: BlameColors.surface2,
                                        fontSize: 20))),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(s.inventoryHint,
                    style: const TextStyle(
                        color: BlameColors.mutedDeeper,
                        fontFamily: 'Courier New',
                        fontSize: 9)),
                const SizedBox(height: 8),
                BlameSecondaryButton(label: s.close, onPressed: onClose),
              ]),
            ),
          ))),
    );
  }
}

// Envanter dolu
class _InvFullDialog extends StatelessWidget {
  const _InvFullDialog({required this.ctrl});
  final DetectiveGameController ctrl;
  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController>().s;
    final item = ctrl.pendingNewItem!;
    return Container(
        color: Colors.black87,
        child: Center(
            child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: BlameColors.surface,
              border: Border.all(color: BlameColors.gold, width: 2)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${item.icon} ${item.name}',
                style: const TextStyle(
                    color: BlameColors.gold,
                    fontFamily: 'Courier New',
                    fontSize: 16,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(item.detail,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 12)),
            const SizedBox(height: 16),
            Text(s.inventoryFullPrompt,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: BlameColors.cream,
                    fontFamily: 'Courier New',
                    fontSize: 11,
                    letterSpacing: 1)),
            const SizedBox(height: 12),
            for (int i = 0; i < ctrl.inventory.length; i++)
              GestureDetector(
                onTap: () => ctrl.acceptSwap(i),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                      color: BlameColors.bg,
                      border: Border.all(color: BlameColors.border)),
                  child: Row(children: [
                    Text(ctrl.inventory[i].icon,
                        style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(ctrl.inventory[i].name,
                            style: const TextStyle(
                                color: BlameColors.cream,
                                fontFamily: 'Courier New',
                                fontSize: 12))),
                    Text('${s.drop} →',
                        style: const TextStyle(
                            color: BlameColors.red,
                            fontFamily: 'Courier New',
                            fontSize: 9)),
                  ]),
                ),
              ),
            const SizedBox(height: 8),
            BlameSecondaryButton(
                label: s.rejectItem, onPressed: ctrl.rejectNewItem),
          ]),
        )));
  }
}

// ─── Can barı ─────────────────────────────────────────────────────────────────
class _HP extends StatelessWidget {
  const _HP({required this.player, this.large = false});
  final DetectivePlayer player;
  final bool large;
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      if (large) ...[
        Text(player.name,
            style: const TextStyle(
                color: BlameColors.cream,
                fontFamily: 'Courier New',
                fontSize: 12,
                fontWeight: FontWeight.w700)),
        const SizedBox(width: 8),
      ] else
        Text('${player.name[0]} ',
            style: const TextStyle(
                color: BlameColors.mutedDark,
                fontFamily: 'Courier New',
                fontSize: 9)),
      for (int i = 0; i < 3; i++)
        Icon(i < player.health ? Icons.favorite : Icons.favorite_border,
            color: i < player.health
                ? (player.isAlive ? BlameColors.red : BlameColors.mutedDeeper)
                : BlameColors.surface2,
            size: large ? 18 : 11),
      if (!player.isAlive)
        Text(' ✕',
            style: TextStyle(
                color: BlameColors.mutedDeeper, fontSize: large ? 12 : 9)),
    ]);
  }
}

// ─── Chip ─────────────────────────────────────────────────────────────────────
class _Chip extends StatelessWidget {
  const _Chip({required this.name, required this.onDelete});
  final String name;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 5, 10, 5),
        decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border.all(color: BlameColors.border2, width: 1.5)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(name,
              style: const TextStyle(
                  color: BlameColors.cream,
                  fontFamily: 'Courier New',
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
          const SizedBox(width: 6),
          GestureDetector(
              onTap: onDelete,
              child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                      border: Border.all(color: BlameColors.muted, width: 1)),
                  child: const Icon(Icons.close,
                      size: 9, color: BlameColors.muted))),
        ]),
      );
}
