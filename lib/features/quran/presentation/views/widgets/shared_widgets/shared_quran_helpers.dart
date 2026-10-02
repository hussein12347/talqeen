import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/shared_quran_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:talqeen/const/constant.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/features/quran/data/models/audio_model.dart';
import 'package:talqeen/features/quran/data/models/book_mark_model.dart';

import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/add_book_mark_sheet.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/aya_details_sheet.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/custom_range_selection_sheet.dart';
import 'package:talqeen/generated/l10n.dart';

class QuranActionHelpers {
  static Future<void> handleAyahMenuAction({
    required BuildContext context,
    required String actionValue,
    required int surahNumber,
    required int verseNumber,
    required QuranCubit quranCubit,
    required QuranPlayerCubit playerCubit,
    required List<AudioModel> audios,
    required VoidCallback onShowPlayer,
    required VoidCallback onRecite,
    BookMarkModel? existingBookmark,
  }) async {
    final s = S.of(context);

    if (actionValue == 'recite') {
      onRecite();
      return;
    }

    if (actionValue == 'add_bookmark') {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => AddBookmarkSheet(
          surahNumber: surahNumber,
          verseNumber: verseNumber,
        ),
      );
      return;
    }
    if (actionValue == 'remove_bookmark' && existingBookmark != null) {
      if (quranCubit.isMemorizationSession) {
        quranCubit.removeBookmarkFromMemorizationSession(existingBookmark);
      } else if (existingBookmark.id != null) {
        await quranCubit.deleteBookmark(existingBookmark.id!);
      }

      SnackbarHelper.showSuccess(s.bookmark_removed);

      return;
    }
    if (actionValue == 'view_note') {
      final note = existingBookmark?.note ?? '';
      final recorde = existingBookmark?.recorde;

      final hasNote = note.trim().isNotEmpty;

      final hasRecorde = recorde != null && recorde.trim().isNotEmpty;

      if (!hasNote && !hasRecorde) {
        return;
      }

      SharedQuranWidgets.showNoteDialog(context, note, recorde: recorde);

      return;
    }

    if (actionValue == 'tafsir') {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => AyahDetailSheet(
          surahNumber: surahNumber,
          verseNumber: verseNumber,
          repo: quranCubit.repo,
        ),
      );
      return;
    }

    if (actionValue == 'memorization_session') {
      quranCubit.toggleMemorizationSession();
      return;
    }

    if (actionValue == 'copy') {
      await Clipboard.setData(
        ClipboardData(
          text: getVerse(surahNumber, verseNumber).replaceAll('۩', ''),
        ),
      );
      SnackbarHelper.showSuccess(s.copied_to_clipboard);
      return;
    }

    if (actionValue == 'tadabour') {
      context.push(
        kTadabourRoute,
        extra: {
          'pageNumber': getPageNumber(surahNumber, verseNumber),
          'surahNumber': surahNumber,
          'ayaNumber': verseNumber,
        },
      );
      return;
    }

    if (actionValue == 'play_custom') {
      if (quranCubit.isRecording) quranCubit.stopRecitation();
      await showCustomRangeSheet(
        context,
        surahNumber,
        verseNumber,
        audios,
        onShowPlayer,
      );
      return;
    }

    if (['play_single', 'play_to_end', 'play_full'].contains(actionValue)) {
      if (quranCubit.isRecording) quranCubit.stopRecitation();
      onShowPlayer();

      final reciterId = await quranCubit.repo.getLastReciterId();
      final reciter =
          playerCubit.state.currentReciter ??
          audios.firstWhere(
            (e) => e.id == reciterId,
            orElse: () => audios.first,
          );

      if (actionValue == 'play_single') {
        await playerCubit.playSingleVerse(reciter, surahNumber, verseNumber);
      } else if (actionValue == 'play_to_end') {
        await playerCubit.playVerseSequence(
          reciter,
          surahNumber,
          verseNumber,
          getVerseCount(surahNumber),
          fullQuran: false,
        );
      } else if (actionValue == 'play_full') {
        await playerCubit.playVerseSequence(
          reciter,
          surahNumber,
          verseNumber,
          getVerseCount(surahNumber),
          fullQuran: true,
        );
      }
    }
  }

  static Future<void> showCustomRangeSheet(
    BuildContext context,
    int surah,
    int verse,
    List<AudioModel> audios,
    VoidCallback onShowPlayer,
  ) async {
    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: CustomRangeSelectionSheet(
          initialSurah: surah,
          initialVerse: verse,
        ),
      ),
    );

    if (result != null) {
      onShowPlayer();
      final quranCubit = context.read<QuranCubit>();
      final playerCubit = context.read<QuranPlayerCubit>();

      final reciterId = await quranCubit.repo.getLastReciterId();
      final reciter =
          playerCubit.state.currentReciter ??
          audios.firstWhere(
            (e) => e.id == reciterId,
            orElse: () => audios.first,
          );

      await playerCubit.playVerseRange(
        reciter,
        result['startSurah']!,
        result['startVerse']!,
        result['endSurah']!,
        result['endVerse']!,
        verseRepeat: result['verseRepeat'] ?? 1,
        rangeRepeat: result['rangeRepeat'] ?? 1,
        gap: Duration(seconds: result['gapSeconds'] ?? 0),
        timerMinutes: result['timerMinutes'] ?? 0,
      );
    }
  }
}
