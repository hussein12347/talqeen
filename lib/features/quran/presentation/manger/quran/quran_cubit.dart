import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'package:audio_session/audio_session.dart';
import 'package:bloc/bloc.dart';
import 'package:elda3ia_tour/features/quran/data/models/book_mark_model.dart';
import 'package:elda3ia_tour/features/quran/data/models/error_bookmark_model.dart';
import 'package:elda3ia_tour/features/quran/data/models/tadabour_model.dart';
import 'package:elda3ia_tour/features/quran/data/repos/quran_repo.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:recite_quran/recite_quran.dart';

import '../../views/widgets/error_detail_dialog.dart';
import '../../views/widgets/shared_widgets/word_highlight_builder.dart';

part 'quran_state.dart';

class QuranCubit extends Cubit<QuranState> {
  final QuranRepo repo;

  QuranCubit({required this.repo}) : super(QuranInitial());

  int? lastPage;
  int? lastSurah;
  int? lastAyah;
  bool isMushafMode = true;
  bool isReadingTajweed = true;
  List<BookMarkModel> bookmarks = [];
  List<ErrorBookmarkModel> errorBookmarks = [];

  late final SherpaEngine engine;
  late final AudioProcessor audioProcessor;
  late final VoiceSearchController voiceSearchCtrl;
  late final QuranRepository repository;
  late final HighlightingController highlightingCtrl;

  bool isRecording = false;
  bool isVoiceSearching = false;
  bool isTajweed = true;
  bool hideWords = false;
  bool _busy = false;

  int? currentRecitationSurah;
  int? recitationEndVerse;

  StreamSubscription? _voiceSearchSub;

  final Set<String> _trackedMissedWords = {};
  final Set<String> _trackedTajweedErrors = {};

  VoidCallback? onWordMissed;
  VoidCallback? onTajweedWordError;

  Future<void> init() async {
    lastPage = await repo.getLastPage();
    lastSurah = await repo.getLastSurah();
    lastAyah = await repo.getLastAyah();
    isMushafMode = await repo.getIsMushafMode() ?? true;
    isReadingTajweed = await repo.getIsReadingTajweed() ?? true;

    bookmarks = await repo.getAllBookmarks();
    errorBookmarks = await repo.getAllErrorBookmarks();

    await initQuran();
    emit(QuranInitial());
  }

