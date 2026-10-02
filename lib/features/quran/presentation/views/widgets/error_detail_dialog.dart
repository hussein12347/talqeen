import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:recite_quran/recite_quran.dart';
import 'package:talqeen/core/utls/functions/is_arabic.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:talqeen/features/quran/presentation/manger/quran/quran_cubit.dart';
import 'package:talqeen/features/quran/data/models/error_bookmark_model.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';

import '../../../../../core/utls/audio_state/audio_cubit.dart';
import '../../../../../core/utls/audio_state/audio_state.dart';

class ErrorItem {
  final String errorType;
  final String speechErrorType;
  final String expectedPh;
  final String predictedPh;
  final double? expectedDuration;
  final double? actualDuration;
  final String ruleNameAr;
  final String ruleNameEn;

  ErrorItem({
    required this.errorType,
    required this.speechErrorType,
    required this.expectedPh,
    required this.predictedPh,
    this.expectedDuration,
    this.actualDuration,
    required this.ruleNameAr,
    required this.ruleNameEn,
  });

  factory ErrorItem.fromReciterError(ReciterError e) {
    return ErrorItem(
      errorType: e.errorType.name,
      speechErrorType: e.speechErrorType.name,
      expectedPh: e.expectedPh,
      predictedPh: e.predictedPh,
      expectedDuration: e.expectedDuration,
      actualDuration: e.actualDuration,
      ruleNameAr: e.expectedRule?.name.ar ?? '',
      ruleNameEn: e.expectedRule?.name.en ?? '',
    );
  }

  factory ErrorItem.fromJson(Map<String, dynamic> json) {
    return ErrorItem(
      errorType: json['errorType'] ?? '',
      speechErrorType: json['speechErrorType'] ?? '',
      expectedPh: json['expectedPh'] ?? '',
      predictedPh: json['predictedPh'] ?? '',
      expectedDuration: json['expectedDuration'] == null
          ? null
          : (json['expectedDuration'] as num).toDouble(),
      actualDuration: json['actualDuration'] == null
          ? null
          : (json['actualDuration'] as num).toDouble(),
      ruleNameAr: json['ruleNameAr'] ?? '',
      ruleNameEn: json['ruleNameEn'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'errorType': errorType,
      'speechErrorType': speechErrorType,
      'expectedPh': expectedPh,
      'predictedPh': predictedPh,
      'expectedDuration': expectedDuration,
      'actualDuration': actualDuration,
      'ruleNameAr': ruleNameAr,
      'ruleNameEn': ruleNameEn,
    };
  }
}

class ErrorDetailDialog extends StatelessWidget {
  final int surahNumber;
  final int verseNumber;
  final int wordIndex;
  final String word;
  final List<ErrorItem> errors;
  final VoidCallback? onRetry;
  final String audioUrl;
  final String? recorde;
  const ErrorDetailDialog({
    super.key,
    required this.surahNumber,
    required this.verseNumber,
    required this.wordIndex,
    required this.word,
    required this.errors,
    this.onRetry,
    this.audioUrl = 'https://cdn.islamic.app/quran/audio-word/1/1/1.mp3',
    this.recorde,
  });
  bool get hasManualError => errors.any((error) => error.errorType == 'manual');
  bool get hasRecorde {
    final path = recorde;
    if (path == null || path.trim().isEmpty) {
      return false;
    }
    return File(path.trim()).existsSync();
  }

