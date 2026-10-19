import 'dart:async';
import 'dart:io';

import 'package:talqeen/const/resource.dart';
import 'package:talqeen/core/utls/audio_state/audio_cubit.dart';
import 'package:talqeen/features/quran/data/models/audio_model.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/manger/audio/audio_quran_state.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/AudioUtils.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/ayah_context_menu.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/recitation_config_sheet.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/shared_quran_helpers.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/word_highlight_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class QuranViewController {
  final int initialSurah;
  final int? initialPage;
  final int? initialVerse;
  final VoidCallback refresh;
  final void Function(int surah, int verse) setPlayingHighlight;
  final void Function(int surah, int verse) setTemporaryHighlight;
  final VoidCallback clearHighlights;
  final void Function(HighlightVerse highlight) addHighlight;
  final void Function(HighlightVerse highlight) removeHighlight;
  final List<HighlightVerse> Function(QuranCubit cubit, int? surah)
  buildHighlights;

  QuranViewController({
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
  }) : initialSurah = surahNumber,
       initialPage = pageNumber,
       initialVerse = verseNumber,
       _recitingSurah = surahNumber;

  late final PageController pageController = PageController(
    initialPage:
        (initialPage ?? getPageNumber(initialSurah, initialVerse ?? 1)) - 1,
  );
  final WordHighlightBuilder wordHighlightBuilder = WordHighlightBuilder();

  late QuranCubit _quranCubit;
  late List<AudioModel> audios;

  Timer? _mouseTimer;
  bool _showDesktopExitButton = false;
  bool _initialized = false;
  bool _listenersAttached = false;
