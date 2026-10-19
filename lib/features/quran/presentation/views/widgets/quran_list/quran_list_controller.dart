import 'dart:async';
import 'dart:io';

import 'package:talqeen/const/resource.dart';
import 'package:talqeen/core/utls/audio_state/audio_cubit.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/features/quran/data/models/audio_model.dart';
import 'package:talqeen/features/quran/data/models/book_mark_model.dart';
import 'package:talqeen/features/quran/data/models/error_bookmark_model.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_state.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/AudioUtils.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_range_dialog.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/ayah_context_menu.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/recitation_config_sheet.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/shared_quran_helpers.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/word_highlight_builder.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class QuranListController {
  final int initialSurah;
  final int? initialPage;
  final int? initialVerse;
  final VoidCallback refresh;
  final void Function(int surah, int verse) setPlayingHighlight;
  final void Function(int surah, int verse) setTemporaryHighlight;
  final VoidCallback clearHighlights;
  final void Function(HighlightVerse highlight) addHighlight;
  final void Function(HighlightVerse highlight) removeHighlight;
  final List<HighlightVerse> Function(QuranCubit cubit, int surah)
  buildHighlights;
  final bool Function() hasHighlights;

  QuranListController({
    required int surahNumber,
    required int? pageNumber,
    required int? verseNumber,
    required this.refresh,
    required this.setPlayingHighlight,
    required this.setTemporaryHighlight,
    required this.clearHighlights,
    required this.addHighlight,
    required this.removeHighlight,
    required this.buildHighlights,
    required this.hasHighlights,
  }) : initialSurah = surahNumber,
       initialPage = pageNumber,
       initialVerse = verseNumber,
       _selectedSurah = surahNumber;

  final ItemScrollController itemScrollController = ItemScrollController();

  final ItemPositionsListener itemPositionsListener =
      ItemPositionsListener.create();

  final WordHighlightBuilder wordHighlightBuilder = WordHighlightBuilder();

  Timer? _saveDebounce;

  int _lastSavedAyah = -1;
  int? _lastRecitedAyah;

  bool _listenersAttached = false;
  bool _initialized = false;

  late QuranCubit _quranCubit;
  late List<AudioModel> audios;

  int _selectedSurah;

  bool isPlayerVisible = true;
  bool isBottomControlsVisible = true;

  int get selectedSurah => _selectedSurah;

  int get lastSavedAyah => _lastSavedAyah;

  int? get lastRecitedAyah => _lastRecitedAyah;

  bool get isRecording => _quranCubit.isRecording;

  bool get isMemorizationSession => _quranCubit.isMemorizationSession;

  QuranCubit get quranCubit => _quranCubit;

  List<AudioModel> get audioList => audios;

  void attach(BuildContext context) {
    if (_initialized) {
      return;
    }

    _initialized = true;

    _quranCubit = context.read<QuranCubit>();

    WakelockPlus.enable();

    audios = AudioUtils.audios.map((e) => AudioModel.fromJson(e)).toList();

    wordHighlightBuilder.precalc(_selectedSurah);

    itemPositionsListener.itemPositions.addListener(_onScrollPositionChanged);

    if (!_listenersAttached) {
      _quranCubit.highlightingCtrl.activeAyah.addListener(_onActiveAyahChanged);

      _quranCubit.highlightingCtrl.addListener(_onHighlightTick);

      _listenersAttached = true;
    }

    _quranCubit.onWordMissed = () async {
      await context.read<AudioCubit>().playAudio(
        AudioSource.asset(
         Platform.isWindows ? R.assetsAudioErrorSoundWindowsMp3 : R.assetsAudioErrorSoundMp3,
          tag: MediaItem(id: 'quran_error_sound', title: 'Quran Error Sound'),
        ),
      );
    };


    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) {
        return;
      }

      final playerState = context.read<QuranPlayerCubit>().state;

      if (playerState.currentSurahId == _selectedSurah &&
          playerState.currentVerse != null) {
        setPlayingHighlight(
          playerState.currentSurahId!,
          playerState.currentVerse!,
        );

        _smoothScrollToIndex(playerState.currentVerse!);
      } else if (initialVerse != null) {
        setTemporaryHighlight(_selectedSurah, initialVerse!);

        _smoothScrollToIndex(initialVerse!);

        _quranCubit.updateLastRead(
          initialPage ?? getPageNumber(_selectedSurah, initialVerse!),
          _selectedSurah,
          verse: initialVerse,
        );
      } else if (initialPage != null) {
        _scrollToPageTarget(initialPage!);

        _quranCubit.updateLastRead(initialPage!, _selectedSurah);
      }
    });
  }

  void dispose() {
    itemPositionsListener.itemPositions.removeListener(
      _onScrollPositionChanged,
    );

    _saveDebounce?.cancel();

    WakelockPlus.disable();

    if (_listenersAttached) {
      _quranCubit.highlightingCtrl.activeAyah.removeListener(
        _onActiveAyahChanged,
      );

      _quranCubit.highlightingCtrl.removeListener(_onHighlightTick);
    }

    if (_initialized && _quranCubit.isRecording) {
      _quranCubit.stopRecitation();
    }
  }

  void _smoothScrollToIndex(int index) {
    if (!itemScrollController.isAttached) {
      return;
    }

    itemScrollController.scrollTo(
      index: index,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
      alignment: 0.15,
    );
  }

  void _onHighlightTick() {
    refresh();
  }

  void _onActiveAyahChanged() {
    final active = _quranCubit.highlightingCtrl.activeAyah.value;

    if (active == null) {
      return;
    }

    if (_quranCubit.recitationEndVerse != null &&
        active > _quranCubit.recitationEndVerse!) {
      return;
    }

    if (active != _lastRecitedAyah) {
      _lastRecitedAyah = active;
      refresh();
    }

    if (!itemScrollController.isAttached) {
      return;
    }

    itemScrollController.scrollTo(
      index: active,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      alignment: 0.15,
    );
  }

  void _onScrollPositionChanged() {
    final positions = itemPositionsListener.itemPositions.value;

    if (positions.isEmpty) {
      return;
    }

    final topIndex = positions
        .where((p) => p.itemTrailingEdge > 0)
        .reduce((min, p) => p.itemLeadingEdge < min.itemLeadingEdge ? p : min)
        .index;

    final currentAyah = topIndex == 0 ? 1 : topIndex;

    if (currentAyah == _lastSavedAyah) {
      return;
    }

    _saveDebounce?.cancel();

    _saveDebounce = Timer(const Duration(milliseconds: 500), () {
      _lastSavedAyah = currentAyah;

      _quranCubit.updateLastRead(
        getPageNumber(_selectedSurah, currentAyah),
        _selectedSurah,
        verse: currentAyah,
      );
    });
  }

  void _scrollToPageTarget(int targetPage) {
    var target = 1;

    for (int verse = 1; verse <= getVerseCount(_selectedSurah); verse++) {
      if (getPageNumber(_selectedSurah, verse) == targetPage) {
        target = verse;
        break;
      }
    }

    _smoothScrollToIndex(target);
  }

  void onPlayerStateChanged(BuildContext context, QuranPlayerState state) {
    if (state.currentSurahId != null && state.currentVerse != null) {
      if (state.currentSurahId != _selectedSurah) {
        _selectedSurah = state.currentSurahId!;

        wordHighlightBuilder.precalc(_selectedSurah);

        refresh();
      }

      setPlayingHighlight(state.currentSurahId!, state.currentVerse!);

      _smoothScrollToIndex(state.currentVerse!);
    } else {
      clearHighlights();
      refresh();
    }
  }

  void onSurahChanged(int? value, QuranPlayerState playerState) {
    if (value == null) {
      return;
    }

    if (_quranCubit.isRecording) {
      _quranCubit.stopRecitation();
    }

    _selectedSurah = value;

    wordHighlightBuilder.precalc(value);

    _lastRecitedAyah = null;

    if (playerState.currentSurahId == value &&
        playerState.currentVerse != null) {
      setPlayingHighlight(value, playerState.currentVerse!);
    } else {
      clearHighlights();
    }

    refresh();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetIndex = hasHighlights() ? playerState.currentVerse ?? 0 : 0;

      _smoothScrollToIndex(targetIndex);
    });

    _quranCubit.updateLastRead(getPageNumber(value, 1), value, verse: 1);
  }

  Future<void> onWordTap(
    BuildContext context,
    int surah,
    int verse,
    int wordIndex,
    String wordText,
  ) async {
    await _quranCubit.handleWordTap(
      surah: surah,
      verse: verse,
      wordIndex: wordIndex,
      wordText: wordText,
      context: context,
      onTogglePlayer: toggleBottomControls,
      onShowPlayer: showBottomControls,
      onRetry: () {
        _quranCubit.retryWord(_selectedSurah, verse, wordIndex);

        _lastRecitedAyah = verse;
        refresh();
      },
    );
  }

  void toggleMemorizationSession() {
    _quranCubit.toggleMemorizationSession();
    refresh();
  }

  void addBookmarkToMemorizationSession(BookMarkModel bookmark) {
    _quranCubit.addBookmarkToMemorizationSession(bookmark);

    refresh();
  }

  void removeBookmarkFromMemorizationSession(BookMarkModel bookmark) {
    _quranCubit.removeBookmarkFromMemorizationSession(bookmark);

    refresh();
  }

  void addErrorBookmarkToMemorizationSession(ErrorBookmarkModel error) {
    _quranCubit.addErrorBookmarkToMemorizationSession(error);

    refresh();
  }

  void removeErrorBookmarkFromMemorizationSession(ErrorBookmarkModel error) {
    _quranCubit.removeErrorBookmarkFromMemorizationSession(error);

    refresh();
  }

  Future<void> saveMemorizationSession() async {
    await _quranCubit.addSessionBookMarksToDataBase();

    refresh();
  }

  void toggleBottomControls() {
    isBottomControlsVisible = !isBottomControlsVisible;

    refresh();
  }

  void showBottomControls() {
    isBottomControlsVisible = true;
    refresh();
  }

  void showPlayerAndControls() {
    isPlayerVisible = true;
    isBottomControlsVisible = true;
    refresh();
  }

  void onAyahDoubleTap(int verse, BuildContext context) {
    if (!_quranCubit.isRecording) {
      return;
    }

    _handleAyahTapDuringRecitation(verse, context);
  }

  void _handleAyahTapDuringRecitation(int verse, BuildContext context) {
    final ctrl = _quranCubit.highlightingCtrl;

    final wordCount = wordHighlightBuilder.getWordCount(verse);

    bool wasRecited = ctrl.completedAyahs.contains(verse);

    if (!wasRecited) {
      for (int i = 0; i < wordCount; i++) {
        if (ctrl.isWordGreen(verse, i) ||
            ctrl.isWordRed(verse, i) ||
            ctrl.isWordYellow(verse, i) ||
            ctrl.isWordNeutral(verse, i)) {
          wasRecited = true;
          break;
        }
      }
    }

    if (wasRecited) {
      _quranCubit.jumpToAyah(_selectedSurah, verse);

      _lastRecitedAyah = verse;

      refresh();

      SnackbarHelper.showInfo('${S.of(context).restarted_from_ayah} $verse');

      return;
    }

    _showRangeUpdateDialog(verse, context);
  }

  Future<void> _showRangeUpdateDialog(
    int startVerse,
    BuildContext context,
  ) async {
    final selectedEndVerse = await QuranListRangeDialog.show(
      context: context,
      startVerse: startVerse,
      maxVerse: getVerseCount(_selectedSurah),
    );

    if (selectedEndVerse == null) {
      return;
    }

    _quranCubit.recitationEndVerse = selectedEndVerse;

    _quranCubit.jumpToAyah(_selectedSurah, startVerse);

    _lastRecitedAyah = startVerse;

    refresh();

    SnackbarHelper.showInfo(
      '${S.of(context).recitation_started_from} $startVerse '
      '${S.of(context).to_ayah_snack} $selectedEndVerse',
    );
  }

  Future<void> showRecitationConfig(
    BuildContext context, {
    int initialStart = 1,
  }) async {
    await RecitationConfigSheet.show(
      context,
      surah: _selectedSurah,
      initialStart: initialStart,
      initialTajweed: _quranCubit.isTajweed,
      onStart:
          ({
            required startVerse,
            required endVerse,
            required isTajweed,
            required strictness,
          }) async {
            try {
              await context.read<QuranPlayerCubit>().stop();
            } catch (_) {}

            _lastRecitedAyah = startVerse;

            isBottomControlsVisible = true;

            refresh();

            await _quranCubit.startRecitation(
              surah: _selectedSurah,
              startVerse: startVerse,
              endVerse: endVerse,
              isTajweed: isTajweed,
              strictness: strictness,
            );

            _smoothScrollToIndex(startVerse);
          },
    );
  }

  Future<void> showCustomRange(BuildContext context) async {
    if (_quranCubit.isRecording) {
      _quranCubit.stopRecitation();
    }

    QuranActionHelpers.showCustomRangeSheet(
      context,
      _selectedSurah,
      _lastSavedAyah > 0 ? _lastSavedAyah : 1,
      audios,
      () {
        isPlayerVisible = true;
        refresh();
      },
    );
  }

  Future<void> handleAyahLongPress(
    BuildContext context,
    int surah,
    int verse,
    int page,
    LongPressStartDetails details,
  ) async {
    final bmIndex = _quranCubit.bookmarks.indexWhere(
      (b) => b.surahNumber == surah && b.verseNumber == verse,
    );

    final isBookmarked = bmIndex != -1;

    final bm = isBookmarked ? _quranCubit.bookmarks[bmIndex] : null;

    final hasNote =
        isBookmarked && bm?.note != null && bm!.note!.trim().isNotEmpty;

    final highlight = HighlightVerse(
      surah: surah,
      verseNumber: verse,
      color: Theme.of(context).primaryColor.withValues(alpha: 0.4),
      page: page,
    );

    addHighlight(highlight);

    final value = await AyahContextMenu.show(
      context,
      globalPosition: details.globalPosition,
      isBookmarked: isBookmarked,
      hasNote: hasNote,
    );

    removeHighlight(highlight);

    if (!context.mounted || value == null) {
      return;
    }

    await QuranActionHelpers.handleAyahMenuAction(
      context: context,
      actionValue: value,
      surahNumber: surah,
      verseNumber: verse,
      quranCubit: _quranCubit,
      playerCubit: context.read<QuranPlayerCubit>(),
      audios: audios,
      existingBookmark: bm,
      onShowPlayer: showPlayerAndControls,
      onRecite: () => showRecitationConfig(context, initialStart: verse),
    );
  }

  void onStopRecitation() {
    _lastRecitedAyah = null;
    refresh();
  }

  List<HighlightVerse> highlightsFor(QuranCubit cubit) {
    return buildHighlights(cubit, _selectedSurah);
  }
}
