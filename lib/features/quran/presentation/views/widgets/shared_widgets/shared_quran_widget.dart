import 'dart:io';

import 'package:talqeen/core/utls/audio_state/audio_cubit.dart';
import 'package:talqeen/core/utls/audio_state/audio_state.dart';
import 'package:talqeen/core/utls/functions/show_message.dart';
import 'package:talqeen/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

class SharedQuranWidgets {
  static void showNoteDialog(
    BuildContext context,
    String note, {
    String? recorde,
  }) {
    final s = S.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 520,
              maxHeight: MediaQuery.sizeOf(context).height * 0.75,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 35,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          Icons.note_alt_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          s.your_note,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (note.trim().isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest
                                  .withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Theme.of(context)
                                    .colorScheme
                                    .outlineVariant
                                    .withValues(alpha: 0.6),
                              ),
                            ),
                            child: Text(
                              note,
                              style: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.copyWith(height: 1.7),
                            ),
                          ),
                        ],
                        if (recorde != null && recorde.trim().isNotEmpty) ...[
                          if (note.trim().isNotEmpty)
                            const SizedBox(height: 14),
                          _buildRecordingCard(context, recorde.trim(), s),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildRecordingCard(
    BuildContext context,
    String recordePath,
    S s,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final fileExists = File(recordePath).existsSync();

    if (!fileExists) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.error.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colorScheme.error.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(Icons.audio_file_outlined, color: colorScheme.error),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                s.recording_playback_failed,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.mic_rounded, color: colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              s.error_recording,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          BlocBuilder<AudioCubit, AudioState>(
            builder: (context, audioState) {
              final isCurrentAudio =
                  audioState.currentMediaItem?.id == recordePath;

              final isPlaying =
                  isCurrentAudio &&
                  audioState.isPlaying &&
                  audioState.processingState != ProcessingState.completed;

              final isLoading =
                  isCurrentAudio &&
                  (audioState.processingState == ProcessingState.loading ||
                      audioState.processingState == ProcessingState.buffering);

              return IconButton(
                onPressed: () async {
                  final cubit = context.read<AudioCubit>();

                  if (isPlaying) {
                    await cubit.pause();
                    return;
                  }

                  if (isLoading) {
                    return;
                  }

                  try {
                    await cubit.playAudio(
                      AudioSource.file(
                        recordePath,
                        tag: MediaItem(
                          id: recordePath,
                          title: s.error_recording,
                          album: s.your_note,
                        ),
                      ),
                    );
                  } catch (_) {
                    SnackbarHelper.showError(s.recording_playback_failed);
                  }
                },
                tooltip: isPlaying ? s.stop_audio : s.play_recording,
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                  foregroundColor: colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colorScheme.primary,
                        ),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                      ),
              );
            },
          ),
        ],
      ),
    );
  }
}
