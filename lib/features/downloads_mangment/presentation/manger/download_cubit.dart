import 'dart:developer';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart';
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:elda3ia_tour/features/quran/data/models/audio_model.dart';
import 'package:path_provider/path_provider.dart';
import 'package:meta/meta.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

import '../../../quran/presentation/views/widgets/AudioUtils.dart';

part 'download_state.dart';

/// Manages the lifecycle of audio downloads and deletions for Quran verses.
///
/// This cubit handles downloading a range of verses, pausing and resuming the
/// operation, cancelling in-flight work, and deleting previously downloaded
/// media files from the app document directory.
class DownloadCubit extends Cubit<DownloadState> {
  DownloadCubit() : super(DownloadInitial());

  final Dio _dio = Dio();

  /// Indicates whether the active download is paused.
  bool _isPaused = false;

  /// Indicates whether the active download was cancelled.
  bool _isCancelled = false;

  /// The currently active background downloader task, if any.
  DownloadTask? _currentTask;

  /// Audio metadata for the currently active range download.
  AudioModel? _activeAudio;

  /// Starting surah/verse index of the active download range.
  int? _activeStartIndex;

  /// Ending surah/verse index of the active download range.
  int? _activeEndIndex;

  /// Current aggregate progress for the active task in the range [0.0, 1.0].
  double _currentProgress = 0.0;

  /// Pauses the active download and cancels the current background task.
  Future<void> pauseDownload() async {
    _isPaused = true;
    if (_currentTask != null) {
      await FileDownloader().cancelTaskWithId(_currentTask!.taskId);
    }
    emit(DownloadPaused(_currentProgress));
  }

  /// Resumes the last queued download range using the saved session state.
  Future<void> resumeDownload() async {
    if (_activeAudio != null &&
        _activeStartIndex != null &&
        _activeEndIndex != null) {
      _isPaused = false;
      _isCancelled = false;
      await downloadSurahRangeForVerse(
        _activeAudio!,
        _activeStartIndex!,
        _activeEndIndex!,
      );
    }
  }

  /// Cancels the current download and resets the active progress state.
  Future<void> cancelDownload() async {
    _isCancelled = true;
    _isPaused = false;
    if (_currentTask != null) {
      await FileDownloader().cancelTaskWithId(_currentTask!.taskId);
    }
    _currentProgress = 0.0;
    emit(DownloadInitial());
  }

  /// Downloads a single audio file and reports progress through [onProgress].
  ///
  /// Returns true only when the file has been downloaded successfully and is
  /// complete. If the task is paused or cancelled before start, the method ends
  /// without downloading.
  Future<bool> _internalDownloadFile(
    String url,
    String fileName,
    String filePath,
    Function(double) onProgress,
  ) async {
    try {
      final file = File(filePath);

      if (_isPaused || _isCancelled) return false;

      final headResponse = await _dio.head(url);
      final serverLength =
          int.tryParse(headResponse.headers.value('content-length') ?? '') ?? 0;

      if (await file.exists()) {
        final localLength = await file.length();
        if (localLength == serverLength) {
          log("File exists, skipping: $filePath");
          onProgress(1.0);
          return true;
        }
      }

      final task = DownloadTask(
        url: url,
        filename: fileName,
        baseDirectory: BaseDirectory.applicationDocuments,
        updates: Updates.statusAndProgress,
        allowPause: true,
      );

      _currentTask = task;

      final result = await FileDownloader().download(
        task,
        onProgress: (progress) {
          if (_isPaused || _isCancelled) {
            FileDownloader().cancelTaskWithId(task.taskId);
            return;
          }
          if (progress >= 0.0) {
            onProgress(progress);
          }
        },
      );

      return result.status == TaskStatus.complete;
    } catch (e) {
      log("Failed to download $url: $e");
      return false;
    }
  }

