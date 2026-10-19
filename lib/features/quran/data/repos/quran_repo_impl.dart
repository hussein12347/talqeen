import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:talqeen/const/resource.dart';
import 'package:talqeen/core/services/local_storage_helper.dart';
import 'package:talqeen/core/utls/data_base/my_sql_database.dart';
import 'package:talqeen/core/utls/functions/is_arabic.dart';
import 'package:talqeen/features/quran/data/models/tadabour_model.dart';
import 'package:talqeen/features/quran/data/repos/quran_repo.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../const/constant.dart';
import '../data/ar_tafsir_data.dart';
import '../data/en_tafsir_data.dart';
import '../data/translate.dart';
import '../models/book_mark_model.dart';
import '../models/error_bookmark_model.dart';

class QuranRepoImpl implements QuranRepo {
  final MySqlDataBase _sql = MySqlDataBase();

  Future<void> _deleteRecordeFileIfUnused(String? recorde) async {
    if (recorde == null || recorde.trim().isEmpty) {
      return;
    }

    try {
      final path = recorde.trim();

      final db = await _sql.getDatabase();

      final bookmarkReference = await db!.query(
        kBookmarksTableName,
        columns: ['id'],
        where: '$kRecordeColumn = ?',
        whereArgs: [path],
        limit: 1,
      );

      if (bookmarkReference.isNotEmpty) {
        return;
      }

      final errorReference = await db.query(
        kErrorsTableName,
        columns: ['id'],
        where: '$kRecordeColumn = ?',
        whereArgs: [path],
        limit: 1,
      );

      if (errorReference.isNotEmpty) {
        return;
      }

      final file = File(path);

      if (await file.exists()) {
        await file.delete();

        debugPrint('RECORDE FILE DELETED: $path');
      }
    } catch (e, stackTrace) {
      debugPrint('RECORDE FILE DELETE ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);
    }
  }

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
      return 'Tafsir not found';
    }
  }

  @override
  String getEnTranslation({required int surahNumber, required int ayahNumber}) {
    try {
      final surah = translateQuran[surahNumber.toString()];

      return surah[ayahNumber - 1]['text'];
    } catch (e) {
      return 'Translation not found';
    }
  }

  @override
  Future<int> addBookmark(BookMarkModel bookmark) async {
    try {
      final db = await _sql.getDatabase();

      final existing = await db!.query(
        kBookmarksTableName,
        where:
            '$kSurahNumberColumn = ? AND '
            '$kVerseNumberColumn = ?',
        whereArgs: [bookmark.surahNumber, bookmark.verseNumber],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final existingId = existing.first['id'] as int;

        final oldRecorde = existing.first[kRecordeColumn] as String?;

        final newRecorde = bookmark.recorde;

        final map = Map<String, dynamic>.from(bookmark.toMap());

        // لا نسمح للـ id الموجود داخل الملف
        // بتغيير الـ id المحلي.
        map.remove('id');

        final updated = await _sql.update(
          tableName: kBookmarksTableName,
          ColumnIDName: 'id',
          id: existingId,
          values: map,
        );

        if (updated && oldRecorde != null && oldRecorde != newRecorde) {
          await _deleteRecordeFileIfUnused(oldRecorde);
        }

        return existingId;
      }

      final map = Map<String, dynamic>.from(bookmark.toMap());

      // سجل جديد = قاعدة البيانات هي التي تولد الـ id.
      map.remove('id');

      return await _sql.insertReturnedId(
        tableName: kBookmarksTableName,
        values: map,
      );
    } catch (e, stackTrace) {
      debugPrint('ADD BOOKMARK ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return -1;
    }
  }

  @override
  Future<bool> deleteBookmark(int id) async {
    try {
      final db = await _sql.getDatabase();

      final result = await db!.query(
        kBookmarksTableName,
        columns: [kRecordeColumn],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      String? recorde;

      if (result.isNotEmpty) {
        recorde = result.first[kRecordeColumn] as String?;
      }

      final deleted = await _sql.delete(
        tableName: kBookmarksTableName,
        id: id,
        ColumnIDName: 'id',
      );

      if (!deleted) {
        return false;
      }

      await _deleteRecordeFileIfUnused(recorde);

      return true;
    } catch (e, stackTrace) {
      debugPrint('DELETE BOOKMARK ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return false;
    }
  }

  @override
  Future<List<BookMarkModel>> getAllBookmarks() async {
    try {
      final result = await _sql.selectUsingQuery(
        query:
            'SELECT * FROM $kBookmarksTableName '
            'ORDER BY $kCreatedAtColumn DESC',
      );

      return result.map((map) => BookMarkModel.fromMap(map)).toList();
    } catch (e, stackTrace) {
      debugPrint('GET ALL BOOKMARKS ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return [];
    }
  }

  @override
  Future<int> addOrUpdateErrorBookmark(ErrorBookmarkModel error) async {
    try {
      final db = await _sql.getDatabase();

      late final List<Map<String, dynamic>> existing;

      // خطأ على مستوى كلمة محددة:
      // نبحث عن نفس السورة + نفس الآية + نفس الكلمة
      existing = await db!.query(
        kErrorsTableName,
        where:
            '$kSurahNumberColumn = ? AND '
            '$kVerseNumberColumn = ? AND '
            '$kWordIndexColumn = ?',
        whereArgs: [error.surahNumber, error.verseNumber, error.wordIndex],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final existingId = existing.first['id'] as int;

        final oldRecorde = existing.first[kRecordeColumn] as String?;

        final newRecorde = error.recorde;

        final map = Map<String, dynamic>.from(error.toMap());

        // مهم جدًا:
        // الـ id القادم من الملف لا يهمنا.
        // نحتفظ بـ id الموجود في قاعدة البيانات.
        map.remove('id');

        final updated = await _sql.update(
          tableName: kErrorsTableName,
          ColumnIDName: 'id',
          id: existingId,
          values: map,
        );

        if (updated && oldRecorde != null && oldRecorde != newRecorde) {
          await _deleteRecordeFileIfUnused(oldRecorde);
        }

        return existingId;
      }

      // لا يوجد سجل بنفس:
      // surah + verse + wordIndex
      // لذلك ننشئ سجلًا جديدًا بـ id جديد.
      final map = Map<String, dynamic>.from(error.toMap());

      map.remove('id');

      return await _sql.insertReturnedId(
        tableName: kErrorsTableName,
        values: map,
      );
    } catch (e, stackTrace) {
      debugPrint('ADD OR UPDATE ERROR BOOKMARK ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return -1;
    }
  }

  @override
  Future<bool> deleteErrorBookmark(int id) async {
    try {
      final db = await _sql.getDatabase();

      final result = await db!.query(
        kErrorsTableName,
        columns: [kRecordeColumn],
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      String? recorde;

      if (result.isNotEmpty) {
        recorde = result.first[kRecordeColumn] as String?;
      }

      final deleted = await _sql.delete(
        tableName: kErrorsTableName,
        id: id,
        ColumnIDName: 'id',
      );

      if (!deleted) {
        return false;
      }

      await _deleteRecordeFileIfUnused(recorde);

      return true;
    } catch (e, stackTrace) {
      debugPrint('DELETE ERROR BOOKMARK ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return false;
    }
  }

  @override
  Future<List<ErrorBookmarkModel>> getAllErrorBookmarks() async {
    try {
      final result = await _sql.selectUsingQuery(
        query:
            'SELECT * FROM $kErrorsTableName '
            'ORDER BY $kCreatedAtColumn DESC',
      );

      return result.map((map) => ErrorBookmarkModel.fromMap(map)).toList();
    } catch (e, stackTrace) {
      debugPrint('GET ALL ERROR BOOKMARKS ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return [];
    }
  }

  @override
  Future<List<Map<String, dynamic>>> searchInTranslationAndTafsir(
    String query,
  ) async {
    final results = <Map<String, dynamic>>[];

    final lowerQuery = query.toLowerCase();

    if (lowerQuery.trim().isEmpty) {
      return results;
    }

    try {
      translateQuran.forEach((surahKey, ayahs) {
        final surahNum = int.tryParse(surahKey) ?? 0;

        for (int i = 0; i < ayahs.length; i++) {
          final text = ayahs[i]['text'] ?? '';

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
    } catch (e, stackTrace) {
      debugPrint('SEARCH ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);
    }

    return results;
  }

  @override
  Future<int?> getLastPage() {
    return LocalStorageHelper.getLastPage();
  }

  @override
  Future<int?> getLastSurah() {
    return LocalStorageHelper.getLastSurah();
  }

  @override
  Future<int?> getLastAyah() {
    return LocalStorageHelper.getLastAyah();
  }

  @override
  Future<bool?> getIsMushafMode() {
    return LocalStorageHelper.getIsMushafMode();
  }

  @override
  Future<bool?> getIsReadingTajweed() {
    return LocalStorageHelper.getIsReadingTajweed();
  }

  
  @override
  Future<bool?> getIsSmooth() {
    return LocalStorageHelper.getIsSmooth();
  }

  @override
  Future<String?> getLastReciterId() {
    return LocalStorageHelper.getLastReciterId();
  }

  @override
  Future<void> saveLastPage(int page) {
    return LocalStorageHelper.saveLastPage(page);
  }

  @override
  Future<void> saveLastSurah(int surah) {
    return LocalStorageHelper.saveLastSurah(surah);
  }

  @override
  Future<void> saveLastAyah(int ayah) {
    return LocalStorageHelper.saveLastAyah(ayah);
  }

  @override
  Future<void> saveIsMushafMode(bool isMushaf) {
    return LocalStorageHelper.saveIsMushafMode(isMushaf);
  }

  @override
  Future<void> saveIsReadingTajweed(bool isTajweed) {
    return LocalStorageHelper.saveIsReadingTajweed(isTajweed);
  }

  @override
  Future<void> saveIsSmooth(bool isSmooth) {
    return LocalStorageHelper.saveIsSmooth(isSmooth);
  }

  @override
  Future<String?> createLessonFile({
    required List<BookMarkModel> bookmarks,
    required List<ErrorBookmarkModel> errorBookmarks,
    String? title,
    String? outputDirectory,
  }) async {
    debugPrint('CREATE LESSON FILE STARTED');

    Directory? tempDirectory;
    String? outputPath;
    ZipFileEncoder? encoder;
    var encoderClosed = false;

    try {
      final documentsDirectory = await getApplicationDocumentsDirectory();

      final saveDirectory = Directory(
        p.join(documentsDirectory.path, 'talqeen', 'lessons'),
      );

      debugPrint('LESSON SAVE DIRECTORY: ${saveDirectory.path}');

      if (!await saveDirectory.exists()) {
        await saveDirectory.create(recursive: true);

        debugPrint('LESSON SAVE DIRECTORY CREATED');
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;

      outputPath = p.join(saveDirectory.path, 'lesson_$timestamp.talqeen');

      debugPrint('LESSON OUTPUT PATH: $outputPath');

      tempDirectory = await Directory(
        p.join(Directory.systemTemp.path, 'talqeen_lesson_$timestamp'),
      ).create(recursive: true);

      debugPrint('LESSON TEMP DIRECTORY: ${tempDirectory.path}');

      final audioEntries = <MapEntry<File, String>>[];

      final audioArchivePaths = <String, String>{};

      var audioIndex = 0;

      Future<Map<String, dynamic>> prepareMap(
        Map<String, dynamic> originalMap,
      ) async {
        final map = Map<String, dynamic>.from(originalMap);

        map.remove('id');

        final recorde = map[kRecordeColumn];

        if (recorde is! String || recorde.trim().isEmpty) {
          map[kRecordeColumn] = null;
          return map;
        }

        final sourcePath = recorde.trim();

        final sourceFile = File(sourcePath);

        if (!await sourceFile.exists()) {
          debugPrint('LESSON AUDIO NOT FOUND: $sourcePath');

          map[kRecordeColumn] = null;
          return map;
        }

        final normalizedSourcePath = sourceFile.absolute.path;

        if (!audioArchivePaths.containsKey(normalizedSourcePath)) {
          audioIndex++;

          var extension = p.extension(sourcePath).toLowerCase();

          if (extension.isEmpty) {
            extension = '.bin';
          }

          final archiveName = 'audio/audio_$audioIndex$extension';

          audioArchivePaths[normalizedSourcePath] = archiveName;

          audioEntries.add(MapEntry(sourceFile, archiveName));

          debugPrint('LESSON AUDIO ADDED: $archiveName');
        }

        map[kRecordeColumn] = audioArchivePaths[normalizedSourcePath];

        return map;
      }

      final bookmarkMaps = <Map<String, dynamic>>[];

      for (final bookmark in bookmarks) {
        bookmarkMaps.add(await prepareMap(bookmark.toMap()));
      }

      final errorBookmarkMaps = <Map<String, dynamic>>[];

      for (final error in errorBookmarks) {
        errorBookmarkMaps.add(await prepareMap(error.toMap()));
      }

      final lessonData = <String, dynamic>{
        'format': 'talqeen_lesson',
        'version': 1,
        'title': title ?? '',
        'created_at': DateTime.now().toIso8601String(),
        'bookmarks': bookmarkMaps,
        'error_bookmarks': errorBookmarkMaps,
      };

      final lessonJsonFile = File(p.join(tempDirectory.path, 'lesson.json'));

      await lessonJsonFile.writeAsString(
        jsonEncode(lessonData),
        encoding: utf8,
      );

      debugPrint('LESSON JSON WRITTEN: ${lessonJsonFile.path}');

      encoder = ZipFileEncoder();

      encoder.create(outputPath);

      await encoder.addFile(lessonJsonFile, 'lesson.json');

      for (final entry in audioEntries) {
        await encoder.addFile(entry.key, entry.value);
      }

      await encoder.close();

      encoderClosed = true;

      debugPrint('LESSON ZIP ENCODER CLOSED');

      final outputFile = File(outputPath);

      if (!await outputFile.exists()) {
        debugPrint('LESSON OUTPUT FILE DOES NOT EXIST: $outputPath');

        return null;
      }

      final fileLength = await outputFile.length();

      debugPrint('LESSON OUTPUT FILE SIZE: $fileLength bytes');

      if (fileLength <= 0) {
        debugPrint('LESSON OUTPUT FILE IS EMPTY: $outputPath');

        try {
          await outputFile.delete();
        } catch (e) {
          debugPrint('LESSON EMPTY FILE DELETE ERROR: $e');
        }

        return null;
      }

      debugPrint('LESSON FILE CREATED SUCCESSFULLY');
      debugPrint('PATH: $outputPath');
      debugPrint('BOOKMARKS: ${bookmarkMaps.length}');
      debugPrint('ERROR BOOKMARKS: ${errorBookmarkMaps.length}');
      debugPrint('AUDIO FILES: ${audioEntries.length}');

      return outputPath;
    } catch (e, stackTrace) {
      debugPrint('CREATE LESSON FILE ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      if (encoder != null && !encoderClosed) {
        try {
          await encoder.close();
        } catch (closeError) {
          debugPrint('LESSON ENCODER CLOSE ERROR: $closeError');
        }
      }

      if (outputPath != null) {
        try {
          final outputFile = File(outputPath);

          if (await outputFile.exists()) {
            await outputFile.delete();

            debugPrint('LESSON PARTIAL FILE DELETED: $outputPath');
          }
        } catch (deleteError) {
          debugPrint('LESSON PARTIAL FILE DELETE ERROR: $deleteError');
        }
      }

      return null;
    } finally {
      if (tempDirectory != null && await tempDirectory.exists()) {
        try {
          await tempDirectory.delete(recursive: true);

          debugPrint('LESSON TEMP DIRECTORY DELETED');
        } catch (e) {
          debugPrint('LESSON TEMP DIRECTORY DELETE ERROR: $e');
        }
      }
    }
  }

  @override
  Future<bool> importLessonFile(String filePath) async {
    debugPrint('IMPORT LESSON FILE STARTED: $filePath');

    Directory? tempDirectory;
    InputFileStream? input;

    final importedAudioFiles = <String, String>{};

    final createdAudioFiles = <String>{};

    final usedImportedAudioFiles = <String>{};

    try {
      final lessonFile = File(filePath);

      if (!await lessonFile.exists()) {
        debugPrint('LESSON FILE NOT FOUND: $filePath');

        return false;
      }

      tempDirectory = await Directory.systemTemp.createTemp(
        'talqeen_lesson_import_',
      );

      debugPrint('IMPORT TEMP DIRECTORY: ${tempDirectory.path}');

      input = InputFileStream(filePath);

      final archive = ZipDecoder().decodeStream(input);

      await extractArchiveToDisk(archive, tempDirectory.path);

      debugPrint('IMPORT ARCHIVE EXTRACTED');

      await input.close();
      input = null;

      await archive.clear();

      final lessonJsonFile = File(p.join(tempDirectory.path, 'lesson.json'));

      if (!await lessonJsonFile.exists()) {
        debugPrint('LESSON JSON NOT FOUND');

        return false;
      }

      final jsonString = await lessonJsonFile.readAsString(encoding: utf8);

      final dynamic decoded = jsonDecode(jsonString);

      if (decoded is! Map) {
        debugPrint('INVALID LESSON JSON');

        return false;
      }

      if (decoded['format'] != 'talqeen_lesson') {
        debugPrint('INVALID LESSON FORMAT');

        return false;
      }

      final version = decoded['version'];

      if (version != 1) {
        debugPrint('UNSUPPORTED LESSON VERSION: $version');

        return false;
      }

      final documentsDirectory = await getApplicationDocumentsDirectory();

      final recordingsDirectory = Directory(
        p.join(documentsDirectory.path, 'bookmark_recordings'),
      );

      if (!await recordingsDirectory.exists()) {
        await recordingsDirectory.create(recursive: true);
      }

      var importedAudioIndex = 0;

      Future<String?> importAudio(dynamic recorde) async {
        if (recorde is! String || recorde.trim().isEmpty) {
          return null;
        }

        final relativePath = recorde.trim().replaceAll('\\', '/');

        final normalizedRelativePath = p.posix.normalize(relativePath);

        if (!normalizedRelativePath.startsWith('audio/')) {
          return null;
        }

        if (normalizedRelativePath.startsWith('../') ||
            normalizedRelativePath.contains('/../') ||
            normalizedRelativePath == 'audio') {
          return null;
        }

        final normalizedParts = normalizedRelativePath.split('/');

        if (normalizedParts.length < 2) {
          return null;
        }

        if (importedAudioFiles.containsKey(normalizedRelativePath)) {
          final existingPath = importedAudioFiles[normalizedRelativePath]!;

          usedImportedAudioFiles.add(existingPath);

          return existingPath;
        }

        final sourcePath = p.joinAll([tempDirectory!.path, ...normalizedParts]);

        final sourceFile = File(sourcePath);

        if (!await sourceFile.exists()) {
          debugPrint('AUDIO FILE NOT FOUND: $normalizedRelativePath');

          return null;
        }

        importedAudioIndex++;

        var extension = p.extension(normalizedRelativePath);

        if (extension.isEmpty) {
          extension = '.bin';
        }

        final destinationName =
            'imported_'
            '${DateTime.now().millisecondsSinceEpoch}_'
            '$importedAudioIndex'
            '$extension';

        final destinationFile = File(
          p.join(recordingsDirectory.path, destinationName),
        );

        await sourceFile.copy(destinationFile.path);

        importedAudioFiles[normalizedRelativePath] = destinationFile.path;

        createdAudioFiles.add(destinationFile.path);

        usedImportedAudioFiles.add(destinationFile.path);

        debugPrint('AUDIO IMPORTED: ${destinationFile.path}');

        return destinationFile.path;
      }

      var hasImportError = false;
      var importedBookmarks = 0;
      var importedErrors = 0;

      final bookmarksData = decoded['bookmarks'];

      if (bookmarksData is List) {
        for (final item in bookmarksData) {
          if (item is! Map) {
            continue;
          }

          final map = Map<String, dynamic>.from(item);

          map.remove('id');

          map[kRecordeColumn] = await importAudio(map[kRecordeColumn]);

          try {
            final bookmark = BookMarkModel.fromMap(map);

            final id = await addBookmark(bookmark);

            if (id == -1) {
              hasImportError = true;

              debugPrint('FAILED TO IMPORT BOOKMARK: $map');
            } else {
              importedBookmarks++;
            }
          } catch (e, stackTrace) {
            hasImportError = true;

            debugPrint('IMPORT BOOKMARK ERROR: $e');

            debugPrintStack(stackTrace: stackTrace);
          }
        }
      }

      final errorBookmarksData = decoded['error_bookmarks'];

      if (errorBookmarksData is List) {
        for (final item in errorBookmarksData) {
          if (item is! Map) {
            continue;
          }

          final map = Map<String, dynamic>.from(item);

          map.remove('id');

          map[kRecordeColumn] = await importAudio(map[kRecordeColumn]);

          try {
            final errorBookmark = ErrorBookmarkModel.fromMap(map);

            final id = await addOrUpdateErrorBookmark(errorBookmark);

            if (id == -1) {
              hasImportError = true;

              debugPrint('FAILED TO IMPORT ERROR BOOKMARK: $map');
            } else {
              importedErrors++;
            }
          } catch (e, stackTrace) {
            hasImportError = true;

            debugPrint('IMPORT ERROR BOOKMARK ERROR: $e');

            debugPrintStack(stackTrace: stackTrace);
          }
        }
      }

      for (final path in createdAudioFiles) {
        if (!usedImportedAudioFiles.contains(path)) {
          try {
            final file = File(path);

            if (await file.exists()) {
              await file.delete();

              debugPrint('UNUSED IMPORTED AUDIO DELETED: $path');
            }
          } catch (e) {
            debugPrint('UNUSED IMPORTED AUDIO DELETE ERROR: $e');
          }
        }
      }

      if (importedBookmarks == 0 &&
          importedErrors == 0 &&
          ((bookmarksData is List && bookmarksData.isNotEmpty) ||
              (errorBookmarksData is List && errorBookmarksData.isNotEmpty))) {
        debugPrint('LESSON IMPORT PRODUCED NO BOOKMARKS');

        return false;
      }

      debugPrint('LESSON IMPORT FINISHED');
      debugPrint('IMPORTED BOOKMARKS: $importedBookmarks');
      debugPrint('IMPORTED ERROR BOOKMARKS: $importedErrors');
      debugPrint('IMPORTED AUDIO FILES: ${importedAudioFiles.length}');

      return !hasImportError;
    } catch (e, stackTrace) {
      debugPrint('IMPORT LESSON FILE ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      for (final path in createdAudioFiles) {
        if (!usedImportedAudioFiles.contains(path)) {
          try {
            final file = File(path);

            if (await file.exists()) {
              await file.delete();

              debugPrint('ROLLBACK AUDIO DELETED: $path');
            }
          } catch (deleteError) {
            debugPrint('ROLLBACK AUDIO DELETE ERROR: $deleteError');
          }
        }
      }

      return false;
    } finally {
      try {
        await input?.close();
      } catch (e) {
        debugPrint('IMPORT INPUT CLOSE ERROR: $e');
      }

      if (tempDirectory != null && await tempDirectory.exists()) {
        try {
          await tempDirectory.delete(recursive: true);

          debugPrint('IMPORT TEMP DIRECTORY DELETED');
        } catch (e) {
          debugPrint('IMPORT TEMP DIRECTORY DELETE ERROR: $e');
        }
      }
    }
  }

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
    } catch (e, stackTrace) {
      debugPrint('GET TADABOUR ERROR: $e');

      debugPrintStack(stackTrace: stackTrace);

      return [];
    }
  }
}
