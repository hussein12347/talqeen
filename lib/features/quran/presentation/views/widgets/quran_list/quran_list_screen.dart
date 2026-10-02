import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_state.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/lesson_draw/drawing_board.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_ayah_item.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_app_bar.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_bottom_controls.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_controller.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_fab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class QuranListScreen extends StatelessWidget {
  final QuranListController controller;

  const QuranListScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<QuranPlayerCubit, QuranPlayerState>(
      listener: controller.onPlayerStateChanged,
      builder: (context, playerState) {
        return BlocBuilder<QuranCubit, QuranState>(
          builder: (context, _) {
            final cubit = context.read<QuranCubit>();

            return SafeArea(
              top: false,
              child: Stack(
                children: [
                  Scaffold(
                    extendBody: true,
                    appBar: QuranListAppBar(
                      selectedSurah: controller.selectedSurah,
                      onSurahChanged: (value) =>
                          controller.onSurahChanged(value, playerState),
                      onCustomRangeTap: () =>
                          controller.showCustomRange(context),
                    ),
                    bottomNavigationBar: QuranListBottomControls(
                      isVisible: controller.isBottomControlsVisible,
                      audios: controller.audios,
                      isPlayerVisible: controller.isPlayerVisible,
                      onStopRecitation: controller.onStopRecitation,
                    ),
                    body: QuranSurahListView(
                      surahNumber: controller.selectedSurah,
                      highlights: controller.highlightsFor(cubit),
                      wordHighlights: controller.wordHighlightBuilder.build(
                        cubit,
                      ),
                      itemScrollController: controller.itemScrollController,
                      itemPositionsListener: controller.itemPositionsListener,
                      isTajweed: cubit.isReadingTajweed,
                      isDarkMode: isDark,
                      onWordTap: (surah, verse, wordIndex, wordText) =>
                          controller.onWordTap(
                            context,
                            surah,
                            verse,
                            wordIndex,
                            wordText,
                          ),
                      ayahBuilder:
                          (
                            ctx,
                            surah,
                            verse,
                            page,
                            ayahWidget,
                            isHighlighted,
                            color,
                          ) {
                            return QuranListAyahItem(
                              controller: controller,
                              surahNumber: surah,
                              verseNumber: verse,
                              pageNumber: page,
                              ayahWidget: ayahWidget,
                              isHighlighted: isHighlighted,
                              highlightColor: color,
                              cubit: cubit,
                              playerState: playerState,
                            );
                          },
                    ),
                    floatingActionButton: QuranListFab(
                      controller: controller,
                      playerState: playerState,
                    ),
                  ),
                  if (cubit.isMemorizationSession) const QuranDrawingBoard(),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