  static void show(
    BuildContext context, {
    required int surahNumber,
    required int verseNumber,
    required int wordIndex,
    required String word,
    required List<ErrorItem> errors,
    VoidCallback? onRetry,
    String? audioUrl,
    String? recorde,
  }) {
    if (errors.isEmpty) {
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ErrorDetailDialog(
        surahNumber: surahNumber,
        verseNumber: verseNumber,
        wordIndex: wordIndex,
        word: word,
        errors: errors,
        onRetry: onRetry,
        audioUrl:
            audioUrl ?? 'https://cdn.islamic.app/quran/audio-word/1/1/1.mp3',
        recorde: recorde,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isAr = LanguageHelper.isArabic();
    final s = S.of(context);

    final bgColor = theme.scaffoldBackgroundColor;
    final cardColor = theme.cardColor;
    final primaryColor = theme.colorScheme.primary;
    final textColor = theme.textTheme.bodyLarge?.color ?? Colors.black;
    final hintColor = theme.hintColor;
    final dividerColor = theme.dividerColor;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.1),
            blurRadius: 40,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 4),
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: dividerColor.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              word.replaceAll('۩', ''),
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: 'HafsSmart',
                                fontSize: 26,
                                color: textColor,
                                height: 1.3,
                              ),
                            ),
                          ),

                          BlocBuilder<QuranCubit, QuranState>(
                            builder: (context, quranState) {
                              final errorBookmarks = context
                                  .read<QuranCubit>()
                                  .errorBookmarks;

                              final currentErrorsJson = jsonEncode(
                                errors.map((e) => e.toJson()).toList(),
                              );

                              final existingError = errorBookmarks
                                  .where(
                                    (e) =>
                                        e.surahNumber == surahNumber &&
                                        e.verseNumber == verseNumber &&
                                        e.wordIndex == wordIndex,
                                  )
                                  .firstOrNull;

                              final isSameError =
                                  existingError != null &&
                                  existingError.errorsData == currentErrorsJson;

                              final hasDifferentError =
                                  existingError != null && !isSameError;

                              return IconButton(
                                onPressed: () {
                                  if (isSameError) {
                                    final cubit = context.read<QuranCubit>();

                                    if (hasManualError &&
                                        cubit.isMemorizationSession) {
                                      cubit
                                          .removeErrorBookmarkFromMemorizationSession(
                                            existingError,
                                          );

                                      SnackbarHelper.showSuccess(
                                        s.error_deleted_successfully,
                                      );
                                    } else if (existingError.id != null) {
                                      cubit.deleteErrorBookmark(
                                        existingError.id!,
                                      );

                                      SnackbarHelper.showSuccess(
                                        s.error_deleted_successfully,
                                      );
                                    }
                                  } else {
                                    final errorModel = ErrorBookmarkModel(
                                      id: existingError?.id,
                                      surahNumber: surahNumber,
                                      verseNumber: verseNumber,
                                      wordIndex: wordIndex,
                                      wordText: word,
                                      errorsData: currentErrorsJson,
                                      createdAt:
                                          existingError?.createdAt ??
                                          DateTime.now().toIso8601String(),
                                    );

                                    final cubit = context.read<QuranCubit>();

                                    if (cubit.isMemorizationSession &&
                                        hasManualError) {
                                      cubit
                                          .addErrorBookmarkToMemorizationSession(
                                            errorModel,
                                          );
                                    } else {
                                      cubit.addOrUpdateErrorBookmark(
                                        errorModel,
                                      );
                                    }
                                    SnackbarHelper.showSuccess(
                                      hasDifferentError
                                          ? s.error_updated_successfully
                                          : s.error_saved_successfully,
                                    );
                                  }
                                  Navigator.pop(context);
                                },
                                tooltip: isSameError
                                    ? s.delete_error
                                    : (hasDifferentError
                                          ? s.update_error
                                          : s.save_error),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.redAccent.withValues(
                                    alpha: 0.15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: Icon(
                                  isSameError
                                      ? Icons.bookmark_remove
                                      : Icons.bookmark_add_outlined,
                                  color: Colors.redAccent,
                                ),
                              );
                            },
                          ),

                          const SizedBox(width: 8),
                          if (hasRecorde) ...[
                            BlocBuilder<AudioCubit, AudioState>(
                              builder: (context, audioState) {
                                final recordePath = recorde!.trim();

                                final isCurrentAudio =
                                    audioState.currentMediaItem?.id ==
                                    recordePath;

                                final isPlaying =
                                    isCurrentAudio &&
                                    audioState.isPlaying &&
                                    audioState.processingState !=
                                        ProcessingState.completed;

                                final isLoading =
                                    isCurrentAudio &&
                                    (audioState.processingState ==
                                            ProcessingState.loading ||
                                        audioState.processingState ==
                                            ProcessingState.buffering);

                                return IconButton(
                                  onPressed: () {
                                    final cubit = context.read<AudioCubit>();

                                    if (isPlaying) {
                                      cubit.pause();
                                      return;
                                    }

                                    if (isLoading) {
                                      return;
                                    }

                                    try {
                                      cubit.playAudio(
                                        AudioSource.file(
                                          recordePath,
                                          tag: MediaItem(
                                            id: recordePath,
                                            title: word,
                                            album: s.error_recording,
                                          ),
                                        ),
                                      );
                                    } catch (e, stackTrace) {
                                      debugPrint(
                                        'PLAY ERROR RECORDING ERROR: $e',
                                      );

                                      debugPrintStack(stackTrace: stackTrace);

                                      SnackbarHelper.showError(
                                        s.recording_playback_failed,
                                      );
                                    }
                                  },
                                  tooltip: isPlaying
                                      ? s.stop_audio
                                      : s.play_recording,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.redAccent
                                        .withValues(alpha: 0.15),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.redAccent,
                                          ),
                                        )
                                      : Icon(
                                          isPlaying
                                              ? Icons.stop_rounded
                                              : Icons.mic_rounded,
                                          color: Colors.redAccent,
                                        ),
                                );
                              },
                            ),
                            const SizedBox(width: 8),
                          ],

                          const SizedBox(width: 8),
                          BlocBuilder<AudioCubit, AudioState>(
                            builder: (context, audioState) {
                              final isCurrentAudio =
                                  audioState.currentMediaItem?.id == audioUrl;

                              final isPlaying =
                                  isCurrentAudio &&
                                  audioState.isPlaying &&
                                  audioState.processingState !=
                                      ProcessingState.completed;

                              final isLoading =
                                  isCurrentAudio &&
                                  (audioState.processingState ==
                                          ProcessingState.loading ||
                                      audioState.processingState ==
                                          ProcessingState.buffering);

                              return IconButton(
                                onPressed: () {
                                  final cubit = context.read<AudioCubit>();

                                  if (isPlaying) {
                                    cubit.pause();
                                    return;
                                  }

                                  if (isLoading) {
                                    return;
                                  }

                                  try {
                                    cubit.playAudio(
                                      AudioSource.uri(
                                        Uri.parse(audioUrl),
                                        tag: MediaItem(
                                          id: audioUrl,
                                          title: word,
                                          album: s.correct_pronunciation,
                                        ),
                                      ),
                                    );
                                  } on Exception {
                                    SnackbarHelper.showError(
                                      s.check_your_internet_connection,
                                    );
                                  }
                                },
                                tooltip: isPlaying
                                    ? s.stop_audio
                                    : s.play_audio,
                                style: IconButton.styleFrom(
                                  backgroundColor: primaryColor.withValues(
                                    alpha: 0.15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: isLoading
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: primaryColor,
                                        ),
                                      )
                                    : Icon(
                                        isPlaying
                                            ? Icons.stop_rounded
                                            : Icons.volume_up_rounded,
                                        color: primaryColor,
                                      ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    ..._buildErrorCardsLayout(
                      errors,
                      theme,
                      s,
                      isAr,
                      cardColor,
                      textColor,
                      hintColor,
                      dividerColor,
                    ),
                  ],
                ),
              ),
            ),

            if (onRetry != null && !hasManualError)
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: theme.colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 22),
                      label: Text(
                        s.restarted_from_ayah,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        onRetry!();
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _cleanPhonetic(String input) {
    return input
        .replaceAll('\u06e5', 'و')
        .replaceAll('\u06e6', 'ي')
        .replaceAll('\u06ba', 'ن')
        .replaceAll('\u06fe', 'م')
        .replaceAll('\u0687', '')
        .replaceAll('ڇ', '')
        .replaceAll('ۜ', '')
        .replaceAll('۪', '')
        .replaceAll('ؙ', '')
        .replaceAll('ٲ', 'أ')
        .replaceAll('\u0640', '');
  }

  static String _actionBadge(String type, S s) {
    switch (type) {
      case 'delete':
        return s.action_skipped;
      case 'insert':
        return s.action_added;
      case 'replace':
        return s.action_changed;
      default:
        return '';
    }
  }

  List<Widget> _buildErrorCardsLayout(
    List<ErrorItem> errors,
    ThemeData theme,
    S s,
    bool isAr,
    Color cardColor,
    Color textColor,
    Color hintColor,
    Color dividerColor,
  ) {
    if (errors.length == 1) {
      return [
        _buildErrorCard(
          errors[0],
          theme,
          s,
          isAr,
          cardColor,
          textColor,
          hintColor,
          dividerColor,
          isCompact: false,
        ),
      ];
    }

    final rows = <Widget>[];
    int i = 0;

    while (i < errors.length) {
      if (i + 1 < errors.length) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _buildErrorCard(
                      errors[i],
                      theme,
                      s,
                      isAr,
                      cardColor,
                      textColor,
                      hintColor,
                      dividerColor,
                      isCompact: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildErrorCard(
                      errors[i + 1],
                      theme,
                      s,
                      isAr,
                      cardColor,
                      textColor,
                      hintColor,
                      dividerColor,
                      isCompact: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        i += 2;
      } else {
        rows.add(
          _buildErrorCard(
            errors[i],
            theme,
            s,
            isAr,
            cardColor,
            textColor,
            hintColor,
            dividerColor,
            isCompact: false,
          ),
        );

        i += 1;
      }
    }

    return rows;
  }

  Widget _buildErrorCard(
    ErrorItem e,
    ThemeData theme,
    S s,
    bool isAr,
    Color cardColor,
    Color textColor,
    Color hintColor,
    Color dividerColor, {
    bool isCompact = false,
  }) {
    final expected = e.expectedPh.isEmpty ? '—' : _cleanPhonetic(e.expectedPh);

    final predicted = e.predictedPh.isEmpty
        ? '—'
        : _cleanPhonetic(e.predictedPh);

    final bool isDurationErr =
        e.expectedDuration != null && e.actualDuration != null;

    final bool isManual = e.errorType == 'manual';

    String title;
    IconData icon;
    Color accent;
    String desc;

    if (isManual) {
      title = s.manual_error;
      icon = Icons.edit_note_rounded;
      accent = Colors.orangeAccent;

      desc = e.predictedPh.isEmpty ? s.manual_error_added : e.predictedPh;
    } else if (e.errorType == 'tajweed') {
      final ruleName = isAr ? e.ruleNameAr : e.ruleNameEn;

      title = ruleName.isEmpty ? s.tajweed_rule : ruleName;

      icon = Icons.gavel_rounded;
      accent = const Color(0xFFDAA520);

      if (isDurationErr) {
        desc = (e.actualDuration! < e.expectedDuration!)
            ? s.held_too_short
            : s.held_too_long;
      } else {
        desc = s.tajweed_error_desc;
      }
    } else if (e.errorType == 'tashkeel') {
      title = s.tashkeel_error;
      icon = Icons.spellcheck_rounded;
      accent = Colors.blueAccent;
      desc = s.tashkeel_error_desc;
    } else if (e.errorType == 'unrecognized_word') {
      title = s.word_not_recognized;
      icon = Icons.mic_off_rounded;
      accent = Colors.redAccent;
      desc = s.word_not_recognized_desc;
    } else {
      title = e.speechErrorType == 'insert'
          ? s.extra_letter_added
          : s.pronunciation_error;

      icon = Icons.record_voice_over_rounded;
      accent = Colors.redAccent;

      if (e.speechErrorType == 'delete') {
        desc = s.letter_skipped_desc;
      } else if (e.speechErrorType == 'insert') {
        desc = s.extra_letter_desc;
      } else {
        desc = s.different_letter_desc;
      }
    }

    return Container(
      margin: isCompact ? EdgeInsets.zero : const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 12 : 16,
              vertical: isCompact ? 10 : 12,
            ),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: accent, size: isCompact ? 16 : 20),
                SizedBox(width: isCompact ? 6 : 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: isCompact ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: isCompact ? 13 : 15,
                    ),
                  ),
                ),
                if (e.errorType == 'normal') ...[
                  SizedBox(width: isCompact ? 4 : 8),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 6 : 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _actionBadge(e.speechErrorType, s),
                      style: TextStyle(
                        color: accent,
                        fontSize: isCompact ? 10 : 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  desc,
                  maxLines: isCompact ? 2 : null,
                  overflow: isCompact ? TextOverflow.ellipsis : null,
                  style: TextStyle(
                    color: hintColor,
                    fontSize: isCompact ? 12 : 13,
                    height: 1.4,
                  ),
                ),
                SizedBox(height: isCompact ? 8 : 12),

                if (isDurationErr && !isManual) ...[
                  _buildDurationBar(
                    e.expectedDuration!,
                    e.actualDuration!,
                    accent,
                    s,
                    cardColor,
                    dividerColor,
                    isCompact: isCompact,
                  ),
                  SizedBox(height: isCompact ? 8 : 12),
                ],

                if (!isManual &&
                    (isDurationErr || e.errorType == 'tajweed')) ...[
                  if (expected != '—' && expected.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(isCompact ? 8 : 12),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: dividerColor.withValues(alpha: 0.3),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        expected,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: textColor,
                          fontSize: isCompact ? 24 : 28,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'HafsSmart',
                        ),
                      ),
                    ),
                ] else if (!isManual) ...[
                  if (expected != '—' || predicted != '—')
                    Container(
                      padding: EdgeInsets.all(isCompact ? 8 : 12),
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: dividerColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildPronunciationBox(
                              s.correct_pronunciation,
                              expected,
                              Colors.green,
                              textColor,
                              isCompact: isCompact,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompact ? 4 : 8,
                            ),
                            child: Icon(
                              isAr
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded,
                              color: dividerColor,
                              size: isCompact ? 14 : 18,
                            ),
                          ),
                          Expanded(
                            child: _buildPronunciationBox(
                              s.your_pronunciation,
                              predicted,
                              Colors.redAccent,
                              textColor,
                              isCompact: isCompact,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPronunciationBox(
    String label,
    String word,
    Color color,
    Color textColor, {
    required bool isCompact,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: isCompact ? 10 : 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          word,
          textDirection: TextDirection.rtl,
          style: TextStyle(
            color: textColor,
            fontSize: isCompact ? 20 : 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'HafsSmart',
          ),
        ),
      ],
    );
  }

  Widget _buildDurationBar(
    double expected,
    double actual,
    Color accent,
    S s,
    Color cardColor,
    Color dividerColor, {
    bool isCompact = false,
  }) {
    final ratio = (actual / expected).clamp(0.0, 1.0);

    final isTooShort = actual < expected;

    final color = isTooShort ? Colors.redAccent : Colors.green;

    return Container(
      padding: EdgeInsets.all(isCompact ? 8 : 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dividerColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.duration,
                style: TextStyle(
                  fontSize: isCompact ? 11 : 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${actual.toStringAsFixed(2)}s',
                style: TextStyle(
                  color: color,
                  fontSize: isCompact ? 11 : 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                ' / ${expected.toStringAsFixed(2)}s',
                style: TextStyle(fontSize: isCompact ? 10 : 12),
              ),
            ],
          ),
          SizedBox(height: isCompact ? 6 : 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 6,
              child: Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [
                  Container(color: dividerColor.withValues(alpha: 0.2)),
                  FractionallySizedBox(
                    widthFactor: ratio.toDouble(),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!isCompact) ...[
            const SizedBox(height: 6),
            Text(
              isTooShort ? s.hold_longer : s.sound_too_long,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