  Future<void> initQuran() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      try {
     final session = await AudioSession.instance;
        await session.configure(
          AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
            avAudioSessionCategoryOptions:
                AVAudioSessionCategoryOptions.defaultToSpeaker |
                AVAudioSessionCategoryOptions.allowBluetooth |
                AVAudioSessionCategoryOptions.mixWithOthers, 
            avAudioSessionMode: AVAudioSessionMode.defaultMode,
          ),
        );
      } catch (_) {}
    }
      

    engine = SherpaEngine();
    engine.initialize();

    final metadataService = QuranMetadataService();
    repository = QuranRepository(metadataService);
    await repository.loadSurahAsync(1);

    voiceSearchCtrl = VoiceSearchController(engine: engine);
    voiceSearchCtrl.preloadIndex();
    audioProcessor = AudioProcessor();

    highlightingCtrl = HighlightingController(
      engine: engine,
      repository: repository,
      isTajweed: isTajweed,
      onAyahChanged: () {
        audioProcessor.clearBuffer();
      },
    );

    highlightingCtrl.activeAyah.addListener(_onActiveAyah);
  }

  void _onActiveAyah() {
    final active = highlightingCtrl.activeAyah.value;
    if (isRecording &&
        recitationEndVerse != null &&
        active != null &&
        active > recitationEndVerse!) {
      stopRecitation();
      return;
    }
    if (!isClosed) emit(QuranInitial());
  }

  void _checkRealTimeErrors() {
    if (!isRecording || currentRecitationSurah == null) return;
    final activeAyah = highlightingCtrl.activeAyah.value;
    if (activeAyah == null) return;

    for (int i = 0; i < 150; i++) {
      try {
        final isRed = highlightingCtrl.isWordRed(activeAyah, i);
        final errors = highlightingCtrl.getWordErrors(activeAyah, i);

        final isMissedWord = (errors == null || errors.isEmpty) && isRed;
        final hasTajweedError =
            errors != null && errors.any((e) => e.errorType.name == 'tajweed');

        if (isMissedWord) {
          final key = "$activeAyah-$i";
          if (!_trackedMissedWords.contains(key)) {
            _trackedMissedWords.add(key);
            onWordMissed?.call();
          }
        }

        if (hasTajweedError) {
          final key = "$activeAyah-$i";
          if (!_trackedTajweedErrors.contains(key)) {
            _trackedTajweedErrors.add(key);
            onTajweedWordError?.call();
          }
        }
      } catch (_) {
        break;
      }
    }
  }

  Future<void> fetchBookmarks() async {
    bookmarks = await repo.getAllBookmarks();
    emit(QuranInitial());
  }

  Future<void> deleteBookmark(int id) async {
    await repo.deleteBookmark(id);
    bookmarks.removeWhere((e) => e.id == id);
    emit(QuranInitial());
  }

  Future<void> addBookmark(BookMarkModel bookmark) async {
    await repo.addBookmark(bookmark);
    bookmarks = await repo.getAllBookmarks();
    emit(QuranInitial());
  }

  Future<void> fetchErrorBookmarks() async {
    errorBookmarks = await repo.getAllErrorBookmarks();
    emit(QuranInitial());
  }

  Future<void> addOrUpdateErrorBookmark(ErrorBookmarkModel error) async {
    await repo.addOrUpdateErrorBookmark(error);
    errorBookmarks = await repo.getAllErrorBookmarks();
    emit(QuranInitial());
  }

  Future<void> deleteErrorBookmark(int id) async {
    await repo.deleteErrorBookmark(id);
    errorBookmarks.removeWhere((e) => e.id == id);
    emit(QuranInitial());
  }

  Future<void> updateLastRead(int page, int surah, {int? verse}) async {
    await repo.saveLastPage(page);
    await repo.saveLastSurah(surah);
    if (verse != null) {
      await repo.saveLastAyah(verse);
      lastAyah = verse;
    }
    lastPage = page;
    lastSurah = surah;
    emit(QuranInitial());
  }

  Future<void> toggleDisplayMode(bool isMushaf) async {
    isMushafMode = isMushaf;
    await repo.saveIsMushafMode(isMushaf);
    emit(QuranInitial());
  }

  Future<void> toggleReadingTajweed(bool value) async {
    isReadingTajweed = value;
    await repo.saveIsReadingTajweed(value);
    emit(QuranInitial());
  }

  void setTajweed(bool v) {
    isTajweed = v;
    highlightingCtrl.setTajweedMode(v);
    emit(QuranInitial());
  }

  void toggleHideWords() {
    hideWords = !hideWords;
    emit(QuranInitial());
  }

  void jumpToAyah(int surah, int ayah) {
    if (!isRecording) return;
    highlightingCtrl.clearHighlightsFromAyah(ayah);
    highlightingCtrl.setManualAyah(surah, ayah);
    emit(QuranInitial());
  }

  void retryWord(int surah, int ayah, int wordIndex) {
    if (!isRecording) return;
    if (currentRecitationSurah != null && currentRecitationSurah != surah) {
      return;
    }
    highlightingCtrl.clearHighlightsFromAyah(ayah);
    highlightingCtrl.setManualAyah(surah, ayah);
    emit(QuranInitial());
  }

  Future<void> searchQuranByVoice() async {
    if (_busy || isVoiceSearching) return;
    _busy = true;
    try {
      if (!kIsWeb &&
          await Permission.microphone.request() != PermissionStatus.granted) {
        emit(AudioSearchError());
        return;
      }
      if (isRecording) await stopRecitation();

      emit(AudioSearchLoading());
      isVoiceSearching = true;

      if (!engine.isInitialized) await engine.initialize();
      highlightingCtrl.finalize();
      engine.resetBuffer();
      await voiceSearchCtrl.startSearch();

      await _voiceSearchSub?.cancel();
      _voiceSearchSub = engine.transcriptionStream.listen((res) async {
        if (!isVoiceSearching) return;
        final match = await voiceSearchCtrl.processRealtime(res.text);
        if (match != null) {
          await stopAudioSearch();
          await highlightingCtrl.setTargetSurah(match.surah);
          highlightingCtrl.setManualAyah(match.surah, match.ayah);
          emit(AudioSearchDone(match));
        } else if (res.isFinal) {
          await stopAudioSearch();
          emit(AudioSearchError());
        }
      });

      await audioProcessor.start(
        onChunk: (c, f) => engine.transcribe(c, isFinal: f),
      );
    } catch (_) {
      isVoiceSearching = false;
      emit(AudioSearchError());
    } finally {
      _busy = false;
    }
  }

  Future<void> stopAudioSearch() async {
    if (!isVoiceSearching) return;
    isVoiceSearching = false;
    await audioProcessor.stop();
    engine.resetBuffer();
    await _voiceSearchSub?.cancel();
    _voiceSearchSub = null;
    highlightingCtrl.resumeTracking();
    await _resetAudioSessionMusic();
  }

  Future<void> startRecitation({
    required int surah,
    required int startVerse,
    int? endVerse,
    required bool isTajweed,
    String strictness = 'normal',
  }) async {
    if (_busy || isRecording) return;
    _busy = true;

    _trackedMissedWords.clear();
    _trackedTajweedErrors.clear();

    try {
      if (!kIsWeb &&
          await Permission.microphone.request() != PermissionStatus.granted) {
        return;
      }
      if (isVoiceSearching) await stopAudioSearch();
      if (!engine.isInitialized) await engine.initialize();

      await _configureSessionForAsr();

      this.isTajweed = isTajweed;
      currentRecitationSurah = surah;
      recitationEndVerse = endVerse;

      highlightingCtrl.setTajweedMode(isTajweed);

      try {
        highlightingCtrl.updateConfig(
          strictness == 'easy'
              ? TrackerConfig.easy()
              : strictness == 'strict'
              ? TrackerConfig.strict()
              : TrackerConfig.normal(),
        );
      } catch (_) {}

      await repository.loadSurahAsync(surah);
      await highlightingCtrl.setTargetSurah(surah);
      highlightingCtrl.setManualAyah(surah, startVerse);

      engine.resetBuffer();
      isRecording = true;
      emit(QuranInitial());

      highlightingCtrl.startRecordingSession();

      await audioProcessor.start(
        onChunk: (chunk, isFinal) {
          if (isRecording) {
            highlightingCtrl.feed(chunk, isFinal: isFinal);
            _checkRealTimeErrors();
          }
        },
      );
    } catch (_) {
      isRecording = false;
      currentRecitationSurah = null;
      recitationEndVerse = null;
      emit(QuranInitial());
    } finally {
      _busy = false;
    }
  }

  Future<void> stopRecitation() async {
    if (!isRecording) return;
    isRecording = false;
    currentRecitationSurah = null;
    recitationEndVerse = null;
    await audioProcessor.stop();
    engine.resetBuffer();
    highlightingCtrl.finalize();
    await _resetAudioSessionMusic();
    emit(QuranInitial());
  }

