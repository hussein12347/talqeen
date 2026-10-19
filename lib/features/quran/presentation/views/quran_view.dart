import 'package:talqeen/features/quran/presentation/views/widgets/quran_page/quran_view_controller.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/quran_page/quran_view_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/presentation/views/widgets/shared_widgets/ayah_highlight_mixin.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';

class QuranView extends StatefulWidget {
  final int surahNumber;
  final int? pageNumber;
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
  late final QuranViewController _controller;

  @override
  void initState() {
    super.initState();

    _controller = QuranViewController(
      surahNumber: widget.surahNumber,
      pageNumber: widget.pageNumber,
      
      verseNumber: widget.verseNumber,
      refresh: _refresh,
      setPlayingHighlight: setPlayingHighlight,
      setTemporaryHighlight: setTemporaryHighlight,
      clearHighlights: clearHighlights,
      addHighlight: _addHighlight,
      removeHighlight: _removeHighlight,
      buildHighlights: (cubit, surah) {
        return buildCombinedHighlights(cubit, recitingSurah: surah);
      },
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWindows = Theme.of(context).platform == TargetPlatform.windows;

    // الحل هنا: إضافة BlocBuilder لكي تستجيب الشاشة لإضافة/حذف العلامات المرجعية تلقائياً
    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        return QuranViewScreen(
          controller: _controller,
          isDark: isDark,
          isWindows: isWindows,
          combinedHighlights: _controller.buildHighlights(
            _controller.quranCubit,
            _controller.recitingSurah,
          ),
        );
      },
    );
  }
}
