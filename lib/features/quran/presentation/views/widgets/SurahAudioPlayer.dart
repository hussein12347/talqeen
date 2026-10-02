import 'dart:async';
import 'package:talqeen/features/quran/data/models/audio_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../../core/services/local_storage_helper.dart';
import '../../../../../core/utls/audio_state/audio_cubit.dart';
import '../../../../../core/utls/audio_state/audio_state.dart';
import '../../../../../core/utls/functions/is_arabic.dart';
import '../../../../../core/utls/styles/app_styles.dart';
import '../../../../../generated/l10n.dart';
import '../../manger/audio/audio_quran_cubit.dart';
import '../../manger/audio/audio_quran_state.dart';

class SurahAudioPlayer extends StatefulWidget {
  final List<AudioModel> audios;
  final bool isVisible;

  const SurahAudioPlayer({
    super.key,
    required this.audios,
    required this.isVisible,
  });

  @override
  State<SurahAudioPlayer> createState() => _SurahAudioPlayerState();
}

class _SurahAudioPlayerState extends State<SurahAudioPlayer> {
  bool _showLoadingIndicator = false;
  Timer? _loadingTimer;
  Timer? _uiUpdateTimer;

  @override
  void initState() {
    super.initState();
    _uiUpdateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && context.read<QuranPlayerCubit>().sleepEndTime != null) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    _uiUpdateTimer?.cancel();
    super.dispose();
  }

  void _handleAudioStateChange(AudioState audioState) {
    final isCurrentlyLoading =
        audioState.processingState == ProcessingState.buffering ||
        audioState.processingState == ProcessingState.loading;

    if (isCurrentlyLoading) {
      if (!_showLoadingIndicator &&
          (_loadingTimer == null || !_loadingTimer!.isActive)) {
        _loadingTimer = Timer(const Duration(milliseconds: 200), () {
          if (mounted) {
            setState(() {
              _showLoadingIndicator = true;
            });
          }
        });
      }
    } else {
      _loadingTimer?.cancel();
      if (_showLoadingIndicator) {
        setState(() {
          _showLoadingIndicator = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AudioCubit, AudioState>(
      listener: (context, audioState) => _handleAudioStateChange(audioState),
      child: BlocBuilder<QuranPlayerCubit, QuranPlayerState>(
        builder: (context, quranState) {
          final audioState = context.watch<AudioCubit>().state;

          if (quranState.currentSurahId == null ||
              quranState.currentVerse == null) {
            return const SizedBox.shrink();
          }

          final reciter = quranState.currentReciter ?? widget.audios.first;

          return AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: widget.isVisible
                ? _buildPlayerUI(context, quranState, audioState, reciter)
                : const SizedBox.shrink(),
          );
        },
      ),
    );
  }

  Widget _buildPlayerUI(
    BuildContext context,
    QuranPlayerState quranState,
    AudioState audioState,
    AudioModel reciter,
  ) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 15,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildPlayPauseButton(context, audioState),
              const SizedBox(width: 12),
              Expanded(child: _buildReciterInfo(context, quranState, reciter)),
              _buildTimerIndicator(context),
              _buildStopButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayPauseButton(BuildContext context, AudioState audioState) {
    final theme = Theme.of(context);
    final audioCubit = context.read<AudioCubit>();

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: _showLoadingIndicator
          ? Padding(
              padding: const EdgeInsets.all(14.0),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: theme.colorScheme.primary,
                ),
              ),
            )
          : IconButton(
              iconSize: 32,
              padding: const EdgeInsets.all(12),
              onPressed: () {
                if (audioState.isPlaying) {
                  audioCubit.pause();
                } else {
                  audioCubit.resume();
                }
              },
              icon: Icon(
                audioState.isPlaying
                    ? CupertinoIcons.pause_solid
                    : CupertinoIcons.play_arrow_solid,
                color: theme.colorScheme.primary,
              ),
            ),
    );
  }

  Widget _buildReciterInfo(
    BuildContext context,
    QuranPlayerState quranState,
    AudioModel reciter,
  ) {
    final theme = Theme.of(context);
    final quranPlayerCubit = context.read<QuranPlayerCubit>();
    final s = S.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _showReciterDialog(context, quranPlayerCubit, reciter),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
            backgroundImage: AssetImage("assets/images/png/${reciter.id}.jpg"),
            onBackgroundImageError: (_, _) => const Icon(Icons.person),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LanguageHelper.isArabic() ? reciter.nameAr! : reciter.nameEn!,
                  style: AppStyles.medium18(context).copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${s.surah} ${quranState.currentSurahId ?? '-'} | ${s.verse} ${quranState.currentVerse ?? '-'}',
                  style: AppStyles.regular14(
                    context,
                  ).copyWith(fontSize: 12, color: theme.hintColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerIndicator(BuildContext context) {
    final quranPlayerCubit = context.read<QuranPlayerCubit>();
    final endTime = quranPlayerCubit.sleepEndTime;

    if (endTime == null) return const SizedBox.shrink();

    final remaining = endTime.difference(DateTime.now());
    if (remaining.isNegative) return const SizedBox.shrink();

    final minutes = remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = (remaining.inSeconds % 60).toString().padLeft(2, '0');
    final errorColor = Theme.of(context).colorScheme.error;

    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        onTap: () {
          quranPlayerCubit.cancelTimer();
          setState(() {});
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: errorColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(CupertinoIcons.timer, size: 14, color: errorColor),
              const SizedBox(width: 4),
              Text(
                "$minutes:$seconds",
                style: TextStyle(
                  color: errorColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                CupertinoIcons.xmark_circle_fill,
                size: 14,
                color: errorColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStopButton(BuildContext context) {
    final quranPlayerCubit = context.read<QuranPlayerCubit>();
    return IconButton(
      tooltip: S.of(context).stop,
      iconSize: 26,
      onPressed: () {
        quranPlayerCubit.stop();
      },
      icon: Icon(CupertinoIcons.stop_circle_fill, color: Colors.grey[400]),
    );
  }

  void _showReciterDialog(
    BuildContext context,
    QuranPlayerCubit quranPlayerCubit,
    AudioModel currentReciter,
  ) {
    final theme = Theme.of(context);
    final ItemScrollController scrollController = ItemScrollController();
    final selectedIndex = widget.audios.indexWhere(
      (r) => r.id == currentReciter.id,
    );

    showDialog(
      context: context,
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (selectedIndex != -1) {
            scrollController.scrollTo(
              index: selectedIndex,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          }
        });

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: theme.cardColor,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 40,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  LanguageHelper.isArabic() ? "اختر القارئ" : "Select Reciter",
                  style: AppStyles.bold20(
                    context,
                  ).copyWith(color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ScrollablePositionedList.builder(
                    itemCount: widget.audios.length,
                    itemScrollController: scrollController,
                    itemBuilder: (context, index) {
                      final reciter = widget.audios[index];
                      final isSelected = reciter.id == currentReciter.id;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () async {
                            quranPlayerCubit.changeReciter(reciter);
                            await LocalStorageHelper.saveLastReciter(
                              reciter.id.toString(),
                            );
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 8,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: 0.2),
                                  backgroundImage: AssetImage(
                                    "assets/images/png/${reciter.id}.jpg",
                                  ),
                                  onBackgroundImageError: (_, _) =>
                                      const Icon(Icons.person),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        LanguageHelper.isArabic()
                                            ? reciter.nameAr!
                                            : reciter.nameEn!,
                                        style: AppStyles.medium18(context)
                                            .copyWith(
                                              color: isSelected
                                                  ? theme.colorScheme.primary
                                                  : theme
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.color,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        LanguageHelper.isArabic()
                                            ? "${reciter.musshafTypeAr} - ${reciter.rewayaAr}"
                                            : '${reciter.musshafTypeEn} - ${reciter.rewayaEn}',
                                        style: AppStyles.regular14(
                                          context,
                                        ).copyWith(color: theme.hintColor),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: theme.colorScheme.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
