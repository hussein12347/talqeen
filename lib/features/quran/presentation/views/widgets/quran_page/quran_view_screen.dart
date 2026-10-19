import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_state.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/lesson_draw/drawing_board.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_page/quran_page_body.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_page/quran_page_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'quran_keyboard_navigation.dart';
import 'desktop_exit_button.dart';
import 'quran_view_controller.dart';

class QuranViewScreen extends StatelessWidget {
  final QuranViewController controller;
  final bool isDark;
  final bool isWindows;
  final List<HighlightVerse> combinedHighlights;

  const QuranViewScreen({
    super.key,
    required this.controller,
    required this.isDark,
    required this.isWindows,
    required this.combinedHighlights,
  });

  @override
  Widget build(BuildContext context) {
    return QuranKeyboardNavigation(
      pageController: controller.pageController,
      child: BlocConsumer<QuranPlayerCubit, QuranPlayerState>(
        listener: (context, state) {
          controller.onPlayerStateChanged(state);
        },
        builder: (context, state) {
          return BlocBuilder<QuranCubit, QuranState>(
            builder: (context, state) {
              return MouseRegion(
                onHover: isWindows
                    ? (event) => controller.onMouseMovement(context, event)
                    : null,
                child: Stack(
                  children: [
                    MediaQuery(
                      data: MediaQuery.of(
                        context,
                      ).copyWith(textScaler: TextScaler.noScaling),
                      child: Scaffold(
                        extendBody: true,
                        resizeToAvoidBottomInset: false,
                        bottomNavigationBar: QuranPageBottomBar(
                          isPlayerVisible: controller.isPlayerVisible,
                          audios: controller.audioList,
                          onStopRecitation: controller.onStopRecitation,
                        ),
                        body: BlocBuilder<QuranCubit, QuranState>(
                          builder: (context, _) {
                            return QuranPageBody(
                              pageController: controller.pageController,
                              isDarkMode: isDark,
                            
                              combinedHighlights: combinedHighlights,
                              wordHighlights: controller.wordHighlightBuilder
                                  .build(controller.quranCubit),
                              onWordTap:
                                  (surah, verse, wordIndex, wordText) async {
                                    await controller.onWordTap(
                                      context,
                                      surah,
                                      verse,
                                      wordIndex,
                                      wordText,
                                    );
                                  },
                              onTapTogglePlayer: controller.onTapTogglePlayer,
                              onPageChanged: controller.onPageChanged,
                              onLongPress: (surah, verse, details) {
                                controller.handleAyahLongPress(
                                  context,
                                  surah,
                                  verse,
                                  details,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),

                    if (context.read<QuranCubit>().isMemorizationSession)
                      QuranDrawingBoard(),
                    if (isWindows)
                      DesktopExitButton(show: controller.showDesktopExitButton),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