Future<void> _configureSessionForAsr() async {
    try {
      final session = await AudioSession.instance;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await session.configure(
          AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
            avAudioSessionCategoryOptions:
                AVAudioSessionCategoryOptions.defaultToSpeaker |
                AVAudioSessionCategoryOptions.allowBluetooth |
                AVAudioSessionCategoryOptions.mixWithOthers,
            avAudioSessionMode: AVAudioSessionMode.defaultMode,
          ),
        );
      } else {
        await session.configure(
          AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
            avAudioSessionMode: AVAudioSessionMode.defaultMode,
            androidAudioAttributes: const AndroidAudioAttributes(
              contentType: AndroidAudioContentType.music,
              usage: AndroidAudioUsage.media, 
            ),
            androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck, 
            androidWillPauseWhenDucked: false,
          ),
        );
      }
      await session.setActive(true);
    } catch (_) {}
  }
  Future<void> _resetAudioSessionMusic() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
      await session.setActive(true);
    } catch (_) {}
  }

  @override
  Future<void> close() {
    audioProcessor.stop();
    _voiceSearchSub?.cancel();
    highlightingCtrl.activeAyah.removeListener(_onActiveAyah);
    highlightingCtrl.dispose();
    try {
      engine.destroy();
    } catch (_) {}
    return super.close();
  }

  final WordHighlightBuilder wordHighlightBuilder = WordHighlightBuilder();

  void prepareSurahForRecitation(int surah) {
    wordHighlightBuilder.precalc(surah);
    currentRecitationSurah = surah;
  }

  List<WordHighlight> getWordHighlights() {
    return wordHighlightBuilder.build(this);
  }

  Future<void> handleWordTap({
    required int surah,
    required int verse,
    required int wordIndex,
    required String wordText,
    required BuildContext context,
    required VoidCallback onTogglePlayer,
    required VoidCallback onShowPlayer,
    required VoidCallback onRetry,
  }) async {
    if (!isRecording) {
      final savedError = errorBookmarks
          .where(
            (e) =>
                e.surahNumber == surah &&
                e.verseNumber == verse &&
                e.wordIndex == wordIndex,
          )
          .firstOrNull;

      if (savedError != null) {
        final decoded = jsonDecode(savedError.errorsData) as List;
        final items = decoded.map((e) => ErrorItem.fromJson(e)).toList();
        ErrorDetailDialog.show(
          context,
          surahNumber: surah,
          verseNumber: verse,
          wordIndex: wordIndex,
          word: wordText,
          errors: items,
          audioUrl:
              'https://cdn.islamic.app/quran/audio-word/$surah/$verse/${wordIndex + 1}.mp3',
          onRetry: onRetry,
        );
      } else {
        onTogglePlayer();
      }
      return;
    }

    final ctrl = highlightingCtrl;
    final wasRecited =
        ctrl.isWordGreen(verse, wordIndex) ||
        ctrl.isWordRed(verse, wordIndex) ||
        ctrl.isWordYellow(verse, wordIndex) ||
        ctrl.isWordNeutral(verse, wordIndex);

    if (!wasRecited) {
      onTogglePlayer();
      return;
    }

    final errors = ctrl.getWordErrors(verse, wordIndex);
    final isMissedWord =
        (errors == null || errors.isEmpty) && ctrl.isWordRed(verse, wordIndex);

    if ((errors != null && errors.isNotEmpty) || isMissedWord) {
      onShowPlayer();

      List<ErrorItem> errorItems = [];
      if (errors != null && errors.isNotEmpty) {
        errorItems = errors.map((e) => ErrorItem.fromReciterError(e)).toList();
      } else if (isMissedWord) {
        errorItems = [
          ErrorItem(
            errorType: 'unrecognized_word',
            speechErrorType: 'delete',
            expectedPh: wordText,
            predictedPh: '',
            ruleNameAr: '',
            ruleNameEn: '',
          ),
        ];
      }

      ErrorDetailDialog.show(
        context,
        surahNumber: surah,
        verseNumber: verse,
        wordIndex: wordIndex,
        word: wordText,
        errors: errorItems,
        audioUrl:
            'https://cdn.islamic.app/quran/audio-word/$surah/$verse/${wordIndex + 1}.mp3',
        onRetry: onRetry,
      );
    } else {
      onTogglePlayer();
    }
  }

  Future<void> getTadabourByPage(int pageNumber) async {
    try {
      emit(getTadabourByPageLoading());
      final tadabourList = await repo.getTadabourByPage(pageNumber);
      emit(getTadabourByPageDone(tadabourList));
    } catch (e) {
      debugPrint('Error in Repository: $e');
      emit(getTadabourByPageDone([]));
    }
    return;
  }
}
