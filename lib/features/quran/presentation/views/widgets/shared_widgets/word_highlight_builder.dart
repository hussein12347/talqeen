// features/quran/presentation/views/widgets/shared/word_highlight_builder.dart

import 'package:flutter/material.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:qcf_quran_plus/src/data/quran_data.dart';

class WordHighlightBuilder {
  final Map<int, int> _ayahWordCounts = {};
  final List<WordHighlight> _hiddenHighlightsCache = [];
  int? _currentSurah;

  void precalc(int surah) {
    if (_currentSurah == surah) return;
    _currentSurah = surah;
    _ayahWordCounts.clear();
    _hiddenHighlightsCache.clear();

    final nonWordRegex = RegExp(
      r'^[\d٠-٩۩۞ۤ\u06D6-\u06DC\u06DE\u06E4\u06E9]+$',
    );
    final ayahs = quran.where((a) => a['sora'] == surah).toList();

    for (final a in ayahs) {
      final v = a['aya_no'] as int;
      final text = a['aya_text'].toString().replaceAll('\n', ' ').trim();
      final count = text
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty && !nonWordRegex.hasMatch(w))
          .length;

      _ayahWordCounts[v] = count;
      for (int i = 0; i < count; i++) {
        _hiddenHighlightsCache.add(
          WordHighlight(
            surah: surah,
            verseNumber: v,
            wordIndex: i,
            textColor: Colors.transparent,
          ),
        );
      }
    }
  }

  List<WordHighlight> build(QuranCubit cubit) {
    final map = <String, WordHighlight>{};

    // Error bookmarks
    for (final err in cubit.errorBookmarks) {
      map['${err.surahNumber}-${err.verseNumber}-${err.wordIndex}'] =
          WordHighlight(
            surah: err.surahNumber,
            verseNumber: err.verseNumber,
            wordIndex: err.wordIndex,
            backgroundColor: Color(err.color).withValues(alpha: 0.5),
            textColor: null,
          );
    }

    if (!cubit.isRecording) return map.values.toList();

    final ctrl = cubit.highlightingCtrl;
    if (cubit.hideWords) {
      for (final h in _hiddenHighlightsCache) {
        map['${h.surah}-${h.verseNumber}-${h.wordIndex}'] = h;
      }
    }

    final upToAyah = ctrl.activeAyah.value ?? 0;
    final currentSurah = _currentSurah!;

    for (final entry in _ayahWordCounts.entries) {
      final verse = entry.key;
      if (verse > upToAyah && !ctrl.completedAyahs.contains(verse)) continue;

      final wordCount = entry.value;
      for (int w = 0; w < wordCount; w++) {
        Color? bg;
        if (ctrl.isWordRed(verse, w)) {
          bg = Colors.red.withValues(alpha: 0.45);
        } else if (ctrl.isWordYellow(verse, w)) {
          bg = Colors.amber.withValues(alpha: 0.45);
        } else if (ctrl.isWordGreen(verse, w) || ctrl.isWordNeutral(verse, w)) {
          bg = Colors.green.withValues(alpha: 0.45);
        }
        if (bg == null) continue;

        map['$currentSurah-$verse-$w'] = WordHighlight(
          surah: currentSurah,
          verseNumber: verse,
          wordIndex: w,
          backgroundColor: bg,
          textColor: null,
        );
      }
    }
    return map.values.toList();
  }

  int getWordCount(int verse) => _ayahWordCounts[verse] ?? 0;
}
