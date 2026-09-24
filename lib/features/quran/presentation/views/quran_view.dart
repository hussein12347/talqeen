import 'dart:async';
import 'dart:convert';
import 'package:elda3ia_tour/const/constant.dart';
import 'package:elda3ia_tour/const/resource.dart';
import 'package:elda3ia_tour/core/utls/audio_state/audio_cubit.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/ayah_highlight_mixin.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/word_highlight_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:qcf_quran_plus/src/data/quran_data.dart';

import 'package:elda3ia_tour/core/utls/functions/show_message.dart';
import 'package:elda3ia_tour/features/quran/data/models/audio_model.dart';
import 'package:elda3ia_tour/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/AudioUtils.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/add_book_mark_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/custom_range_selection_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/error_detail_dialog.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/aya_details_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/ayah_context_menu.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/shared_widgets/recitation_config_sheet.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/quran_page/quran_page_body.dart';
import 'package:elda3ia_tour/features/quran/presentation/views/widgets/quran_page/quran_page_bottom_bar.dart';

import '../../../../generated/l10n.dart';
import '../manger/audio/audio_quran_cubit.dart';
import '../manger/audio/audio_quran_state.dart';

/// Root view for the Quran reader screen.
///
/// This view manages page navigation, recitation state, highlight tracking,
/// and interactive ayah actions such as bookmarking, tafsir, and playback.
class QuranView extends StatefulWidget {
  /// The specific surah number to open initially.
  final int surahNumber;

  /// Optional page number used when directly navigating to a specific page.
  final int? pageNumber;

  /// Optional verse number used to focus and highlight a specific ayah.
  final int? verseNumber;

  const QuranView({
    super.key,
    required this.surahNumber,
    this.pageNumber,
    this.verseNumber,
  });

  @override
  State<QuranView> createState() => _QuranViewState();
}

class _QuranViewState extends State<QuranView> with AyahHighlightMixin {
  /// Controls page transitions and swipe navigation.
  late PageController pageController;

  /// A list of available reciters for audio playback.
  List<AudioModel> audios = [];

  /// Tracks the visibility state of the bottom audio player bar.
  bool isPlayerVisible = true;

  /// Flag to ensure highlighting listeners are only attached once.
  bool _listenersAttached = false;

  /// The ID of the surah currently being recited.
  int? _recitingSurah;

  /// The ID of the verse currently being recited to prevent redundant state updates.
  int? _lastRecitedAyah;

  /// Cubit responsible for core Quran data and interactions (bookmarks, notes, etc.).
  late QuranCubit _quranCubit;

  /// Utility builder for word-by-word highlight rendering.
  final WordHighlightBuilder _wordHighlightBuilder = WordHighlightBuilder();

  /// Timer to manage the auto-hide functionality of the desktop exit button.
  Timer? _mouseTimer;

