import 'dart:async';
import 'dart:convert';
import 'package:elda3ia_tour/const/constant.dart';
import 'package:elda3ia_tour/const/resource.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/ayah_context_menu.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/ayah_highlight_mixin.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/recitation_bottom_bar.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/recitation_config_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/word_highlight_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:qcf_quran_plus/src/data/quran_data.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:elda3ia_tour/core/utls/functions/is_arabic.dart';
import 'package:elda3ia_tour/core/utls/functions/show_message.dart';
import 'package:elda3ia_tour/features/quran/data/models/audio_model.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/AudioUtils.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/SurahAudioPlayer.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/add_book_mark_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/aya_card.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/aya_details_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/custom_range_selection_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/error_detail_dialog.dart';

import '../../../../core/utls/audio_state/audio_cubit.dart';
import '../../../../core/utls/audio_state/audio_state.dart';
import '../../../../core/utls/widgets/app_animations.dart';
import '../../../../generated/l10n.dart';
import '../manger/audio/audio_quran_cubit.dart';
import '../manger/audio/audio_quran_state.dart';
import '../manger/quran/quran_cubit.dart';

/// Displays the Quran surah list and manages the interactive recitation and
/// playback experience for a single surah.
///
/// This view is responsible for rendering ayahs, syncing highlight state,
/// coordinating with the audio player, and persisting the last read position.
class QuranListView extends StatefulWidget {
  /// The surah to open when the view is first displayed.
  final int surahNumber;

  /// Optional page target used to jump to a page within the selected surah.
  final int? pageNumber;

  /// Optional verse target used to focus a specific ayah.
  final int? verseNumber;

  const QuranListView({
    super.key,
    required this.surahNumber,
    this.pageNumber,
    this.verseNumber,
  });

  @override
  State<QuranListView> createState() => _QuranListViewState();
}

/// State for [QuranListView].
///
/// It owns the current surah selection, scroll state, highlighting state, and
/// user interaction flows for recitation and playback.
class _QuranListViewState extends State<QuranListView> with AyahHighlightMixin {
  late int _selectedSurah;
  final ItemScrollController _itemScrollController = ItemScrollController();
  final ItemPositionsListener _itemPositionsListener =
      ItemPositionsListener.create();

  Timer? _saveDebounce;
  int _lastSavedAyah = -1;
  int? _lastRecitedAyah;

  late List<AudioModel> audios;
  bool isPlayerVisible = true;
  bool isBottomControlsVisible = true;

  late QuranCubit _quranCubit;
  bool _listenersAttached = false;
  final WordHighlightBuilder _wordHighlightBuilder = WordHighlightBuilder();

  /// Initializes the view state, enables wakelock, precomputes word highlights,
  /// attaches scroll listeners, and applies the initial target position when the
  /// widget is first rendered.
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _selectedSurah = widget.surahNumber;
    audios = AudioUtils.audios.map((e) => AudioModel.fromJson(e)).toList();
    _wordHighlightBuilder.precalc(_selectedSurah);
    _itemPositionsListener.itemPositions.addListener(_onScrollPositionChanged);
  
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<QuranCubit>();
      final playerState = context.read<QuranPlayerCubit>().state;

      if (!_listenersAttached) {
        cubit.highlightingCtrl.activeAyah.addListener(_onActiveAyahChanged);
        cubit.highlightingCtrl.addListener(_onHighlightTick);
        _listenersAttached = true;
      }

