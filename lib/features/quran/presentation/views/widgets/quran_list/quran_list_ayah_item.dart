import 'package:talqeen/const/constant.dart';
import 'package:talqeen/core/utls/audio_state/audio_cubit.dart';
import 'package:talqeen/core/utls/audio_state/audio_state.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/core/utls/widgets/app_animations.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_state.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/add_book_mark_sheet.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/aya_card.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/aya_details_sheet.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_controller.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/shared_quran_widget.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class QuranListAyahItem extends StatelessWidget {
  final QuranListController controller;
  final int surahNumber;
  final int verseNumber;
  final int pageNumber;
  final Widget ayahWidget;
  final bool isHighlighted;
  final Color highlightColor;
  final QuranCubit cubit;
  final QuranPlayerState playerState;

  const QuranListAyahItem({
    super.key,
    required this.controller,
    required this.surahNumber,
    required this.verseNumber,
    required this.pageNumber,
    required this.ayahWidget,
    required this.isHighlighted,
    required this.highlightColor,
    required this.cubit,
    required this.playerState,
  });

  @override
  Widget build(BuildContext context) {
    final activeAyah = cubit.highlightingCtrl.activeAyah.value;
    final isRecActive = cubit.isRecording && activeAyah == verseNumber;
    final finalHighlighted = isHighlighted || isRecActive;
    final finalColor = isRecActive
        ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.18)
        : highlightColor;

    final isSelected =
        playerState.currentSurahId == surahNumber &&
        playerState.currentVerse == verseNumber;
    final bmIndex = cubit.bookmarks.indexWhere(
      (b) => b.surahNumber == surahNumber && b.verseNumber == verseNumber,
    );
    final isBookmarked = bmIndex != -1;
    final bm = isBookmarked ? cubit.bookmarks[bmIndex] : null;
    final hasNote =
        isBookmarked && bm?.note != null && bm!.note!.trim().isNotEmpty;

    final hasRecorde =
        isBookmarked && bm?.recorde != null && bm!.recorde!.trim().isNotEmpty;

    final hasNoteOrRecorde = hasNote || hasRecorde;
    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, audioState) {
        return Column(
          children: [
            GestureDetector(
              onTap: controller.toggleBottomControls,
              onDoubleTap: () =>
                  controller.onAyahDoubleTap(verseNumber, context),
              onLongPressStart: (details) => controller.handleAyahLongPress(
                context,
                surahNumber,
                verseNumber,
                pageNumber,
                details,
              ),
              child: AyahCard(
                onTadabour: () {
                  context.push(
                    kTadabourRoute,
                    extra: {
                      'pageNumber': pageNumber,
                      'surahNumber': surahNumber,
                      'ayaNumber': verseNumber,
                    },
                  );
                },
                verseNumber: verseNumber,
                othmanicText: '',
                customAyahWidget: ayahWidget,
                isHighlighted: finalHighlighted,
                englishTranslation: cubit.repo.getEnTranslation(
                  surahNumber: surahNumber,
                  ayahNumber: verseNumber,
                ),
                englishTafsir: cubit.repo.getEnTafsir(
                  surahNumber: surahNumber,
                  ayahNumber: verseNumber,
                ),
                highlightColor: finalColor,
                isPlaying: audioState.isPlaying,
                isThisAyahSelected: isSelected,
                isBookmarked: isBookmarked,
                hasNote: hasNote,
                onInfo: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => AyahDetailSheet(
                    surahNumber: surahNumber,
                    verseNumber: verseNumber,
                    repo: cubit.repo,
                  ),
                ),
                onBookmark: () async {
                  if (cubit.isMemorizationSession) {
                    final sessionBookmark = cubit.memorizationSessionBookmarks
                        .where(
                          (b) =>
                              b.surahNumber == surahNumber &&
                              b.verseNumber == verseNumber,
                        )
                        .firstOrNull;

                    if (sessionBookmark != null) {
                      cubit.removeBookmarkFromMemorizationSession(
                        sessionBookmark,
                      );

                      SnackbarHelper.showSuccess(
                        S.of(context).bookmark_removed,
                      );
                    } else {
                      await showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => AddBookmarkSheet(
                          surahNumber: surahNumber,
                          verseNumber: verseNumber,
                        ),
                      );
                    }

                    return;
                  }

                  if (isBookmarked && bm?.id != null) {
                    await cubit.deleteBookmark(bm!.id!);

                    SnackbarHelper.showSuccess(S.of(context).bookmark_removed);
                  } else {
                    await showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => AddBookmarkSheet(
                        surahNumber: surahNumber,
                        verseNumber: verseNumber,
                      ),
                    );
                  }
                },
                onViewNote: hasNoteOrRecorde
                    ? () => SharedQuranWidgets.showNoteDialog(
                        context,
                        bm.note ?? '',
                        recorde: bm.recorde,
                      )
                    : null,
                onCopy: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text: getVerse(
                        surahNumber,
                        verseNumber,
                      ).replaceAll('۩', ''),
                    ),
                  );
                  SnackbarHelper.showSuccess(S.of(context).copied_to_clipboard);
                },
                onTogglePlay: () async {
                  final playerCubit = context.read<QuranPlayerCubit>();
                  if (cubit.isRecording) cubit.stopRecitation();

                  if (isSelected) {
                    audioState.isPlaying
                        ? await playerCubit.pause()
                        : await playerCubit.resume();
                    return;
                  }

                  final reciterId = await cubit.repo.getLastReciterId();
                  final reciter =
                      playerCubit.state.currentReciter ??
                      controller.audios.firstWhere(
                        (e) => e.id == reciterId,
                        orElse: () => controller.audios.first,
                      );

                  controller.showPlayerAndControls();
                  await playerCubit.playVerseSequence(
                    reciter,
                    surahNumber,
                    verseNumber,
                    getVerseCount(surahNumber),
                    fullQuran: false,
                  );
                },
              ),
            ).animateDelayOnly(duration: const Duration(milliseconds: 600)),
            if (verseNumber == getVerseCount(surahNumber))
              const SizedBox(height: 140),
          ],
        );
      },
    );
  }
}
