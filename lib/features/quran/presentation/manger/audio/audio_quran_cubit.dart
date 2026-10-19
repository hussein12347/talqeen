import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:talqeen/const/resource.dart';
import 'package:talqeen/features/quran/data/models/audio_model.dart';

import '../../../../../core/utls/audio_state/audio_cubit.dart';
import '../../../../../core/utls/functions/is_arabic.dart';
import '../../views/widgets/AudioUtils.dart';
import 'audio_quran_state.dart';

class QuranPlayerCubit extends Cubit<QuranPlayerState> {
  final AudioCubit audioCubit;
  StreamSubscription? _audioStateSubscription;

  Timer? _sleepTimer;
  DateTime? _sleepEndTime;

  DateTime? get sleepEndTime => _sleepEndTime;

  ProcessingState _previousProcessingState;

  List<AudioSource> _sources = [];
  List<int> _entrySurahs = [];
  List<int> _entryVerses = [];
  int _sourceIndex = 0;

  bool _isSequence = false;
  bool _isFullQuran = false;
  bool _isRange = false;

  int? _rangeStartSurah;
  int? _rangeStartVerse;
  int? _targetEndSurah;
  int? _targetEndVerse;

  int _verseRepeatCount = 1;
  int _rangeRepeatCount = 1;
  Duration _verseGap = Duration.zero;

  int _rangeRepeatRemaining = 0;
  bool _isStopping = false;

  String? _silencePath;

  final bool _isDesktop =
      !kIsWeb && (Platform.isWindows || Platform.isLinux);

  QuranPlayerCubit(this.audioCubit)
      : _previousProcessingState = audioCubit.state.processingState,
        super(QuranPlayerState.initial()) {
    _listenToAudioCubit();
  }

