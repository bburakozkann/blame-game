import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/game_controller.dart';
import '../core/game_step.dart';
import '../detective/detective_game_controller.dart';
import '../kadi/kadi_game_controller.dart';
import 'adaptive.dart';
import 'screens/detective_screen.dart';
import 'screens/final_screen.dart';
import 'screens/gameplay_screen.dart';
import 'screens/kadi_screen.dart';
import 'screens/player_setup_screen.dart';
import 'screens/role_reveal_screen.dart';
import 'theme.dart';

class BlameApp extends StatelessWidget {
  const BlameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BLAME!',
      theme: BlameTheme.theme,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final size = media.size;
        final widthScale = size.width / 390;
        final heightScale = size.height / 844;
        final scale = widthScale < 1.0 || heightScale < 1.0
            ? widthScale.clamp(0.88, 1.0) < heightScale.clamp(0.88, 1.0)
                ? widthScale.clamp(0.88, 1.0)
                : heightScale.clamp(0.88, 1.0)
            : 1.0;
        return BlameViewport(
          scale: scale,
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              fontFamily: 'Courier New',
              fontFamilyFallback: ['Courier', 'monospace'],
              color: BlameColors.cream,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: const _LaunchShell(),
    );
  }
}

class _LaunchShell extends StatefulWidget {
  const _LaunchShell();

  @override
  State<_LaunchShell> createState() => _LaunchShellState();
}

class _LaunchShellState extends State<_LaunchShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulseScale;
  late final Animation<double> _pulseOpacity;
  Timer? _timer;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseScale = Tween<double>(begin: 0.94, end: 1.04).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _pulseOpacity = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _timer = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final logoSize = (screenWidth * 0.36).clamp(132.0, 180.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(
          color: BlameColors.bg,
          child: BlameRouter(),
        ),
        IgnorePointer(
          ignoring: !_showSplash,
          child: AnimatedOpacity(
            opacity: _showSplash ? 1 : 0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
            child: ColoredBox(
              color: BlameColors.bg,
              child: SafeArea(
                child: Center(
                  child: FadeTransition(
                    opacity: _pulseOpacity,
                    child: ScaleTransition(
                      scale: _pulseScale,
                      child: SizedBox(
                        width: logoSize,
                        height: logoSize,
                        child: Image.asset(
                          'assets/branding/blame_app_icon.png',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BlameRouter extends StatelessWidget {
  const BlameRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final step = context.watch<GameController>().step;
    final detectiveController = context.watch<DetectiveGameController?>();
    final detectiveStep = detectiveController?.step ?? GameStep.detectiveSetup;
    final kadiController = context.watch<KadiGameController?>();
    final kadiStep = kadiController?.step ?? GameStep.kadiSetup;

    if (detectiveStep != GameStep.detectiveSetup ||
        (detectiveController?.playerNames.isNotEmpty ?? false)) {
      if (detectiveStep != GameStep.detectiveSetup) {
        return const DetectiveScreen();
      }
    }

    if (kadiStep != GameStep.kadiSetup ||
        (kadiController?.playerNames.isNotEmpty ?? false)) {
      if (kadiStep != GameStep.kadiSetup) {
        return const KadiScreen();
      }
    }

    return switch (step) {
      GameStep.setupPlayers => const PlayerSetupScreen(),
      GameStep.modeSelection => const PlayerSetupScreen(),
      GameStep.roleRevealIntro ||
      GameStep.roleRevealPrivate =>
        const RoleRevealScreen(),
      GameStep.phaseStory ||
      GameStep.discussion ||
      GameStep.writtenInput ||
      GameStep.aiAnalysis =>
        const GameplayScreen(),
      GameStep.finalDecision ||
      GameStep.finalReveal ||
      GameStep.finished =>
        const FinalScreen(),
      _ => const PlayerSetupScreen(),
    };
  }
}
