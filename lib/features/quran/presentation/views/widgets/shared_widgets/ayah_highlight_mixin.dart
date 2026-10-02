// features/quran/presentation/views/widgets/shared/ayah_highlight_mixin.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';

mixin AyahHighlightMixin<T extends StatefulWidget> on State<T> {
  List<HighlightVerse> highlightsList = [];
  Timer? _highlightTimer;

  void setTemporaryHighlight(
    int surah,
    int verse, {
    Duration duration = const Duration(seconds: 3),
  }) {
    final page = getPageNumber(surah, verse);
    setState(() {
      highlightsList = [
        HighlightVerse(
          surah: surah,
          verseNumber: verse,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4),
          page: page,
        ),
      ];
    });

    _highlightTimer?.cancel();
    _highlightTimer = Timer(duration, () {
      if (mounted) setState(() => highlightsList = []);
    });
  }

  void setPlayingHighlight(int surah, int verse) {
    final page = getPageNumber(surah, verse);
    setState(() {
      highlightsList = [
        HighlightVerse(
          surah: surah,
          verseNumber: verse,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          page: page,
        ),
      ];
    });
  }

  void clearHighlights() {
    setState(() => highlightsList = []);
  }

  List<HighlightVerse> buildCombinedHighlights(
    QuranCubit cubit, {
    int? recitingSurah,
  }) {
    final List<HighlightVerse> combined = [];

    for (final bookmark in cubit.bookmarks) {
      combined.add(
        HighlightVerse(
          surah: bookmark.surahNumber,
          verseNumber: bookmark.verseNumber,
          color: Color(bookmark.colorValue).withValues(alpha: 0.25),
          page: getPageNumber(bookmark.surahNumber, bookmark.verseNumber),
        ),
      );
    }

    for (final temp in highlightsList) {
      final exists = combined.any(
        (h) => h.surah == temp.surah && h.verseNumber == temp.verseNumber,
      );
      if (!exists) {
        combined.add(temp);
      }
    }

    final activeAyah = cubit.highlightingCtrl.activeAyah.value;
    if (cubit.isRecording && activeAyah != null && recitingSurah != null) {
      combined.removeWhere(
        (h) => h.surah == recitingSurah && h.verseNumber == activeAyah,
      );

      combined.add(
        HighlightVerse(
          surah: recitingSurah,
          verseNumber: activeAyah,
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
          page: getPageNumber(recitingSurah, activeAyah),
        ),
      );
    }

    return combined;
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }
}