  void setupSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    if (minutes > 0) {
      _sleepEndTime = DateTime.now().add(Duration(minutes: minutes));
      _sleepTimer = Timer(Duration(minutes: minutes), () => stop());
    } else {
      _sleepEndTime = null;
    }
  }

  void cancelTimer() {
    _sleepTimer?.cancel();
    _sleepEndTime = null;
  }

  void setVerseRepeat(int count) => _verseRepeatCount = count < 1 ? 1 : count;
  void setRangeRepeat(int count) => _rangeRepeatCount = count < 1 ? 1 : count;
  void setVerseGap(Duration gap) => _verseGap = gap;

  void _listenToAudioCubit() {
    _audioStateSubscription = audioCubit.stream.listen((audioState) {
      final idx = audioState.currentIndex ?? -1;
      if (idx >= 0 && idx < _entrySurahs.length && idx != _sourceIndex) {
        _sourceIndex = idx;
        _emitCurrentPosition(_entrySurahs[idx], _entryVerses[idx]);
      }

      final newProcessingState = audioState.processingState;
      if (newProcessingState != ProcessingState.completed) {
        _previousProcessingState = newProcessingState;
        return;
      }
      if (_previousProcessingState == ProcessingState.completed) return;

      _onPlaybackComplete();
      _previousProcessingState = ProcessingState.completed;
    });
  }

  Future<void> _onPlaybackComplete() async {
    if (_isStopping) return;

    bool hasNextSurah = false;
    final nextSurah = (state.currentSurahId ?? 0) + 1;
    int endVerse = 0;

    if (_isSequence && _isFullQuran && nextSurah <= 114) {
      hasNextSurah = true;
      endVerse = getVerseCount(nextSurah);
    } else if (_isRange && nextSurah <= (_targetEndSurah ?? 0)) {
      hasNextSurah = true;
      endVerse = (nextSurah == _targetEndSurah)
          ? _targetEndVerse!
          : getVerseCount(nextSurah);
    }

    if (hasNextSurah) {
      await _startSurahSegment(nextSurah, 1, endVerse);
      return;
    }

    if (_rangeRepeatRemaining > 0) {
      _rangeRepeatRemaining--;

      if (_isRange && _rangeStartSurah != null && _rangeStartVerse != null) {
        final startEndVerse = (_rangeStartSurah == _targetEndSurah)
            ? _targetEndVerse!
            : getVerseCount(_rangeStartSurah!);
        await _startSurahSegment(
          _rangeStartSurah!,
          _rangeStartVerse!,
          startEndVerse,
        );
        return;
      }

      if (_isSequence &&
          _rangeStartSurah != null &&
          _rangeStartVerse != null) {
        await _startSurahSegment(
          _rangeStartSurah!,
          _rangeStartVerse!,
          getVerseCount(_rangeStartSurah!),
        );
        return;
      }
    }

    await stop();
  }

  void _emitCurrentPosition(int surah, int verse) {
    if (state.currentSurahId == surah && state.currentVerse == verse) return;
    emit(
      state.copyWith(
        currentSurahId: surah,
        currentVerse: verse,
        isPlayerVisible: true,
      ),
    );
  }

  Future<void> _preloadNext(int nextIndex) async {
    if (!_isDesktop || nextIndex >= _sources.length) return;

    final nextSource = _sources[nextIndex];
    if (nextSource is UriAudioSource && nextSource.uri.scheme != 'file') {
      try {
        final url = nextSource.uri.toString();
        final tempDir = await getTemporaryDirectory();
        final tempFile = File('${tempDir.path}/preload_$nextIndex.mp3');

        if (!await tempFile.exists()) {
          final request = await HttpClient().getUrl(Uri.parse(url));
          final response = await request.close();
          await response.pipe(tempFile.openWrite());
        }

        _sources[nextIndex] = AudioSource.file(
          tempFile.path,
          tag: nextSource.tag,
        );
      } catch (e) {
        debugPrint('Preload failed for index $nextIndex: $e');
      }
    }
  }

  Future<void> _clearPreloadedFiles() async {
    if (!_isDesktop) return;
    try {
      final tempDir = await getTemporaryDirectory();
      final files = tempDir.listSync();
      for (var file in files) {
        if (file is File && file.path.contains('preload_')) {
          await file.delete();
        }
      }
    } catch (e) {
      debugPrint('Failed to clear preloaded files: $e');
    }
  }

  Future<String> copyAssetToTemp(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/${assetPath.split('/').last}');
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file.path;
  }

  Future<String> _getSilencePath() async {
    _silencePath ??= await copyAssetToTemp(R.assetsAudio1secSilenceMp3);
    return _silencePath!;
  }

  Future<void> _startSurahSegment(
    int surahId,
    int fromVerse,
    int toVerse,
  ) async {
    _sources = [];
    _entrySurahs = [];
    _entryVerses = [];

    final reciter = state.currentReciter!;
    final filePath = await copyAssetToTemp(
      'assets/images/png/${reciter.id}.jpg',
    );

    final gapSeconds = _verseGap.inSeconds;
    final silencePath = gapSeconds > 0 ? await _getSilencePath() : null;

    for (int v = fromVerse; v <= toVerse; v++) {
      final localPath = await _getLocalAudioPath(surahId, v, reciter);
      final title = LanguageHelper.isArabic()
          ? "${getSurahNameArabic(surahId)} - ${getVerse(surahId, v)}"
          : "${getSurahName(surahId)} - ${getVerse(surahId, v)}";
      final artist =
          LanguageHelper.isArabic() ? reciter.nameAr : reciter.nameEn;

      AudioSource? buildSource() {
        if (localPath != null) {
          return AudioSource.file(
            localPath,
            tag: MediaItem(
              id: localPath,
              title: title,
              artist: artist,
              artUri: Uri.file(filePath),
            ),
          );
        }
        final url = AudioUtils.getAudioUrl(reciter, surahId, v);
        if (url == null) return null;
        return AudioSource.uri(
          Uri.parse(url),
          tag: MediaItem(
            id: url,
            title: title,
            artist: artist,
            artUri: Uri.file(filePath),
          ),
        );
      }

      for (int r = 0; r < _verseRepeatCount; r++) {
        final src = buildSource();
        if (src == null) break;
        _sources.add(src);
        _entrySurahs.add(surahId);
        _entryVerses.add(v);

        final isLastEntry = v == toVerse && r == _verseRepeatCount - 1;
        if (silencePath != null && !isLastEntry) {
          for (int g = 0; g < gapSeconds; g++) {
            _sources.add(
              AudioSource.file(
                silencePath,
                tag: MediaItem(
                  id: 'silence_${surahId}_${v}_${r}_$g',
                  title: title,
                  artist: artist,
                  artUri: Uri.file(filePath),
                ),
              ),
            );
            _entrySurahs.add(surahId);
            _entryVerses.add(v);
          }
        }
      }
    }

    if (_sources.isEmpty) {
      await stop();
      return;
    }

    _sourceIndex = 0;

    emit(
      state.copyWith(
        currentSurahId: surahId,
        currentVerse: fromVerse,
        startVerse: fromVerse,
        totalVerses: toVerse,
        isPlayerVisible: true,
      ),
    );

    await audioCubit.setAndPlayPlaylist(
      _sources,
      initialIndex: 0,
    );
  }

  Future<void> playSingleVerse(
    AudioModel reciter,
    int surahId,
    int verse,
  ) async {
    await stop();
    _isSequence = false;
    _isFullQuran = false;
    _isRange = false;
    _rangeStartSurah = surahId;
    _rangeStartVerse = verse;

    emit(state.copyWith(currentReciter: reciter));
    await _startSurahSegment(surahId, verse, verse);
  }

  Future<void> playVerseRange(
    AudioModel reciter,
    int startSurahId,
    int startVerse,
    int endSurahId,
    int endVerse, {
    int verseRepeat = 1,
    int rangeRepeat = 1,
    Duration gap = Duration.zero,
    int timerMinutes = 0,
    int? repeatFromSurah,
    int? repeatFromVerse,
  }) async {
    await stop();
    _isSequence = false;
    _isFullQuran = false;
    _isRange = true;
    _targetEndSurah = endSurahId;
    _targetEndVerse = endVerse;
    _rangeStartSurah = repeatFromSurah ?? startSurahId;
    _rangeStartVerse = repeatFromVerse ?? startVerse;

    setVerseRepeat(verseRepeat);
    setRangeRepeat(rangeRepeat);
    setVerseGap(gap);
    _rangeRepeatRemaining = _rangeRepeatCount - 1;

    setupSleepTimer(timerMinutes);

    emit(state.copyWith(currentReciter: reciter));
    await _startSurahSegment(
      startSurahId,
      startVerse,
      startSurahId == endSurahId ? endVerse : getVerseCount(startSurahId),
    );
  }

  Future<void> playVerseSequence(
    AudioModel reciter,
    int surahId,
    int startVerse,
    int totalVerses, {
    bool fullQuran = false,
    int verseRepeat = 1,
    int rangeRepeat = 1,
    Duration gap = Duration.zero,
    int timerMinutes = 0,
    int? repeatFromSurah,
    int? repeatFromVerse,
  }) async {
    await stop();
    _isSequence = true;
    _isFullQuran = fullQuran;
    _isRange = false;
    _rangeStartSurah = repeatFromSurah ?? surahId;
    _rangeStartVerse = repeatFromVerse ?? startVerse;

    setVerseRepeat(verseRepeat);
    setRangeRepeat(rangeRepeat);
    setVerseGap(gap);
    _rangeRepeatRemaining = _rangeRepeatCount - 1;

    setupSleepTimer(timerMinutes);

    emit(state.copyWith(currentReciter: reciter));
    await _startSurahSegment(surahId, startVerse, totalVerses);
  }

  Future<void> changeReciter(AudioModel newReciter) async {
    if (state.currentVerse == null || state.currentSurahId == null) return;

    final savedSurah = state.currentSurahId!;
    final savedVerse = state.currentVerse!;
    final savedFullQuran = _isFullQuran;
    final savedSequence = _isSequence;
    final savedRange = _isRange;
    final savedTargetSurah = _targetEndSurah;
    final savedTargetVerse = _targetEndVerse;
    final savedVerseRepeat = _verseRepeatCount;
    final savedRangeRepeat = _rangeRepeatCount;
    final savedGap = _verseGap;
    final originalRangeStartSurah = _rangeStartSurah;
    final originalRangeStartVerse = _rangeStartVerse;

    await stop();
    emit(state.copyWith(currentReciter: newReciter));

    if (savedRange) {
      await playVerseRange(
        newReciter,
        savedSurah,
        savedVerse,
        savedTargetSurah!,
        savedTargetVerse!,
        verseRepeat: savedVerseRepeat,
        rangeRepeat: savedRangeRepeat,
        gap: savedGap,
        timerMinutes: 0,
        repeatFromSurah: originalRangeStartSurah,
        repeatFromVerse: originalRangeStartVerse,
      );
    } else if (savedSequence) {
      await playVerseSequence(
        newReciter,
        savedSurah,
        savedVerse,
        getVerseCount(savedSurah),
        fullQuran: savedFullQuran,
        verseRepeat: savedVerseRepeat,
        rangeRepeat: savedRangeRepeat,
        gap: savedGap,
        timerMinutes: 0,
        repeatFromSurah: originalRangeStartSurah,
        repeatFromVerse: originalRangeStartVerse,
      );
    } else {
      await playSingleVerse(newReciter, savedSurah, savedVerse);
    }
  }

  Future<String?> _getLocalAudioPath(
    int surahId,
    int verse,
    AudioModel reciter,
  ) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${reciter.id}_${surahId}_$verse.mp3';
    final file = File('${dir.path}/$fileName');

    return await file.exists() ? file.path : null;
  }

  Future<void> pause() async => await audioCubit.player.pause();
  Future<void> resume() async => await audioCubit.player.play();

  Future<void> stop() async {
    _isStopping = true;
    cancelTimer();
    await audioCubit.stop();

    _isSequence = false;
    _isFullQuran = false;
    _isRange = false;
    _targetEndSurah = null;
    _targetEndVerse = null;
    _rangeStartSurah = null;
    _rangeStartVerse = null;

    _sources = [];
    _entrySurahs = [];
    _entryVerses = [];
    _sourceIndex = 0;
    _rangeRepeatRemaining = 0;

    await _clearPreloadedFiles();
    emit(QuranPlayerState.initial());

    Future.microtask(() => _isStopping = false);
  }

  @override
  Future<void> close() {
    cancelTimer();
    _audioStateSubscription?.cancel();
    _clearPreloadedFiles();
    return super.close();
  }
}