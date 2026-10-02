import 'package:flutter/material.dart';

import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/ayah_highlight_mixin.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_controller.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_list/quran_list_screen.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class QuranListView extends StatefulWidget {
  final int surahNumber;
  final int? pageNumber;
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

class _QuranListViewState extends State<QuranListView> with AyahHighlightMixin {
  late final QuranListController _controller;

  @override
  void initState() {
    super.initState();

    _controller = QuranListController(
      surahNumber: widget.surahNumber,
      pageNumber: widget.pageNumber,
      verseNumber: widget.verseNumber,
      refresh: _refresh,
      setPlayingHighlight: setPlayingHighlight,
      setTemporaryHighlight: setTemporaryHighlight,
      clearHighlights: clearHighlights,
      addHighlight: _addHighlight,
      removeHighlight: _removeHighlight,
      buildHighlights: (cubit, surah) =>
          buildCombinedHighlights(cubit, recitingSurah: surah),
      hasHighlights: () => highlightsList.isNotEmpty,
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _addHighlight(HighlightVerse highlight) {
    if (!mounted) return;

    setState(() {
      highlightsList = [...highlightsList, highlight];
    });
  }

  void _removeHighlight(HighlightVerse highlight) {
    if (!mounted) return;

    setState(() {
      highlightsList = List.from(highlightsList)..remove(highlight);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.attach(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return QuranListScreen(controller: _controller);
  }
}
