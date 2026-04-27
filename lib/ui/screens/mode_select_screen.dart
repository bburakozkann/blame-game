import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/game_controller.dart';
import '../../modes/game_mode.dart';
import '../widgets/case_file_panel.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Gizli Dosya Secimi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const CaseFilePanel(
              stamp: 'TOP SECRET',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Vaka aciliyor.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  SizedBox(height: 8),
                  Text('Bir mod sec. Sonra telefonu sirayla herkese ver. Kimse baskasinin rolune bakmasin. Guven zaten fazla abartiliyor.'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final mode in availableModes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton(
                  onPressed: () => controller.startGame(
                    mode: mode,
                    names: controller.pendingPlayerNames,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(mode.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(mode.description),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
