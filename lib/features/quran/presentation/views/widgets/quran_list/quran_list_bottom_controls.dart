import 'package:talqeen/features/quran/data/models/audio_model.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/SurahAudioPlayer.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/recitation_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuranListBottomControls extends StatelessWidget {
  final bool isVisible;
  final List<AudioModel> audios;
  final bool isPlayerVisible;
  final VoidCallback onStopRecitation;

  const QuranListBottomControls({
    super.key,
    required this.isVisible,
    required this.audios,
    required this.isPlayerVisible,
    required this.onStopRecitation,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !isVisible,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 300),
        offset: isVisible ? Offset.zero : const Offset(0, 1),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlocBuilder<QuranCubit, QuranState>(
              builder: (context, _) {
                final cubit = context.read<QuranCubit>();
                if (!cubit.isRecording) return const SizedBox.shrink();
                return RecitationBottomBar(
                  cubit: cubit,
                  primary: Theme.of(context).colorScheme.primary,
                  onStopRecitation: onStopRecitation,
                );
              },
            ),
            SurahAudioPlayer(audios: audios, isVisible: isPlayerVisible),
          ],
        ),
      ),
    );
  }
}
