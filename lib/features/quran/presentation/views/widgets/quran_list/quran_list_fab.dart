import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_state.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_controller.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';

class QuranListFab extends StatelessWidget {
  final QuranListController controller;
  final QuranPlayerState playerState;

  const QuranListFab({
    super.key,
    required this.controller,
    required this.playerState,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final isSheikhActive =
        playerState.currentSurahId != null && playerState.currentVerse != null;
    final shouldShowFab =
        !controller.isRecording &&
        !isSheikhActive &&
        controller.isBottomControlsVisible;

    return AnimatedScale(
      scale: shouldShowFab ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: FloatingActionButton(
        onPressed: () => controller.showRecitationConfig(
          context,
          initialStart: controller.lastSavedAyah > 0
              ? controller.lastSavedAyah
              : 1,
        ),
        backgroundColor: primary,
        tooltip: S.of(context).recitation_mode,
        child: const Icon(Icons.mic, color: Colors.white),
      ),
    );
  }
}
