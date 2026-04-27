import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/game_controller.dart';
import '../../core/language_controller.dart';
import '../../core/l10n.dart';
import '../../detective/detective_game_controller.dart';
import '../../kadi/kadi_game_controller.dart';
import '../../modes/game_mode.dart';
import '../adaptive.dart';
import '../theme.dart';
import '../widgets/blame_widgets.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});
  @override
  State<PlayerSetupScreen> createState() => _PlayerSetupScreenState();
}

class _PlayerSetupScreenState extends State<PlayerSetupScreen> {
  final nameController = TextEditingController();
  final nameFocusNode = FocusNode();
  final players = <String>[];
  GameMode selectedMode = availableModes.first;
  bool showLangDropdown = false;

  @override
  void dispose() {
    nameController.dispose();
    nameFocusNode.dispose();
    super.dispose();
  }

  void addPlayer(S s) {
    final name = nameController.text.trim();
    if (name.isEmpty || players.length >= 8) return;
    setState(() {
      players.add(name);
      nameController.clear();
    });
  }

  void removePlayer(String name) => setState(() => players.remove(name));

  bool _modeAvailable(GameMode mode) => true;

  int _minPlayersFor(String modeId) {
    switch (modeId) {
      case 'detective':
        return 1;
      case 'kadi':
        return 2;
      case 'judge':
      default:
        return 3;
    }
  }

  bool _hasEnoughPlayers(GameMode mode) =>
      players.length >= _minPlayersFor(mode.id);

  String _selectedModeTitle(S s) {
    switch (selectedMode.id) {
      case 'judge':
        return s.modeSuspect;
      case 'detective':
        return s.modeStory;
      case 'kadi':
        return s.modeKadi;
      default:
        return selectedMode.title;
    }
  }

