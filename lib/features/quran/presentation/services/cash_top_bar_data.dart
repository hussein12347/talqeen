import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

/// بيانات الـ TopBar جاهزة للاستخدام المباشر بدون أي حسابات.
class QuranTopBarData {
  final String surahNameArabic;
  final String surahNameEnglish;
  final int juz;
  final int hizb;          // 0 لو مش موجود
  final int quarterInHizb; // 0 لو مش موجود
  final bool showHizbText;

  const QuranTopBarData({
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.juz,
    required this.hizb,
    required this.quarterInHizb,
    required this.showHizbText,
  });
}

class QuranTopBarCache {
  QuranTopBarCache._();

  static final Map<int, QuranTopBarData> _cache = {};

  /// ينبّه الواجهة لما الكاش يبقى جاهز.
  static final ValueNotifier<bool> ready = ValueNotifier<bool>(false);

  static bool get isInitialized => ready.value;

  static QuranTopBarData? get(int pageNumber) => _cache[pageNumber];

  static Future<void>? _initFuture;

  /// نادِ عليها مرة واحدة من main().
  static Future<void> initialize() {
    if (ready.value) return Future.value();
    return _initFuture ??= _build();
  }

  static Future<void> _build() async {
    // كل الحسابات داخل Isolate منفصل → ما تأثرش على الـ UI thread.
    final data = await Isolate.run(_computeAll);
    _cache
      ..clear()
      ..addAll(data);
    ready.value = true;
  }

  /// ⚠️ لازم تكون top-level أو static عشان تشتغل داخل الـ Isolate.
  static Map<int, QuranTopBarData> _computeAll() {
    final result = <int, QuranTopBarData>{};
    for (int page = 1; page <= 604; page++) {
      result[page] = _computeOne(page);
    }
    return result;
  }

  static QuranTopBarData _computeOne(int pageNumber) {
    final pageData = getPageData(pageNumber);
    final surahNum = pageData[0]['surah'] as int;
    final juz = getJuzNumber(pageData[0]['surah'], pageData[0]['end']);

    final surahNameArabic = 'surah${surahNum.toString().padLeft(3, '0')}';
    final surahNameEnglish = getSurahName(surahNum);

    // فهرسة مرة واحدة للربع بدل indexWhere كل rebuild.
    final quarterIndex = _quarterPageIndex[pageNumber] ?? -1;
    final showHizbText = quarterIndex != -1;

    int hizb = 0;
    int quarterInHizb = 0;
    if (showHizbText) {
      final quarter = quarterIndex + 1;
      hizb = ((quarter - 1) ~/ 4) + 1;
      quarterInHizb = ((quarter - 1) % 4) + 1;
    }

    return QuranTopBarData(
      surahNameArabic: surahNameArabic,
      surahNameEnglish: surahNameEnglish,
      juz: juz,
      hizb: hizb,
      quarterInHizb: quarterInHizb,
      showHizbText: showHizbText,
    );
  }

  /// نبني جدول lookup {pageNumber -> quarterIndex} مرة واحدة داخل الـ isolate.
  static final Map<int, int> _quarterPageIndex = _buildQuarterIndex();

  static Map<int, int> _buildQuarterIndex() {
    final map = <int, int>{};
    for (int i = 0; i < quarters.length; i++) {
      final q = quarters[i];
      final page = getPageNumber(q['surah']!, q['ayah']!);
      map.putIfAbsent(page, () => i);
    }
    return map;
  }
}