bool _isStartingRecitation = false;
  int? _recitingSurah;
  int? _lastRecitedAyah;
  bool isPlayerVisible = true;

  int? get recitingSurah => _recitingSurah;
  int? get lastRecitedAyah => _lastRecitedAyah;
  bool get showDesktopExitButton => _showDesktopExitButton;
  QuranCubit get quranCubit => _quranCubit;
  List<AudioModel> get audioList => audios;

  void attach(BuildContext context) {
    if (_initialized) return;
    _initialized = true;

    _quranCubit = context.read<QuranCubit>();
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    audios = AudioUtils.audios.map((e) => AudioModel.fromJson(e)).toList();
    wordHighlightBuilder.precalc(initialSurah);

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

    final targetPage =
        initialPage ?? getPageNumber(initialSurah, initialVerse ?? 1);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;

      _quranCubit.updateLastRead(
        targetPage,
        getPageData(targetPage)[0]['surah'],
        verse: initialVerse,
      );

      if (initialVerse != null) {
        setTemporaryHighlight(initialSurah, initialVerse!);
        return;
      }

      final playerState = context.read<QuranPlayerCubit>().state;
      if (playerState.currentSurahId != null &&
          playerState.currentVerse != null) {
        setPlayingHighlight(
          playerState.currentSurahId!,
          playerState.currentVerse!,
        );
      }
    });
  }

  void initializePageController() {
    if (pageController.hasClients) return;
  }

  void dispose() {
    _mouseTimer?.cancel();
    pageController.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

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

  void onMouseMovement(BuildContext context, PointerEvent event) {
    if (Theme.of(context).platform != TargetPlatform.windows) return;

    if (event.localPosition.dy > 150) {
      if (_showDesktopExitButton) {
        _showDesktopExitButton = false;
        refresh();
      }
      return;
    }

    if (!_showDesktopExitButton) {
      _showDesktopExitButton = true;
      refresh();
    }

    _mouseTimer?.cancel();
    _mouseTimer = Timer(const Duration(seconds: 2), () {
      _showDesktopExitButton = false;
      refresh();
    });
  }

  void _onHighlightTick() {
    refresh();
  }

void _onActiveAyahChanged() {
  final active = _quranCubit.highlightingCtrl.activeAyah.value;

  if (active == null || _recitingSurah == null) return;

  if (_quranCubit.recitationEndVerse != null &&
      active > _quranCubit.recitationEndVerse!) {
    return;
  }

  if (active != _lastRecitedAyah) {
    _lastRecitedAyah = active;
    refresh();
  }

  // أثناء بداية التسميع، لا تحرك الصفحة.
  // الصفحة سيتم ضبطها مرة واحدة بعد تحديد startVerse.
  if (_isStartingRecitation) return;

  final targetPage = getPageNumber(_recitingSurah!, active);

  if (!pageController.hasClients) return;

  final currentPage = pageController.page?.round() ?? 0;

  if (currentPage != targetPage - 1) {
    pageController.animateToPage(
      targetPage - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }
}
  void onPlayerStateChanged(QuranPlayerState state) {
    if (state.currentSurahId != null && state.currentVerse != null) {
      setPlayingHighlight(state.currentSurahId!, state.currentVerse!);

      final page = getPageNumber(state.currentSurahId!, state.currentVerse!);

      if (!pageController.hasClients) return;

      final currentPage = pageController.page?.toInt() ?? 0;
      if (currentPage != page - 1) {
        pageController.animateToPage(
          page - 1,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    } else {
      clearHighlights();
    }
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
      onTogglePlayer: togglePlayer,
      onShowPlayer: showPlayer,
      onRetry: () {
        if (_recitingSurah == null) return;

        _quranCubit.retryWord(_recitingSurah!, verse, wordIndex);

        _lastRecitedAyah = verse;
        refresh();
      },
    );
  }

  void togglePlayer() {
    isPlayerVisible = !isPlayerVisible;
    refresh();
  }

  void showPlayer() {
    isPlayerVisible = true;
    refresh();
  }

  void onPageChanged(int pageIndex) async {
    await _quranCubit.updateLastRead(
      pageIndex,
      getPageData(pageIndex)[0]['surah'],
    );
  }

  Future<void> handleAyahLongPress(
    BuildContext context,
    int surahNumber,
    int verseNumber,
    LongPressStartDetails details,
  ) async {
    final existingIndex = _quranCubit.bookmarks.indexWhere(
      (bookmark) =>
          bookmark.surahNumber == surahNumber &&
          bookmark.verseNumber == verseNumber,
    );

    final isBookmarked = existingIndex != -1;
    final existingBookmark = isBookmarked
        ? _quranCubit.bookmarks[existingIndex]
        : null;
    final hasNote =
        isBookmarked &&
        existingBookmark?.note != null &&
        existingBookmark!.note!.trim().isNotEmpty;

    final hasRecorde =
        isBookmarked &&
        existingBookmark?.recorde != null &&
        existingBookmark!.recorde!.trim().isNotEmpty;

    final hasNoteOrRecorde = hasNote || hasRecorde;
    final currentPage = pageController.hasClients && pageController.page != null
        ? pageController.page!.toInt() + 1
        : pageController.initialPage + 1;

    final highlight = HighlightVerse(
      surah: surahNumber,
      verseNumber: verseNumber,
      color: Theme.of(context).primaryColor.withValues(alpha: 0.4),
      page: currentPage,
    );

    addHighlight(highlight);

    final value = await AyahContextMenu.show(
      context,
      globalPosition: details.globalPosition,
      isBookmarked: isBookmarked,
      hasNote: hasNoteOrRecorde,
    );

    removeHighlight(highlight);

    if (!context.mounted || value == null) return;

    await QuranActionHelpers.handleAyahMenuAction(
      context: context,
      actionValue: value,
      surahNumber: surahNumber,
      verseNumber: verseNumber,
      quranCubit: _quranCubit,
      playerCubit: context.read<QuranPlayerCubit>(),
      audios: audios,
      existingBookmark: existingBookmark,
      onShowPlayer: showPlayer,
      onRecite: () => showRecitationConfig(
        context,
        surahNumber: surahNumber,
        initialStart: verseNumber,
      ),
    );
  }

  Future<void> showRecitationConfig(
    BuildContext context, {
    required int surahNumber,
    int initialStart = 1,
  }) async {
    _quranCubit.stopRecitation();
    _lastRecitedAyah = null;
    _recitingSurah = surahNumber;
    wordHighlightBuilder.precalc(surahNumber);
    refresh();

    await RecitationConfigSheet.show(
      context,
      surah: surahNumber,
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

            if (!context.mounted) return;
_isStartingRecitation = true;

try {
  _lastRecitedAyah = startVerse;
  isPlayerVisible = true;
  refresh();

  await _quranCubit.startRecitation(
    surah: surahNumber,
    startVerse: startVerse,
    endVerse: endVerse,
    isTajweed: isTajweed,
    strictness: strictness,
  );

  final targetPage = getPageNumber(surahNumber, startVerse);

  if (!pageController.hasClients) return;

  await pageController.animateToPage(
    targetPage - 1,
    duration: const Duration(milliseconds: 400),
    curve: Curves.easeInOut,
  );
} finally {
  _isStartingRecitation = false;
  }
}
    );
  }

  void onStopRecitation() {
    _lastRecitedAyah = null;
    refresh();
  }

  void onTapTogglePlayer() {
    togglePlayer();
  }
}