  Future<void> startGame(S s) async {
    final minPlayers = _minPlayersFor(selectedMode.id);
    if (players.length < minPlayers) {
      FocusScope.of(context).requestFocus(nameFocusNode);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
            selectedMode.id == 'detective'
                ? s.minOnePlayerError
                : selectedMode.id == 'kadi'
                    ? s.kadiMinPlayersError
                    : s.minPlayersError,
          ),
          backgroundColor: BlameColors.surface));
      return;
    }

    if (selectedMode.id == 'detective') {
      final ctrl = context.read<DetectiveGameController>();
      ctrl.setPlayers(players);
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: ctrl,
          child: const _DetectiveTopicScreen(),
        ),
      ));
      return;
    }

    if (selectedMode.id == 'kadi') {
      final ctrl = context.read<KadiGameController>();
      ctrl.setPlayers(players);
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: ctrl,
          child: const _KadiTopicScreen(),
        ),
      ));
      return;
    }

    await context
        .read<GameController>()
        .startGame(mode: selectedMode, names: players);
  }

  @override
  Widget build(BuildContext context) {
    final langCtrl = context.watch<LanguageController?>();
    final s = langCtrl?.s ?? S.of(AppLanguage.tr);
    final hasEnoughPlayers = _hasEnoughPlayers(selectedMode);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final compactHeight = screenHeight < 760;
    final topPadding = compactHeight ? 6.0 : 10.0;
    final logoWidth = compactHeight
        ? (screenWidth - 170).clamp(170.0, 235.0)
        : (screenWidth - 130).clamp(205.0, 285.0);
    final sectionGap = compactHeight ? 8.0 : 14.0;
    final modeGap = compactHeight ? 7.0 : 10.0;

    return Scaffold(
      backgroundColor: BlameColors.bg,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: BlameColors.bg,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlamePrimaryButton(
                compact: true,
                label: hasEnoughPlayers
                    ? (selectedMode.id == 'detective' ||
                            selectedMode.id == 'kadi'
                        ? s.startMode(_selectedModeTitle(s).toUpperCase())
                        : s.startGame)
                    : s.addPlayerCta,
                onPressed: () => startGame(s),
              ),
              const SizedBox(height: 6),
              Text(
                '${s.version} — ${s.secretDoc}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: BlameColors.mutedDeeper,
                  fontFamily: 'Courier New',
                  fontSize: 10,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
      body: GestureDetector(
        onTap: () => setState(() => showLangDropdown = false),
        child: SafeArea(
          child: Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  const designHeight = 650.0;
                  final contentScale =
                      (constraints.maxHeight / designHeight).clamp(0.84, 1.0);

                  return Padding(
                    padding: EdgeInsets.fromLTRB(20, topPadding, 20, 0),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Transform.scale(
                        alignment: Alignment.topCenter,
                        scale: contentScale,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          height: designHeight,
                          child: Column(
                            children: [
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    _LangSelector(
                                        current: langCtrl?.language ??
                                            AppLanguage.tr,
                                        isOpen: showLangDropdown,
                                        onTap: () => setState(() =>
                                            showLangDropdown =
                                                !showLangDropdown),
                                        onSelect: (lang) {
                                          langCtrl?.setLanguage(lang);
                                          setState(
                                              () => showLangDropdown = false);
                                        }),
                                  ]),
                              SizedBox(height: compactHeight ? 2 : 8),
                              Center(child: BlameLogo(width: logoWidth)),
                              const SizedBox(height: 0),
                              Center(
                                  child: Text('—— ${s.fileNo}: 001 ——',
                                      style: const TextStyle(
                                          color: BlameColors.mutedDeeper,
                                          fontFamily: 'Courier New',
                                          fontSize: 10,
                                          letterSpacing: 2))),
                              SizedBox(
                                  height: compactHeight ? 2 : sectionGap - 6),
                              BlameCard(
                                  stamp: s.players,
                                  showTape: true,
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (players.isNotEmpty) ...[
                                          Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: [
                                                for (final p in players)
                                                  _PlayerChip(
                                                      name: p,
                                                      onDelete: () =>
                                                          removePlayer(p))
                                              ]),
                                          const SizedBox(height: 6),
                                          Text(
                                              '${players.length} / 8 ${s.playerCount} — ${s.playerCountIdeal}',
                                              style: const TextStyle(
                                                  color: BlameColors.mutedDark,
                                                  fontFamily: 'Courier New',
                                                  fontSize: 10,
                                                  letterSpacing: 1)),
                                        ] else
                                          Text(s.noPlayers,
                                              style: const TextStyle(
                                                  color: BlameColors.mutedDark,
                                                  fontFamily: 'Courier New',
                                                  fontSize: 12)),
                                        SizedBox(
                                            height: compactHeight ? 8 : 12),
                                        Row(children: [
                                          Expanded(
                                              child: TextField(
                                                  controller: nameController,
                                                  focusNode: nameFocusNode,
                                                  textInputAction:
                                                      TextInputAction.done,
                                                  onSubmitted: (_) =>
                                                      addPlayer(s),
                                                  style: const TextStyle(
                                                      color: BlameColors.cream,
                                                      fontFamily:
                                                          'Courier New',
                                                      fontSize: 14),
                                                  decoration: InputDecoration(
                                                      hintText: s.addPlayer))),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                              onTap: players.length >= 8
                                                  ? null
                                                  : () => addPlayer(s),
                                              child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                          horizontal: 18,
                                                          vertical: 10),
                                                  decoration: const BoxDecoration(
                                                      color: BlameColors.red,
                                                      border: Border(
                                                          bottom: BorderSide(
                                                              color: BlameColors
                                                                  .redDark,
                                                              width: 3))),
                                                  child: const Text('+',
                                                      style: TextStyle(
                                                          color:
                                                              BlameColors.cream,
                                                          fontFamily:
                                                              'Courier New',
                                                          fontSize: 18,
                                                          fontWeight: FontWeight
                                                              .w900)))),
                                        ]),
                                      ])),
                              SizedBox(height: sectionGap),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: BlameLabel(s.gameMode),
                              ),
                              SizedBox(height: modeGap),
                              Expanded(
                                child: LayoutBuilder(
                                  builder: (context, modeConstraints) {
                                    if (modeConstraints.maxHeight < 210) {
                                      return ListView(
                                        padding: EdgeInsets.zero,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        children: [
                                          for (var i = 0;
                                              i < availableModes.length;
                                              i++) ...[
                                            _ModeCard(
                                              mode: availableModes[i],
                                              selected: selectedMode.id ==
                                                  availableModes[i].id,
                                              available: _hasEnoughPlayers(
                                                  availableModes[i]),
                                              playerCount: players.length,
                                              s: s,
                                              onTap: () => setState(() =>
                                                  selectedMode =
                                                      availableModes[i]),
                                            ),
                                            if (i != availableModes.length - 1)
                                              SizedBox(height: modeGap),
                                          ],
                                        ],
                                      );
                                    }

                                    return Column(
                                      children: [
                                        for (var i = 0;
                                            i < availableModes.length;
                                            i++) ...[
                                          Expanded(
                                            child: _ModeCard(
                                              mode: availableModes[i],
                                              selected: selectedMode.id ==
                                                  availableModes[i].id,
                                              available: _hasEnoughPlayers(
                                                  availableModes[i]),
                                              playerCount: players.length,
                                              s: s,
                                              onTap: () => setState(() =>
                                                  selectedMode =
                                                      availableModes[i]),
                                            ),
                                          ),
                                          if (i != availableModes.length - 1)
                                            SizedBox(height: modeGap),
                                        ],
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              if (showLangDropdown)
                Positioned(
                    top: 52,
                    right: 20,
                    child: _LangDropdown(
                        current: langCtrl?.language ?? AppLanguage.tr,
                        onSelect: (lang) {
                          langCtrl?.setLanguage(lang);
                          setState(() => showLangDropdown = false);
                        })),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Dedektif konu girişi ─────────────────────────────────────────────────────
class _DetectiveTopicScreen extends StatefulWidget {
  const _DetectiveTopicScreen();
  @override
  State<_DetectiveTopicScreen> createState() => _DetectiveTopicScreenState();
}

class _DetectiveTopicScreenState extends State<_DetectiveTopicScreen> {
  final _topicCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController?>()?.s ?? S.of(AppLanguage.tr);
    final ctrl = context.watch<DetectiveGameController>();
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(s.detectiveModeTitle,
                style: const TextStyle(
                    color: BlameColors.muted,
                    fontFamily: 'Courier New',
                    fontSize: 10,
                    letterSpacing: 4)),
            const SizedBox(height: 8),
            Text(s.storyTopic,
                style: const TextStyle(
                    color: BlameColors.cream,
                    fontFamily: 'Courier New',
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2)),
            const SizedBox(height: 20),
            BlameCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(s.topicGuidance,
                      style: const TextStyle(
                          color: BlameColors.mutedDark,
                          fontFamily: 'Courier New',
                          fontSize: 12,
                          height: 1.6)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _topicCtrl,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13),
                    decoration: InputDecoration(
                      hintText: s.detectiveTopicHint,
                    ),
                  ),
                ])),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.border)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('// ${s.players}',
                        style: const TextStyle(
                            color: BlameColors.mutedDark,
                            fontFamily: 'Courier New',
                            fontSize: 9,
                            letterSpacing: 2)),
                    const SizedBox(height: 6),
                    Text(ctrl.playerNames.join(', '),
                        style: const TextStyle(
                            color: BlameColors.cream,
                            fontFamily: 'Courier New',
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ]),
            ),
            const Spacer(),
            BlamePrimaryButton(
              label: s.startStory,
              onPressed: _topicCtrl.text.trim().isNotEmpty
                  ? () {
                      ctrl.begin(_topicCtrl.text.trim());
                      Navigator.of(context).pop();
                    }
                  : null,
            ),
            const SizedBox(height: 8),
            BlameSecondaryButton(
                label: s.back, onPressed: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}

