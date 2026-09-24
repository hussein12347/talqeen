import 'dart:convert';

import 'package:elda3ia_tour/const/resource.dart';
import 'package:elda3ia_tour/core/services/local_storage_helper.dart';
import 'package:elda3ia_tour/core/utls/data_base/my_sql_database.dart';
import 'package:elda3ia_tour/core/utls/functions/is_arabic.dart';
import 'package:elda3ia_tour/features/quran/data/models/tadabour_model.dart';
import 'package:elda3ia_tour/features/quran/data/repos/quran_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../../../const/constant.dart';
import '../data/ar_tafsir_data.dart';
import '../data/en_tafsir_data.dart';
import '../data/translate.dart';
import '../models/book_mark_model.dart';
import '../models/error_bookmark_model.dart';

class QuranRepoImpl implements QuranRepo {
  final MySqlDataBase _sql = MySqlDataBase();

  @override
  String getTafsirText(int surah, int verse) {
    try {
      final result = tafsir.firstWhere(
        (element) =>
            element['number'] == surah.toString() &&
            element['aya'] == verse.toString(),
        orElse: () => {'text': 'التفسير غير متوفر حالياً.'},
      );
      return result['text']!;
    } catch (e) {
      return 'حدث خطأ أثناء تحميل التفسير.';
    }
  }

  @override
  String getEnTafsir({required int surahNumber, required int ayahNumber}) {
    try {
      return enTafsir[surahNumber - 1][ayahNumber - 1];
    } catch (e) {
      return "Tafsir not found";
    }
  }

  @override
  String getEnTranslation({required int surahNumber, required int ayahNumber}) {
    try {
      final surah = translateQuran[surahNumber.toString()];
      return surah[ayahNumber - 1]["text"];
    } catch (e) {
      return "Translation not found";
    }
  }

  @override
  Future<bool> addBookmark(BookMarkModel bookmark) async {
    try {
      return await _sql.insert(
        tableName: kBookmarksTableName,
        values: bookmark.toMap(),
      );
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> deleteBookmark(int id) async {
    try {
      return await _sql.delete(
        tableName: kBookmarksTableName,
        id: id,
        ColumnIDName: 'id',
      );
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<BookMarkModel>> getAllBookmarks() async {
    try {
      final List<Map<String, dynamic>> result = await _sql.selectUsingQuery(
        query:
            'SELECT * FROM $kBookmarksTableName ORDER BY $kCreatedAtColumn DESC',
      );
      return result.map((map) => BookMarkModel.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<bool> addOrUpdateErrorBookmark(ErrorBookmarkModel error) async {
    try {
      final db = await _sql.getDatabase();
      final existing = await db!.query(
        kErrorsTableName,
        where:
            '$kSurahNumberColumn = ? AND $kVerseNumberColumn = ? AND $kWordIndexColumn = ?',
        whereArgs: [error.surahNumber, error.verseNumber, error.wordIndex],
      );

      if (existing.isNotEmpty) {
        return await _sql.update(
          tableName: kErrorsTableName,
          ColumnIDName: 'id',
          id: existing.first['id'] as int,
          values: error.toMap(),
        );
      } else {
        return await _sql.insert(
          tableName: kErrorsTableName,
          values: error.toMap(),
        );
      }
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> deleteErrorBookmark(int id) async {
    try {
      return await _sql.delete(
        tableName: kErrorsTableName,
        id: id,
        ColumnIDName: 'id',
      );
    } catch (e) {
      return false;
    }
  }

  @override
  Future<List<ErrorBookmarkModel>> getAllErrorBookmarks() async {
    try {
      final List<Map<String, dynamic>> result = await _sql.selectUsingQuery(
        query:
            'SELECT * FROM $kErrorsTableName ORDER BY $kCreatedAtColumn DESC',
      );
      return result.map((map) => ErrorBookmarkModel.fromMap(map)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> searchInTranslationAndTafsir(
    String query,
  ) async {
    List<Map<String, dynamic>> results = [];
    String lowerQuery = query.toLowerCase();
    if (lowerQuery.trim().isEmpty) return results;

    try {
      translateQuran.forEach((surahKey, ayahs) {
        int surahNum = int.tryParse(surahKey) ?? 0;
        for (int i = 0; i < ayahs.length; i++) {
          String text = ayahs[i]['text'] ?? '';
          if (text.toLowerCase().contains(lowerQuery)) {
            results.add({
              'sora': surahNum,
              'aya_no': i + 1,
              'type': 'translation',
              'text': text,
            });
          }
        }
      });
    } catch (e) {}
    return results;
  }

  @override
  Future<int?> getLastPage() => LocalStorageHelper.getLastPage();

  @override
  Future<int?> getLastSurah() => LocalStorageHelper.getLastSurah();

  @override
  Future<int?> getLastAyah() => LocalStorageHelper.getLastAyah();

  @override
  Future<bool?> getIsMushafMode() => LocalStorageHelper.getIsMushafMode();

  @override
  Future<bool?> getIsReadingTajweed() =>
      LocalStorageHelper.getIsReadingTajweed();

  @override
  Future<String?> getLastReciterId() => LocalStorageHelper.getLastReciterId();

  @override
  Future<void> saveLastPage(int page) => LocalStorageHelper.saveLastPage(page);

  @override
  Future<void> saveLastSurah(int surah) =>
      LocalStorageHelper.saveLastSurah(surah);

  @override
  Future<void> saveLastAyah(int ayah) => LocalStorageHelper.saveLastAyah(ayah);

  @override
  Future<void> saveIsMushafMode(bool isMushaf) =>
      LocalStorageHelper.saveIsMushafMode(isMushaf);

  @override
  Future<void> saveIsReadingTajweed(bool isTajweed) =>
      LocalStorageHelper.saveIsReadingTajweed(isTajweed);

  @override
  Future<List<TadabourModel>> getTadabourByPage(int pageNumber) async {
    try {
      final bool isAr = LanguageHelper.isArabic();

      final dynamic decoded = jsonDecode(
        await rootBundle.loadString(R.assetsJsonTadabour8Json),
      );

      final String key = isAr ? 'tadbour_ar' : 'tadbour_en';

      final List<dynamic> rawEntries = decoded is Map && decoded[key] is List
          ? decoded[key] as List<dynamic>
          : const [];

      final tadabourList = rawEntries
          .map((entry) {
            final map = Map<String, dynamic>.from(entry as Map);

            final pageValue = map['page_number'] ?? map['pageNumber'];
            final int actualPage = pageValue is int
                ? pageValue
                : int.tryParse(pageValue?.toString() ?? '') ?? 0;

            return TadabourModel.fromJson({...map, 'page_number': actualPage});
          })
          .where((tadabour) => tadabour.pageNumber == pageNumber)
          .toList();

      return tadabourList;
    } catch (e) {
      debugPrint('Error in Repository: $e');
      return [];
    }
  }
}
