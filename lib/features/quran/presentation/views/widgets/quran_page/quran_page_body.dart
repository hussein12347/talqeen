import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:elda3ia_tour/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/quran_top_bar.dart';

import '../../../../../../core/utls/widgets/app_animations.dart';

class QuranPageBody extends StatelessWidget {
  final PageController pageController;
  final bool isDarkMode;
  final List<HighlightVerse> combinedHighlights;
  final List<WordHighlight> wordHighlights;
  final Function(int surah, int verse, int wordIndex, String wordText) onWordTap;
  final void Function(int, int, LongPressStartDetails)? onLongPress;
  final Function(int pageIndex) onPageChanged;
  final VoidCallback onTapTogglePlayer;

  const QuranPageBody({
    super.key,
    required this.pageController,
    required this.isDarkMode,
    required this.combinedHighlights,
    required this.wordHighlights,
    required this.onWordTap,
    required this.onLongPress,
    required this.onPageChanged,
    required this.onTapTogglePlayer,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapTogglePlayer,
      behavior: HitTestBehavior.translucent,
      child: SafeArea(
        bottom: false,
        child: QuranPageView(
          pageController: pageController,
          isDarkMode: isDarkMode,
          isTajweed: context.read<QuranCubit>().isReadingTajweed,
          enableTwoPageLayout: !(Platform.isAndroid || Platform.isIOS),
          highlights: combinedHighlights,
          pageHeaderBuilder: (context, pageIndex) {
            return QuranTopBarWidget(
              pageController: pageController,
              pageNumber: pageIndex,
            );
          },
          wordHighlights: wordHighlights,
          onWordTap: onWordTap,
          onLongPress: onLongPress,
          onPageChanged: onPageChanged,
        ).animateDelayOnly(duration: const Duration(milliseconds: 600)),
      ),
    );
  }
}