class _KadiTopicScreen extends StatefulWidget {
  const _KadiTopicScreen();

  @override
  State<_KadiTopicScreen> createState() => _KadiTopicScreenState();
}

class _KadiTopicScreenState extends State<_KadiTopicScreen> {
  final _topicCtrl = TextEditingController();

  @override
  void dispose() {
    _topicCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<LanguageController?>()?.s ?? S.of(AppLanguage.tr);
    final ctrl = context.watch<KadiGameController>();
    return Scaffold(
      backgroundColor: BlameColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              const SizedBox(height: 10),
              Text(
                s.kadiTopicTitle,
                style: const TextStyle(
                  color: BlameColors.cream,
                  fontFamily: 'Courier New',
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 20),
              BlameCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.kadiTopicGuidance,
                      style: const TextStyle(
                        color: BlameColors.mutedDark,
                        fontFamily: 'Courier New',
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _topicCtrl,
                      maxLines: 4,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(hintText: s.kadiTopicHint),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: BlameColors.surface,
                  border: Border.all(color: BlameColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '// ${s.players}',
                      style: const TextStyle(
                        color: BlameColors.mutedDark,
                        fontFamily: 'Courier New',
                        fontSize: 9,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ctrl.playerNames.join(', '),
                      style: const TextStyle(
                        color: BlameColors.cream,
                        fontFamily: 'Courier New',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              BlamePrimaryButton(
                label: s.kadiStartCase,
                onPressed: _topicCtrl.text.trim().isNotEmpty
                    ? () {
                        ctrl.begin(_topicCtrl.text.trim());
                        Navigator.of(context).pop();
                      }
                    : null,
              ),
              const SizedBox(height: 8),
              BlameSecondaryButton(
                label: s.back,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerChip extends StatelessWidget {
  const _PlayerChip({required this.name, required this.onDelete});
  final String name;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    return Container(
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
}

class _ModeCard extends StatelessWidget {
  const _ModeCard(
      {required this.mode,
      required this.selected,
      required this.available,
      required this.playerCount,
      required this.s,
      required this.onTap});
  final GameMode mode;
  final bool selected;
  final bool available;
  final int playerCount;
  final S s;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final requiredPlayers = _requiredPlayersFor(mode.id);
    final scaleCompact = BlameViewport.scaleOf(context) < 0.97;
    final selectedButLocked = selected && !available;
    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = scaleCompact || constraints.maxHeight < 96;
          final ultraCompact = constraints.maxHeight < 84;
          final iconBox = ultraCompact ? 28.0 : (compact ? 32.0 : 38.0);
          final titleSize = ultraCompact ? 12.0 : (compact ? 13.0 : 14.0);
          final descSize = ultraCompact ? 9.5 : (compact ? 10.0 : 11.0);
          final badgeSize = ultraCompact ? 7.0 : (compact ? 8.0 : 9.0);
          final cardPadding = ultraCompact ? 8.0 : (compact ? 10.0 : 14.0);

          return Container(
            padding: EdgeInsets.all(cardPadding),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF2A1215) : BlameColors.surface,
              border: Border.all(
                  color: selected
                      ? BlameColors.red
                      : (available ? BlameColors.border : BlameColors.surface2),
                  width: selected ? 2 : 1.5),
            ),
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Container(
                  width: iconBox,
                  height: iconBox,
                  decoration: BoxDecoration(
                      color: selected
                          ? const Color(0xFF3D1A1E)
                          : (available
                              ? BlameColors.surface2
                              : BlameColors.surface),
                      border:
                          Border.all(color: BlameColors.border, width: 1.5)),
                  child: Icon(_iconFor(mode.id),
                      color: selected
                          ? BlameColors.red
                          : (selectedButLocked
                              ? BlameColors.red.withOpacity(0.82)
                              : (available
                                  ? BlameColors.mutedDark
                                  : BlameColors.mutedDeeper)),
                      size: ultraCompact ? 14 : (compact ? 16 : 18))),
              SizedBox(width: ultraCompact ? 8 : (compact ? 10 : 12)),
              Expanded(
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(_modeTitle(mode, s).toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: selected
                                ? BlameColors.cream
                                : (available
                                    ? BlameColors.cream
                                    : BlameColors.mutedDeeper),
                            fontFamily: 'Courier New',
                            fontSize: titleSize,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1)),
                    SizedBox(height: ultraCompact ? 1 : (compact ? 2 : 4)),
                    Text(_modeDesc(mode, s),
                        maxLines: ultraCompact ? 2 : (compact ? 2 : 3),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: selected
                                ? BlameColors.muted.withOpacity(0.95)
                                : (available
                                    ? BlameColors.muted
                                    : BlameColors.mutedDeeper),
                            fontFamily: 'Courier New',
                            fontSize: descSize,
                            height:
                                ultraCompact ? 1.15 : (compact ? 1.3 : 1.4))),
                    if (!available && !ultraCompact) ...[
                      SizedBox(height: compact ? 2 : 4),
                      Text(s.playersRequired(requiredPlayers),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: BlameColors.mutedDeeper,
                              fontFamily: 'Courier New',
                              fontSize: compact ? 9 : 10,
                              fontStyle: FontStyle.italic)),
                    ],
                  ])),
              SizedBox(width: ultraCompact ? 4 : (compact ? 6 : 8)),
              Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: ultraCompact ? 4 : (compact ? 5 : 6),
                      vertical: 2),
                  decoration: BoxDecoration(
                      border: Border.all(
                          color: available
                              ? BlameColors.red
                              : BlameColors.mutedDeeper,
                          width: 1)),
                  child: Text(
                      available
                          ? s.active
                          : s.playersRequirementBadge(requiredPlayers),
                      style: TextStyle(
                          color: available
                              ? BlameColors.red
                              : BlameColors.mutedDeeper,
                          fontFamily: 'Courier New',
                          fontSize: badgeSize,
                          fontWeight: FontWeight.w700,
                          letterSpacing: ultraCompact ? 1 : 1.2))),
            ]),
          );
        },
      ),
    );
  }

  String _modeTitle(GameMode mode, S s) {
    switch (mode.id) {
      case 'judge':
        return s.modeSuspect;
      case 'detective':
        return s.modeStory;
      case 'kadi':
        return s.modeKadi;
      default:
        return mode.title;
    }
  }

  String _modeDesc(GameMode mode, S s) {
    switch (mode.id) {
      case 'judge':
        return s.modeSuspectDesc;
      case 'detective':
        return s.modeStoryDesc;
      case 'kadi':
        return s.modeKadiDesc;
      default:
        return mode.description;
    }
  }

  IconData _iconFor(String id) {
    switch (id) {
      case 'judge':
        return Icons.gavel;
      case 'detective':
        return Icons.auto_stories;
      case 'kadi':
        return Icons.balance;
      default:
        return Icons.help_outline;
    }
  }

  int _requiredPlayersFor(String id) => switch (id) {
        'detective' => 1,
        'kadi' => 2,
        'judge' => 3,
        _ => 3,
      };
}

