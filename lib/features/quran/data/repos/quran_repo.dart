import 'package:elda3ia_tour/features/quran/data/models/tadabour_model.dart';

import '../models/book_mark_model.dart';
import '../models/error_bookmark_model.dart';

abstract class QuranRepo {
  String getTafsirText(int surah, int verse);
  String getEnTafsir({
    required int surahNumber,
    required int ayahNumber,
  });
  String getEnTranslation({
    required int surahNumber,
    required int ayahNumber,
  });
  Future<bool> addBookmark(BookMarkModel bookmark);
  Future<bool> deleteBookmark(int id);
  Future<List<Map<String, dynamic>>> searchInTranslationAndTafsir(String query);
  Future<List<BookMarkModel>> getAllBookmarks();
  Future<bool> addOrUpdateErrorBookmark(ErrorBookmarkModel error);
  Future<bool> deleteErrorBookmark(int id);
  Future<List<ErrorBookmarkModel>> getAllErrorBookmarks();
  Future<int?> getLastPage();
  Future<int?> getLastSurah();
  Future<int?> getLastAyah();
  Future<bool?> getIsMushafMode();
  Future<bool?> getIsReadingTajweed();
  Future<String?> getLastReciterId();
  Future<void> saveLastPage(int page);
  Future<void> saveLastSurah(int surah);
  Future<void> saveLastAyah(int ayah);
  Future<void> saveIsMushafMode(bool isMushaf);
  Future<void> saveIsReadingTajweed(bool isTajweed);
  Future<List<TadabourModel>> getTadabourByPage(int pageNumber);
}