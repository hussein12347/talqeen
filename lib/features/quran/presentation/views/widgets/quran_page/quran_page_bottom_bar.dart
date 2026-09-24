import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:elda3ia_tour/features/quran/data/models/audio_model.dart';
import 'package:elda3ia_tour/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/SurahAudioPlayer.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/recitation_bottom_bar.dart';

class QuranPageBottomBar extends StatelessWidget {
  final bool isPlayerVisible;
  final List<AudioModel> audios;
  final VoidCallback onStopRecitation;

  const QuranPageBottomBar({
    super.key,
    required this.isPlayerVisible,
    required this.audios,
    required this.onStopRecitation,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 300),
        offset: isPlayerVisible ? Offset.zero : const Offset(0, 1),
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
            SurahAudioPlayer(
              audios: audios,
              isVisible: isPlayerVisible,
            ),
          ],
        ),
      ),
    );
  }
}