      if (playerState.currentSurahId == _selectedSurah &&
          playerState.currentVerse != null) {
        setPlayingHighlight(
          playerState.currentSurahId!,
          playerState.currentVerse!,
        );
        _smoothScrollToIndex(playerState.currentVerse!);
      } else if (widget.verseNumber != null) {
        setTemporaryHighlight(_selectedSurah, widget.verseNumber!);
        _smoothScrollToIndex(widget.verseNumber!);
        cubit.updateLastRead(
          widget.pageNumber ??
              getPageNumber(_selectedSurah, widget.verseNumber!),
          _selectedSurah,
          verse: widget.verseNumber,
        );
      } else if (widget.pageNumber != null) {
        _scrollToPageTarget(widget.pageNumber!);
        cubit.updateLastRead(widget.pageNumber!, _selectedSurah);
      }
    });
  }

  void _smoothScrollToIndex(int index) {
    if (_itemScrollController.isAttached) {
      _itemScrollController.scrollTo(
        index: index,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
        alignment: 0.15,
      );
    }
  }

  void _onHighlightTick() {
    if (mounted) setState(() {});
  }

  void _onActiveAyahChanged() {
    if (!mounted) return;
    final active = _quranCubit.highlightingCtrl.activeAyah.value;
    if (active == null) return;
    if (_quranCubit.recitationEndVerse != null &&
        active > _quranCubit.recitationEndVerse!) {
      return;
    }
    if (active != _lastRecitedAyah) {
      setState(() => _lastRecitedAyah = active);
    }
    if (_itemScrollController.isAttached) {
      _itemScrollController.scrollTo(
        index: active,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        alignment: 0.15,
      );
    }
  }

  void _onScrollPositionChanged() {
    final positions = _itemPositionsListener.itemPositions.value;
    if (positions.isEmpty) return;
    final topIndex = positions
        .where((p) => p.itemTrailingEdge > 0)
        .reduce((min, p) => p.itemLeadingEdge < min.itemLeadingEdge ? p : min)
        .index;
    final currentAyah = topIndex == 0 ? 1 : topIndex;
    if (currentAyah != _lastSavedAyah) {
      _saveDebounce?.cancel();
      _saveDebounce = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        _lastSavedAyah = currentAyah;
        context.read<QuranCubit>().updateLastRead(
          getPageNumber(_selectedSurah, currentAyah),
          _selectedSurah,
          verse: currentAyah,
        );
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quranCubit = context.read<QuranCubit>();
      _quranCubit.onWordMissed = () async {
      await context.read<AudioCubit>().playAudio(
        AudioSource.asset(
          R.assetsAudioErrorSoundMp3,
          tag: MediaItem(id: 'quran_error_sound', title: 'Quran Error Sound'),
        ),
      );
    };

  }

  @override
  void dispose() {
    _itemPositionsListener.itemPositions.removeListener(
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
    if (_quranCubit.isRecording) _quranCubit.stopRecitation();
    super.dispose();
  }

  void _scrollToPageTarget(int targetPage) {
    var target = 1;
    for (int i = 1; i <= getVerseCount(_selectedSurah); i++) {
      if (getPageNumber(_selectedSurah, i) == targetPage) {
        target = i;
        break;
      }
    }
    _smoothScrollToIndex(target);
  }

  void _onWordTap(
    QuranCubit cubit,
    int surah,
    int verse,
    int wordIndex,
    String wordText,
  ) {
    cubit.handleWordTap(
      surah: surah,
      verse: verse,
      wordIndex: wordIndex,
      wordText: wordText,
      context: context,
      onTogglePlayer: () =>
          setState(() => isBottomControlsVisible = !isBottomControlsVisible),
      onShowPlayer: () => setState(() => isBottomControlsVisible = true),
      onRetry: () {
        cubit.retryWord(_selectedSurah, verse, wordIndex);
        setState(() => _lastRecitedAyah = verse);
      },
    );
  }

  void _showRecitationConfig(BuildContext context, {int initialStart = 1}) {
    final cubit = context.read<QuranCubit>();
    RecitationConfigSheet.show(
      context,
      surah: _selectedSurah,
      initialStart: initialStart,
      initialTajweed: cubit.isTajweed,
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

            setState(() {
              _lastRecitedAyah = startVerse;
              isBottomControlsVisible = true;
            });

            await cubit.startRecitation(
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

  void _handleAyahTapDuringRecitation(int verse, QuranCubit cubit) {
    final ctrl = cubit.highlightingCtrl;
    final wordCount = _wordHighlightBuilder.getWordCount(verse);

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
      cubit.jumpToAyah(_selectedSurah, verse);
      setState(() => _lastRecitedAyah = verse);
      SnackbarHelper.showInfo('${S.of(context).restarted_from_ayah} $verse');
    } else {
      _showRangeUpdateDialog(verse, cubit);
    }
  }

  void _showRangeUpdateDialog(int startVerse, QuranCubit cubit) {
    int selectedEndVerse = startVerse;
    final maxVerse = getVerseCount(_selectedSurah);
    final theme = Theme.of(context);
    final s = S.of(context);

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: theme.cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.mic, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    s.recitation_setup,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${s.from_ayah} $startVerse',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(s.to_ayah),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          value: selectedEndVerse,
                          dropdownColor: theme.cardColor,
                          items: List.generate(maxVerse - startVerse + 1, (i) {
                            final v = startVerse + i;
                            return DropdownMenuItem(
                              value: v,
                              child: Text('$v'),
                            );
                          }),
                          onChanged: (v) {
                            if (v != null) {
                              setDialogState(() => selectedEndVerse = v);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    s.cancel,
                    style: TextStyle(color: theme.hintColor),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    cubit.recitationEndVerse = selectedEndVerse;
                    cubit.jumpToAyah(_selectedSurah, startVerse);
                    setState(() => _lastRecitedAyah = startVerse);
                    SnackbarHelper.showInfo(
                      "${s.recitation_started_from} $startVerse ${s.to_ayah_snack} $selectedEndVerse",
                    );
                  },
                  child: Text(
                    s.start,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _togglePlay(
    int surah,
    int verse,
    bool isSelected,
    bool isPlaying,
  ) async {
    final quranCubit = context.read<QuranCubit>();
    if (quranCubit.isRecording) {
      quranCubit.stopRecitation();
    }

    final playerCubit = context.read<QuranPlayerCubit>();
    if (isSelected) {
      isPlaying ? await playerCubit.pause() : await playerCubit.resume();
    } else {
      final reciterId = await quranCubit.repo.getLastReciterId();
      final reciter =
          playerCubit.state.currentReciter ??
          audios.firstWhere(
            (e) => e.id == reciterId,
            orElse: () => audios.first,
          );

      if (!isPlayerVisible) setState(() => isPlayerVisible = true);
      if (!isBottomControlsVisible) {
        setState(() => isBottomControlsVisible = true);
      }

      await playerCubit.playVerseSequence(
        reciter,
        surah,
        verse,
        getVerseCount(surah),
        fullQuran: false,
      );
    }
  }

  Future<void> _copyAyah(int surah, int verse) async {
    await Clipboard.setData(
      ClipboardData(text: getVerse(surah, verse).replaceAll('۩', '')),
    );
    SnackbarHelper.showSuccess(S.of(context).copied_to_clipboard);
  }

  void _showAyahDetails(BuildContext context, int surah, int verse) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AyahDetailSheet(
        surahNumber: surah,
        verseNumber: verse,
        repo: context.read<QuranCubit>().repo,
      ),
    );
  }

  /// Opens the custom range sheet and starts playback with the chosen
  /// range and advanced options (repeat counts + inter-verse gap).
 Future<void> _showCustomRangeSheet(
    BuildContext context,
    int surah,
    int verse,
  ) async {
    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: CustomRangeSelectionSheet(
          initialSurah: surah,
          initialVerse: verse,
        ),
      ),
    );
    if (result == null) return;

    if (!isPlayerVisible) setState(() => isPlayerVisible = true);
    if (!isBottomControlsVisible) {
      setState(() => isBottomControlsVisible = true);
    }

    final reciterId = await context.read<QuranCubit>().repo.getLastReciterId();
    final current = context.read<QuranPlayerCubit>().state.currentReciter;
    final reciter =
        current ??
        audios.firstWhere((e) => e.id == reciterId, orElse: () => audios.first);

    await context.read<QuranPlayerCubit>().playVerseRange(
      reciter,
      result['startSurah']!,
      result['startVerse']!,
      result['endSurah']!,
      result['endVerse']!,
      verseRepeat: result['verseRepeat'] ?? 1,
      rangeRepeat: result['rangeRepeat'] ?? 1,
      gap: Duration(seconds: result['gapSeconds'] ?? 0),
      timerMinutes: result['timerMinutes'] ?? 0,
    );
  }void _showNoteDialog(String note) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.note_alt, color: Colors.blueAccent),
            const SizedBox(width: 8),
            Text(S.of(context).your_note),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(note, style: const TextStyle(fontSize: 16, height: 1.5)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(
              S.of(context).close,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;

    return BlocConsumer<QuranPlayerCubit, QuranPlayerState>(
      listener: (context, state) {
        if (state.currentSurahId != null && state.currentVerse != null) {
          if (state.currentSurahId != _selectedSurah) {
            setState(() {
              _selectedSurah = state.currentSurahId!;
              _wordHighlightBuilder.precalc(_selectedSurah);
            });
          }
          setPlayingHighlight(state.currentSurahId!, state.currentVerse!);
        } else {
          clearHighlights();
        }
      },
      builder: (context, playerState) {
        return SafeArea(
          top: false,
          child: Scaffold(
            extendBody: true,
            appBar: AppBar(
              title: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedSurah,
                  dropdownColor: Theme.of(context).scaffoldBackgroundColor,
                  iconEnabledColor: primary,
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                  items: List.generate(114, (i) {
                    final n = i + 1;
                    return DropdownMenuItem(
                      value: n,
                      child: Text(
                        '${s.surah} ${LanguageHelper.isArabic() ? getSurahNameArabic(n) : getSurahName(n)}',
                      ),
                    );
                  }),
                  onChanged: (value) {
                    if (value == null) return;
                    final cubit = context.read<QuranCubit>();
                    if (cubit.isRecording) cubit.stopRecitation();
                    setState(() {
                      _selectedSurah = value;
                      _wordHighlightBuilder.precalc(value);
                      _lastRecitedAyah = null;
                      if (playerState.currentSurahId == value &&
                          playerState.currentVerse != null) {
                        setPlayingHighlight(value, playerState.currentVerse!);
                      } else {
                        clearHighlights();
                      }
                    });
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (_itemScrollController.isAttached) {
                        final targetIndex = highlightsList.isNotEmpty
                            ? playerState.currentVerse!
                            : 0;
                        _smoothScrollToIndex(targetIndex);
                      }
                    });
                    cubit.updateLastRead(
                      getPageNumber(value, 1),
                      value,
                      verse: 1,
                    );
                  },
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.queue_music),
                  tooltip: s.play_custom_range,
                  onPressed: () {
                    final cubit = context.read<QuranCubit>();
                    if (cubit.isRecording) cubit.stopRecitation();
                    _showCustomRangeSheet(
                      context,
                      _selectedSurah,
                      _lastSavedAyah > 0 ? _lastSavedAyah : 1,
                    );
                  },
                ),
              ],
            ),
            bottomNavigationBar: IgnorePointer(
              ignoring: !isBottomControlsVisible,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                offset: isBottomControlsVisible
                    ? Offset.zero
                    : const Offset(0, 1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BlocBuilder<QuranCubit, QuranState>(
                      builder: (context, _) {
                        final cubit = context.read<QuranCubit>();
                        if (!cubit.isRecording) return const SizedBox.shrink();
                        return RecitationBottomBar(
                          cubit: cubit,
                          primary: primary,
                          onStopRecitation: () => _lastRecitedAyah = null,
                        );
                      },
                    ),
                    SurahAudioPlayer(
                      audios: audios,
                      isVisible: isPlayerVisible,
                    ),
                  ],
                ),
              ),
            ),
            body: BlocBuilder<QuranCubit, QuranState>(
              builder: (context, _) {
                final cubit = context.read<QuranCubit>();
                final activeAyah = cubit.highlightingCtrl.activeAyah.value;

                return QuranSurahListView(
                  surahNumber: _selectedSurah,
                  highlights: buildCombinedHighlights(
                    cubit,
                    recitingSurah: _selectedSurah,
                  ),
                  wordHighlights: _wordHighlightBuilder.build(cubit),
                  onWordTap: (surah, verse, wordIndex, wordText) =>
                      _onWordTap(cubit, surah, verse, wordIndex, wordText),
                  itemScrollController: _itemScrollController,
                  itemPositionsListener: _itemPositionsListener,
                  isTajweed: context.read<QuranCubit>().isReadingTajweed,
                  isDarkMode: isDark,
                  ayahBuilder:
                      (
                        context,
                        surahNumber,
                        verseNumber,
                        pageNumber,
                        ayahWidget,
                        isHighlighted,
                        highlightColor,
                      ) {
                        final isRecActive =
                            cubit.isRecording && activeAyah == verseNumber;
                        final finalHighlighted = isHighlighted || isRecActive;
                        final finalColor = isRecActive
                            ? primary.withValues(alpha: 0.18)
                            : highlightColor;

                        final isSelected =
                            playerState.currentSurahId == surahNumber &&
                            playerState.currentVerse == verseNumber;
                        final bmIndex = cubit.bookmarks.indexWhere(
                          (b) =>
                              b.surahNumber == surahNumber &&
                              b.verseNumber == verseNumber,
                        );
                        final isBookmarked = bmIndex != -1;
                        final bm = isBookmarked
                            ? cubit.bookmarks[bmIndex]
                            : null;
                        final hasNote =
                            isBookmarked &&
                            bm?.note != null &&
                            bm!.note!.trim().isNotEmpty;

                        final isLastAyah =
                            verseNumber == getVerseCount(surahNumber);

                        return BlocBuilder<AudioCubit, AudioState>(
                          builder: (context, audioState) {
                            final isPlaying = audioState.isPlaying;
                            return Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      isBottomControlsVisible =
                                          !isBottomControlsVisible;
                                    });
                                  },
                                  onDoubleTap: () {
                                    if (cubit.isRecording) {
                                      _handleAyahTapDuringRecitation(
                                        verseNumber,
                                        cubit,
                                      );
                                    }
                                  },
                                  onLongPressStart: (details) async {
                                    final highlight = HighlightVerse(
                                      surah: surahNumber,
                                      verseNumber: verseNumber,
                                      color: Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.4),
                                      page: pageNumber,
                                    );
                                    setState(
                                      () => highlightsList = [
                                        ...highlightsList,
                                        highlight,
                                      ],
                                    );

                                    final value = await AyahContextMenu.show(
                                      context,
                                      globalPosition: details.globalPosition,
                                      isBookmarked: isBookmarked,
                                      hasNote: hasNote,
                                    );

                                    setState(
                                      () => highlightsList = List.from(
                                        highlightsList,
                                      )..remove(highlight),
                                    );
                                    if (value == null) return;

                                    if (value == 'recite') {
                                      _showRecitationConfig(
                                        context,
                                        initialStart: verseNumber,
                                      );
                                      return;
                                    }
                                    if (value == 'add_bookmark') {
                                      showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: Colors.transparent,
                                        builder: (_) => AddBookmarkSheet(
                                          surahNumber: surahNumber,
                                          verseNumber: verseNumber,
                                        ),
                                      );
                                      return;
                                    }
                                    if (value == 'remove_bookmark' &&
                                        bm?.id != null) {
                                      await cubit.deleteBookmark(bm!.id!);
                                      SnackbarHelper.showSuccess(
                                        s.bookmark_removed,
                                      );
                                      return;
                                    }
                                    if (value == 'view_note') {
                                      _showNoteDialog(bm!.note!);
                                      return;
                                    }
                                    if (value == 'tafsir') {
                                      _showAyahDetails(
                                        context,
                                        surahNumber,
                                        verseNumber,
                                      );
                                      return;
                                    }
                                    if (value == 'play_custom') {
                                      if (cubit.isRecording)
                                        cubit.stopRecitation();
                                      await _showCustomRangeSheet(
                                        context,
                                        surahNumber,
                                        verseNumber,
                                      );
                                      return;
                                    }
                                    if (value == 'copy') {
                                      await _copyAyah(surahNumber, verseNumber);
                                      return;
                                    }
                                   if (value == 'tadabour') {
  context.push(
    kTadabourRoute,
    extra: {
      'pageNumber': getPageNumber(surahNumber, verseNumber),
      'surahNumber': surahNumber,
      'ayaNumber': verseNumber,
    },
  );
  return;
}

                                    if (value == 'play_single' ||
                                        value == 'play_to_end' ||
                                        value == 'play_full') {
                                      if (cubit.isRecording)
                                        cubit.stopRecitation();
                                    }

                                    if (!isPlayerVisible) {
                                      setState(() => isPlayerVisible = true);
                                    }
                                    if (!isBottomControlsVisible) {
                                      setState(
                                        () => isBottomControlsVisible = true,
                                      );
                                    }

                                    final pCubit = context
                                        .read<QuranPlayerCubit>();
                                    final lastId = await cubit.repo
                                        .getLastReciterId();
                                    final reciter =
                                        pCubit.state.currentReciter ??
                                        audios.firstWhere(
                                          (e) => e.id == lastId,
                                          orElse: () => audios.first,
                                        );

                                    if (value == 'play_single') {
                                      await pCubit.playSingleVerse(
                                        reciter,
                                        surahNumber,
                                        verseNumber,
                                      );
                                    } else if (value == 'play_to_end') {
                                      await pCubit.playVerseSequence(
                                        reciter,
                                        surahNumber,
                                        verseNumber,
                                        getVerseCount(surahNumber),
                                        fullQuran: false,
                                      );
                                    } else if (value == 'play_full') {
                                      await pCubit.playVerseSequence(
                                        reciter,
                                        surahNumber,
                                        verseNumber,
                                        getVerseCount(surahNumber),
                                        fullQuran: true,
                                      );
                                    }
                                  },
                                  child: AyahCard(
                                    onTadabour: () {
                                       context.push(
    kTadabourRoute,
    extra: {
      'pageNumber': getPageNumber(surahNumber, verseNumber),
      'surahNumber': surahNumber,
       'ayaNumber': verseNumber,
    },
  );
                                    },
                                    verseNumber: verseNumber,
                                    othmanicText: '',
                                    customAyahWidget: ayahWidget,
                                    isHighlighted: finalHighlighted,
                                    englishTranslation: cubit.repo
                                        .getEnTranslation(
                                          surahNumber: surahNumber,
                                          ayahNumber: verseNumber,
                                        ),
                                    englishTafsir: cubit.repo.getEnTafsir(
                                      surahNumber: surahNumber,
                                      ayahNumber: verseNumber,
                                    ),
                                    highlightColor: finalColor,
                                    isPlaying: isPlaying,
                                    isThisAyahSelected: isSelected,
                                    isBookmarked: isBookmarked,
                                    hasNote: hasNote,
                                    onInfo: () => _showAyahDetails(
                                      context,
                                      surahNumber,
                                      verseNumber,
                                    ),
                                    onBookmark: () {
                                      if (isBookmarked && bm?.id != null) {
                                        cubit.deleteBookmark(bm!.id!);
                                        SnackbarHelper.showSuccess(
                                          s.bookmark_removed,
                                        );
                                      } else {
                                        showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (_) => AddBookmarkSheet(
                                            surahNumber: surahNumber,
                                            verseNumber: verseNumber,
                                          ),
                                        );
                                      }
                                    },
                                    onViewNote: hasNote
                                        ? () => _showNoteDialog(bm.note!)
                                        : null,
                                    onCopy: () =>
                                        _copyAyah(surahNumber, verseNumber),
                                    onTogglePlay: () => _togglePlay(
                                      surahNumber,
                                      verseNumber,
                                      isSelected,
                                      isPlaying,
                                    ),
                                  ),
                                ).animateDelayOnly(
                                  duration: const Duration(milliseconds: 600),
                                ),
                                if (isLastAyah) const SizedBox(height: 140),
                              ],
                            );
                          },
                        );
                      },
                );
              },
            ),
            floatingActionButton: BlocBuilder<QuranCubit, QuranState>(
              builder: (context, _) {
                final cubit = context.read<QuranCubit>();

                final isSheikhActive =
                    playerState.currentSurahId != null &&
                    playerState.currentVerse != null;
                final shouldShowFab =
                    !cubit.isRecording &&
                    !isSheikhActive &&
                    isBottomControlsVisible;

                return AnimatedScale(
                  scale: shouldShowFab ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  child: FloatingActionButton(
                    onPressed: () => _showRecitationConfig(
                      context,
                      initialStart: _lastSavedAyah > 0 ? _lastSavedAyah : 1,
                    ),
                    backgroundColor: primary,
                    tooltip: s.recitation_mode,
                    child: const Icon(Icons.mic, color: Colors.white),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