class _LangSelector extends StatelessWidget {
  const _LangSelector(
      {required this.current,
      required this.isOpen,
      required this.onTap,
      required this.onSelect});
  final AppLanguage current;
  final bool isOpen;
  final VoidCallback onTap;
  final void Function(AppLanguage) onSelect;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              border: Border.all(color: BlameColors.border, width: 1.5)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(current.label,
                style: const TextStyle(
                    color: BlameColors.cream,
                    fontFamily: 'Courier New',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1)),
            const SizedBox(width: 6),
            Icon(isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: BlameColors.muted, size: 14),
          ]),
        ));
  }
}

class _LangDropdown extends StatelessWidget {
  const _LangDropdown({required this.current, required this.onSelect});
  final AppLanguage current;
  final void Function(AppLanguage) onSelect;
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: BlameColors.surface,
          border: Border.all(color: BlameColors.border, width: 1.5)),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppLanguage.values.map((lang) {
            final isSelected = lang == current;
            return GestureDetector(
                onTap: () => onSelect(lang),
                child: Container(
                    width: 160,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                color: lang != AppLanguage.values.last
                                    ? BlameColors.surface2
                                    : Colors.transparent,
                                width: 1))),
                    child: Row(children: [
                      Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? BlameColors.red
                                  : BlameColors.mutedDeeper)),
                      const SizedBox(width: 10),
                      Text(lang.fullName,
                          style: TextStyle(
                              color: isSelected
                                  ? BlameColors.cream
                                  : BlameColors.muted,
                              fontFamily: 'Courier New',
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.normal)),
                    ])));
          }).toList()),
    );
  }
}