  /// Deletes the target file if it exists at the given path.
  Future<bool> _internalDeleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        log("Deleted: $filePath");
        return true;
      } else {
        return true;
      }
    } catch (e) {
      log("Failed to delete $filePath: $e");
      return false;
    }
  }

  /// Downloads all available verses for the supplied surah range.
  ///
  /// The method tracks a running aggregate progress value and persists the
  /// current range so the operation can be resumed after a pause.
  Future<void> downloadSurahRangeForVerse(
    AudioModel audio,
    int startIndex,
    int endIndex,
  ) async {
    _activeAudio = audio;
    _activeStartIndex = startIndex;
    _activeEndIndex = endIndex;
    _isPaused = false;
    _isCancelled = false;

    emit(DownloadLoading(_currentProgress));
    try {
      var permissionStatus = await FileDownloader().permissions.status(
        PermissionType.notifications,
      );
      if (permissionStatus != PermissionStatus.granted) {
        await FileDownloader().permissions.request(
          PermissionType.notifications,
        );
      }

      final dir = await getApplicationDocumentsDirectory();

      int totalAyahs = 0;
      for (int i = startIndex; i <= endIndex; i++) {
        totalAyahs += getVerseCount(i + 1);
      }
      if (totalAyahs == 0) {
        emit(DownloadInitial());
        return;
      }

      int ayahsProcessed = 0;

      for (int i = startIndex; i <= endIndex; i++) {
        int surahNumber = i + 1;
        int ayahCount = getVerseCount(surahNumber);

        for (int verse = 1; verse <= ayahCount; verse++) {
          if (_isPaused) {
            emit(DownloadPaused(_currentProgress));
            return;
          }
          if (_isCancelled) {
            emit(DownloadInitial());
            return;
          }

          final url = AudioUtils.getAudioUrl(audio, surahNumber, verse);
          if (url == null) {
            ayahsProcessed++;
            continue;
          }

          final fileName = "${audio.id}_${surahNumber}_$verse.mp3";
          final filePath = '${dir.path}/$fileName';

          final success = await _internalDownloadFile(url, fileName, filePath, (
            singleFileProgress,
          ) {
            if (_isPaused || _isCancelled) return;
            _currentProgress =
                (ayahsProcessed + singleFileProgress) / totalAyahs;
            emit(DownloadLoading(_currentProgress));
          });

          if (_isPaused) {
            emit(DownloadPaused(_currentProgress));
            return;
          }
          if (_isCancelled) {
            emit(DownloadInitial());
            return;
          }

          if (!success) {
            log("Failed on $fileName, continuing...");
          }

          ayahsProcessed++;
          _currentProgress = ayahsProcessed / totalAyahs;
          emit(DownloadLoading(_currentProgress));
        }
      }

      _currentProgress = 0.0;
      emit(DownloadSuccess('Batch download complete'));
    } catch (e) {
      log(e.toString());
      emit(DownloadError(e.toString()));
    }
  }

  /// Removes all downloaded files for the specified surah range.
  ///
  /// This is a destructive operation and clears every matching file from the
  /// application documents directory for the given audio source.
  Future<void> deleteSurahRangeForVerse(
    AudioModel audio,
    int startIndex,
    int endIndex,
  ) async {
    emit(DownloadLoading(0.0));
    try {
      final dir = await getApplicationDocumentsDirectory();

      int totalAyahs = 0;
      for (int i = startIndex; i <= endIndex; i++) {
        totalAyahs += getVerseCount(i + 1);
      }
      if (totalAyahs == 0) {
        emit(DownloadInitial());
        return;
      }

      int ayahsProcessed = 0;

      for (int i = startIndex; i <= endIndex; i++) {
        int surahNumber = i + 1;
        int ayahCount = getVerseCount(surahNumber);

        for (int verse = 1; verse <= ayahCount; verse++) {
          final fileName = "${audio.id}_${surahNumber}_$verse.mp3";
          final filePath = '${dir.path}/$fileName';

          await _internalDeleteFile(filePath);

          ayahsProcessed++;
          emit(DownloadLoading(ayahsProcessed / totalAyahs));
        }
      }

      emit(DeleteSuccess());
    } catch (e) {
      log(e.toString());
      emit(DownloadError(e.toString()));
    }
  }
}