  /// Controls the visual state (opacity/pointer events) of the desktop exit button.
  bool _showDesktopExitButton = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _quranCubit = context.read<QuranCubit>();
  }

  @override
  void initState() {
    super.initState();
    
    // Prevent the device screen from turning off while reading.
    WakelockPlus.enable();
    
    // Hide system UI overlays for an immersive reading experience.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    // Calculate the initial page index (0-based for PageController).
    int initialPage =
        widget.pageNumber ??
        getPageNumber(widget.surahNumber, widget.verseNumber ?? 1);

    pageController = PageController(initialPage: initialPage - 1);
    audios = AudioUtils.audios.map((e) => AudioModel.fromJson(e)).toList();

    _recitingSurah = widget.surahNumber;
    _wordHighlightBuilder.precalc(widget.surahNumber);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      // Attach audio highlighting listeners if not already attached.
      if (!_listenersAttached) {
        _quranCubit.highlightingCtrl.activeAyah.addListener(
          _onActiveAyahChanged,
        );
        _quranCubit.highlightingCtrl.addListener(_onHighlightTick);
        _listenersAttached = true;
      }

      // Update the user's last read position in local storage.
      _quranCubit.updateLastRead(
        initialPage,
        getPageData(initialPage)[0]['surah'],
        verse: widget.verseNumber,
      );

      // Handle word miss events during recitation.
      _quranCubit.onWordMissed = () async {
        await context.read<AudioCubit>().playAudio(
          AudioSource.asset(
            R.assetsAudioErrorSoundMp3,
            tag: MediaItem(id: 'quran_error_sound', title: 'Quran Error Sound'),
          ),
        );
      };

      // Set initial highlights depending on whether a specific verse was requested 
      // or an active recitation is ongoing.
      if (widget.verseNumber != null) {
        setTemporaryHighlight(widget.surahNumber, widget.verseNumber!);
      } else {
        final playerState = context.read<QuranPlayerCubit>().state;
        if (playerState.currentSurahId != null &&
            playerState.currentVerse != null) {
          setPlayingHighlight(
            playerState.currentSurahId!,
            playerState.currentVerse!,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    _mouseTimer?.cancel();
    pageController.dispose();
    
    // Restore default system UI mode and disable wakelock on exit.
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable();

    // Detach listeners to prevent memory leaks.
    if (_listenersAttached) {
      _quranCubit.highlightingCtrl.activeAyah.removeListener(
        _onActiveAyahChanged,
      );
      _quranCubit.highlightingCtrl.removeListener(_onHighlightTick);
    }

    if (_quranCubit.isRecording) {
      _quranCubit.stopRecitation();
    }

    super.dispose();
  }

  /// Handles mouse pointer movement on desktop platforms.
  /// 
  /// Shows the floating exit button when the cursor is in the top 150px of the screen.
  /// Automatically hides the button when the cursor leaves the top area or stays idle for 2 seconds.
  void _onMouseMovement(PointerEvent event) {
    if (Theme.of(context).platform != TargetPlatform.windows) return;

    if (event.localPosition.dy > 150) {
      if (_showDesktopExitButton) {
        setState(() {
          _showDesktopExitButton = false;
        });
      }
      return; 
    }

    if (!_showDesktopExitButton) {
      setState(() {
        _showDesktopExitButton = true;
      });
    }

    _mouseTimer?.cancel();
    _mouseTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showDesktopExitButton = false;
        });
      }
    });
  }

  /// Refreshes the UI state on highlight ticks to animate word-by-word recitation.
  void _onHighlightTick() {
    if (mounted) setState(() {});
  }

  /// Triggered when the currently active reciting Ayah changes.
  /// 
  /// Handles automatic page turning to ensure the recited verse is always visible.
  void _onActiveAyahChanged() {
    if (!mounted) return;
    
    final active = _quranCubit.highlightingCtrl.activeAyah.value;
    if (active == null || _recitingSurah == null) return;

    if (_quranCubit.recitationEndVerse != null &&
        active > _quranCubit.recitationEndVerse!) {
      return;
    }

    if (active != _lastRecitedAyah) {
      setState(() => _lastRecitedAyah = active);
    }

    final targetPage = getPageNumber(_recitingSurah!, active);
    
    if (pageController.hasClients) {
      final currentPage = pageController.page?.round() ?? 0;
      if (currentPage != targetPage - 1) {
        pageController.animateToPage(
          targetPage - 1,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      }
    }
  }

  /// Handles tap interactions on individual Quranic words.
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
      onTogglePlayer: () => setState(() => isPlayerVisible = !isPlayerVisible),
      onShowPlayer: () => setState(() => isPlayerVisible = true),
      onRetry: () {
        if (_recitingSurah == null) return;
        cubit.retryWord(_recitingSurah!, verse, wordIndex);
        setState(() => _lastRecitedAyah = verse);
      },
    );
  }

  /// Displays a bottom sheet containing Tafsir (exegesis) and details for a specific Ayah.
  void _showAyahDetails(
    BuildContext context,
    int surahNumber,
    int verseNumber,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AyahDetailSheet(
        surahNumber: surahNumber,
        verseNumber: verseNumber,
        repo: _quranCubit.repo,
      ),
    );
  }

  /// Displays an alert dialog containing the user's personal note for a bookmarked verse.
  void _showNoteDialog(String note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
            onPressed: () => Navigator.pop(context),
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
    final isWindows = Theme.of(context).platform == TargetPlatform.windows;

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }

        if (!pageController.hasClients) {
          return KeyEventResult.ignored;
        }

        final bool isTwoPageMode = MediaQuery.of(context).size.width >= 750;

        if (event.logicalKey == LogicalKeyboardKey.escape) {
          Navigator.of(context).pop();
          return KeyEventResult.handled;
        }

        if (isTwoPageMode) {
          final currentPage = pageController.page?.round() ?? 0;

          if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
              event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            final nextPage = currentPage + 2;

            if (nextPage < 604) {
              pageController.animateToPage(
                nextPage,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }

            return KeyEventResult.handled;
          }

          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            final previousPage = currentPage - 2;

            if (previousPage >= 0) {
              pageController.animateToPage(
                previousPage,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }

            return KeyEventResult.handled;
          }
        } else {
          if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
            pageController.previousPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );

            return KeyEventResult.handled;
          }

          if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
              event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.space) {
            pageController.nextPage(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );

            return KeyEventResult.handled;
          }
        }

        return KeyEventResult.ignored;
      },
      child: BlocConsumer<QuranPlayerCubit, QuranPlayerState>(
        listener: (context, state) {
          if (state.currentSurahId != null && state.currentVerse != null) {
            setPlayingHighlight(state.currentSurahId!, state.currentVerse!);
            final page = getPageNumber(
              state.currentSurahId!,
              state.currentVerse!,
            );

            if (pageController.hasClients) {
              final currentPage = pageController.page?.toInt() ?? 0;
              if (currentPage != page - 1) {
                pageController.animateToPage(
                  page - 1,
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeInOut,
                );
              }
            }
          } else {
            clearHighlights();
          }
        },
        builder: (context, state) {
          return MouseRegion(
            onHover: isWindows ? _onMouseMovement : null,
            child: Stack(
              children: [
                MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.noScaling),
                  child: Scaffold(
                    extendBody: true,
                    resizeToAvoidBottomInset: false,
                    bottomNavigationBar: QuranPageBottomBar(
                      isPlayerVisible: isPlayerVisible,
                      audios: audios,
                      onStopRecitation: () => _lastRecitedAyah = null,
                    ),
                    body: BlocBuilder<QuranCubit, QuranState>(
                      builder: (context, quranState) {
                        final quranCubit = context.read<QuranCubit>();

                        return QuranPageBody(
                          pageController: pageController,
                          isDarkMode: isDark,
                          combinedHighlights: buildCombinedHighlights(
                            quranCubit,
                            recitingSurah: _recitingSurah,
                          ),
                          wordHighlights: _wordHighlightBuilder.build(
                            quranCubit,
                          ),
                          onWordTap: (surah, verse, wordIndex, wordText) =>
                              _onWordTap(
                                quranCubit,
                                surah,
                                verse,
                                wordIndex,
                                wordText,
                              ),
                          onTapTogglePlayer: () {
                            setState(() {
                              isPlayerVisible = !isPlayerVisible;
                            });
                          },
                          onPageChanged: (pageIndex) async {
                            await context.read<QuranCubit>().updateLastRead(
                              pageIndex,
                              getPageData(pageIndex)[0]['surah'],
                            );
                          },
                          onLongPress:
                              (surahNumber, verseNumber, details) async {
                                final existingIndex = quranCubit.bookmarks
                                    .indexWhere(
                                      (b) =>
                                          b.surahNumber == surahNumber &&
                                          b.verseNumber == verseNumber,
                                    );

                                final bool isBookmarked = existingIndex != -1;
                                final existingBookmark = isBookmarked
                                    ? quranCubit.bookmarks[existingIndex]
                                    : null;
                                final bool hasNote =
                                    isBookmarked &&
                                    existingBookmark?.note != null &&
                                    existingBookmark!.note!.trim().isNotEmpty;

                                final int currentPage =
                                    (pageController.hasClients &&
                                        pageController.page != null)
                                    ? pageController.page!.toInt() + 1
                                    : pageController.initialPage + 1;

                                final highlight = HighlightVerse(
                                  surah: surahNumber,
                                  verseNumber: verseNumber,
                                  color: Theme.of(
                                    context,
                                  ).primaryColor.withValues(alpha: 0.4),
                                  page: currentPage,
                                );

                                setState(() {
                                  highlightsList = [
                                    ...highlightsList,
                                    highlight,
                                  ];
                                });

                                final value = await AyahContextMenu.show(
                                  context,
                                  globalPosition: details.globalPosition,
                                  isBookmarked: isBookmarked,
                                  hasNote: hasNote,
                                );

                                setState(() {
                                  highlightsList = List.from(highlightsList)
                                    ..remove(highlight);
                                });

                                if (value == null) return;

                                if (value == 'recite') {
                                  _lastRecitedAyah = null;
                                  context.read<QuranCubit>().stopRecitation();
                                  _recitingSurah = surahNumber;
                                  _wordHighlightBuilder.precalc(surahNumber);
                                  RecitationConfigSheet.show(
                                    context,
                                    surah: surahNumber,
                                    initialStart: verseNumber,
                                    initialTajweed: quranCubit.isTajweed,
                                    onStart:
                                        ({
                                          required startVerse,
                                          required endVerse,
                                          required isTajweed,
                                          required strictness,
                                        }) async {
                                          try {
                                            await context
                                                .read<QuranPlayerCubit>()
                                                .stop();
                                          } catch (_) {}
                                          if (!mounted) return;
                                          setState(() {
                                            _lastRecitedAyah = startVerse;
                                            isPlayerVisible = true;
                                          });
                                          await quranCubit.startRecitation(
                                            surah: surahNumber,
                                            startVerse: startVerse,
                                            endVerse: endVerse,
                                            isTajweed: isTajweed,
                                            strictness: strictness,
                                          );
                                          final targetPage = getPageNumber(
                                            surahNumber,
                                            startVerse,
                                          );
                                          if (pageController.hasClients) {
                                            await pageController.animateToPage(
                                              targetPage - 1,
                                              duration: const Duration(
                                                milliseconds: 400,
                                              ),
                                              curve: Curves.easeInOut,
                                            );
                                          }
                                        },
                                  );
                                  return;
                                }

                                if (value == 'add_bookmark') {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) => AddBookmarkSheet(
                                      surahNumber: surahNumber,
                                      verseNumber: verseNumber,
                                    ),
                                  );
                                  return;
                                }

                                if (value == 'remove_bookmark') {
                                  if (existingBookmark?.id != null) {
                                    await quranCubit.deleteBookmark(
                                      existingBookmark!.id!,
                                    );
                                    SnackbarHelper.showSuccess(
                                      s.bookmark_removed,
                                    );
                                  }
                                  return;
                                }

                                if (value == 'view_note') {
                                  _showNoteDialog(existingBookmark!.note!);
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
  final result =
      await showModalBottomSheet<
        Map<String, int>
      >(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(
              context,
            ).viewInsets.bottom,
          ),
          child: CustomRangeSelectionSheet(
            initialSurah: surahNumber,
            initialVerse: verseNumber,
          ),
        ),
      );

  if (result != null) {
    if (!isPlayerVisible) {
      setState(() => isPlayerVisible = true);
    }

    final int sSurah = result['startSurah']!;
    final int sVerse = result['startVerse']!;
    final int eSurah = result['endSurah']!;
    final int eVerse = result['endVerse']!;

    // Advanced playback options selected in the sheet,
    // with safe fallbacks in case the keys are missing.
    final int verseRepeat = result['verseRepeat'] ?? 1;
    final int rangeRepeat = result['rangeRepeat'] ?? 1;
    final int gapSeconds = result['gapSeconds'] ?? 0;
    final int timerMinutes = result['timerMinutes'] ?? 0; 

    final currentCubitReciter = context
        .read<QuranPlayerCubit>()
        .state
        .currentReciter;
    final String? reciterId = await quranCubit
        .repo
        .getLastReciterId();
    final AudioModel reciter =
        currentCubitReciter ??
        (reciterId == null
            ? audios.first
            : audios.firstWhere(
              (element) =>
                  element.id == reciterId,
            ));

    await context
        .read<QuranPlayerCubit>()
        .playVerseRange(
          reciter,
          sSurah,
          sVerse,
          eSurah,
          eVerse,
          verseRepeat: verseRepeat,
          rangeRepeat: rangeRepeat,
          gap: Duration(seconds: gapSeconds),
          timerMinutes: timerMinutes, // <-- Added this line
        );
  }
  return;
}

                                if (value == 'copy') {
                                  await Clipboard.setData(
                                    ClipboardData(
                                      text: getVerse(
                                        surahNumber,
                                        verseNumber,
                                      ).replaceAll('۩', ''),
                                    ),
                                  );
                                  SnackbarHelper.showSuccess(
                                    s.copied_to_clipboard,
                                  );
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

                                final currentCubitReciter = context
                                    .read<QuranPlayerCubit>()
                                    .state
                                    .currentReciter;
                                final String? reciterId = await quranCubit.repo
                                    .getLastReciterId();
                                final AudioModel reciter =
                                    currentCubitReciter ??
                                    (reciterId == null
                                        ? audios.first
                                        : audios.firstWhere(
                                          (element) =>
                                              element.id == reciterId,
                                        ));

                                if (value == 'play_single' ||
                                    value == 'play_to_end' ||
                                    value == 'play_full') {
                                  if (!isPlayerVisible) {
                                    setState(() => isPlayerVisible = true);
                                  }
                                }

                                if (value == 'play_single') {
                                  await context
                                      .read<QuranPlayerCubit>()
                                      .playSingleVerse(
                                        reciter,
                                        surahNumber,
                                        verseNumber,
                                      );
                                } else if (value == 'play_to_end') {
                                  final totalVerses = getVerseCount(
                                    surahNumber,
                                  );
                                  await context
                                      .read<QuranPlayerCubit>()
                                      .playVerseSequence(
                                        reciter,
                                        surahNumber,
                                        verseNumber,
                                        totalVerses,
                                        fullQuran: false,
                                      );
                                } else if (value == 'play_full') {
                                  final totalVerses = getVerseCount(
                                    surahNumber,
                                  );
                                  await context
                                      .read<QuranPlayerCubit>()
                                      .playVerseSequence(
                                        reciter,
                                        surahNumber,
                                        verseNumber,
                                        totalVerses,
                                        fullQuran: true,
                                      );
                                }
                              },
                        );
                      },
                    ),
                  ),
                ),
                if (isWindows)
                  Positioned(
                    top: 24, 
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SafeArea(
                        child: AnimatedOpacity(
                          opacity: _showDesktopExitButton ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 300),
                          child: IgnorePointer(
                            ignoring: !_showDesktopExitButton,
                            child: Material(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: const CircleBorder(),
                              child: IconButton(
                                iconSize: 28,
                                padding: const EdgeInsets.all(12),
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                ),
                                tooltip: s.close,
                                onPressed: () => Navigator.of(context).pop(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}