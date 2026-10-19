import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:talqeen/core/utls/audio_state/audio_cubit.dart';
import 'package:talqeen/features/quran/data/models/error_bookmark_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../../../generated/l10n.dart';
import '../../../data/models/book_mark_model.dart';
import '../../manger/quran/quran_cubit.dart';

class AddBookmarkSheet extends StatefulWidget {
  final int surahNumber;
  final int verseNumber;
  final int? wordIndex;
  final String? wordText;

  const AddBookmarkSheet({
    super.key,
    required this.surahNumber,
    required this.verseNumber,
    this.wordIndex,
    this.wordText,
  });

  @override
  State<AddBookmarkSheet> createState() => _AddBookmarkSheetState();
}

class _AddBookmarkSheetState extends State<AddBookmarkSheet> {
  final TextEditingController _noteController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();

  String? _recordedPath;
  String? _loadedPlaybackPath;

  bool _isRecording = false;
  bool _isPlaying = false;

  Duration _recordingDuration = Duration.zero;
  Duration _audioPosition = Duration.zero;
  Duration _audioDuration = Duration.zero;

  Timer? _recordingTimer;

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  int _selectedColorValue = Colors.redAccent.value;

  final List<Color> _colors = [
    Colors.red,
    Colors.redAccent,
    Colors.pink,
    Colors.pinkAccent,
    Colors.orange,
    Colors.orangeAccent,
    Colors.deepOrange,
    Colors.amber,
    Colors.yellow,
    Colors.lime,
    Colors.green,
    Colors.greenAccent,
    Colors.teal,
    Colors.cyan,
    Colors.lightBlue,
    Colors.blue,
    Colors.blueAccent,
    Colors.indigo,
    Colors.deepPurple,
    Colors.purple,
    Colors.purpleAccent,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
  ];

  @override
  void initState() {
    super.initState();

    final player = context.read<AudioCubit>().player;

    _playerStateSubscription = player.playerStateStream.listen((playerState) {
      if (!mounted) return;

      setState(() {
        _isPlaying = playerState.playing;
      });

      if (playerState.processingState == ProcessingState.completed) {
        if (!mounted) return;

        setState(() {
          _isPlaying = false;
          _audioPosition = _audioDuration;
        });
      }
    });

    _positionSubscription = player.positionStream.listen((position) {
      if (!mounted) return;

      final duration = _audioDuration;

      setState(() {
        _audioPosition = position > duration && duration > Duration.zero
            ? duration
            : position;
      });
    });

    _durationSubscription = player.durationStream.listen((duration) {
      if (!mounted) return;

      setState(() {
        _audioDuration = duration ?? Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _audioRecorder.dispose();
    _noteController.dispose();

    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _audioRecorder.hasPermission();

      if (!hasPermission) {
        return;
      }

      final directory = await getApplicationDocumentsDirectory();

      final recordingsDirectory = Directory(
        p.join(directory.path, 'bookmark_recordings'),
      );

      if (!await recordingsDirectory.exists()) {
        await recordingsDirectory.create(recursive: true);
      }

      final filePath = p.join(
        recordingsDirectory.path,
        'bookmark_${DateTime.now().millisecondsSinceEpoch}.wav',
      );

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 44100,
          numChannels: 1,
          bitRate: 128000,
        ),
        path: filePath,
      );

      _recordingTimer?.cancel();

      if (!mounted) return;

      setState(() {
        _isRecording = true;
        _recordingDuration = Duration.zero;
      });

      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;

        setState(() {
          _recordingDuration += const Duration(seconds: 1);
        });
      });
    } catch (e, stackTrace) {
      print('START RECORDING ERROR: $e');
      print(stackTrace);
    }
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();

    try {
      final path = await _audioRecorder.stop();

      if (path == null) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      final file = File(path);

      if (!await file.exists()) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      final size = await file.length();

      if (size == 0) {
        if (!mounted) return;

        setState(() {
          _isRecording = false;
        });

        return;
      }

      if (!mounted) return;

      setState(() {
        _isRecording = false;
        _recordedPath = path;
        _loadedPlaybackPath = null;
        _audioPosition = Duration.zero;
        _audioDuration = Duration.zero;
      });
    } catch (e, stackTrace) {
      print('STOP RECORDING ERROR: $e');
      print(stackTrace);

      if (!mounted) return;

      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _deleteRecording() async {
    _recordingTimer?.cancel();

    final player = context.read<AudioCubit>().player;

    try {
      if (player.playing) {
        await player.stop();
      }

      if (_recordedPath != null) {
        final file = File(_recordedPath!);

        if (await file.exists()) {
          await file.delete();
        }
      }
    } catch (e, stackTrace) {
      print('DELETE RECORDING ERROR: $e');
      print(stackTrace);
    }

    if (!mounted) return;

    setState(() {
      _recordedPath = null;
      _loadedPlaybackPath = null;
      _isPlaying = false;
      _recordingDuration = Duration.zero;
      _audioPosition = Duration.zero;
      _audioDuration = Duration.zero;
    });
  }

  Future<void> _togglePlayback() async {
    final path = _recordedPath;

    if (path == null) {
      return;
    }

    final player = context.read<AudioCubit>().player;

    try {
      final file = File(path);

      if (!await file.exists()) {
        if (!mounted) return;

        setState(() {
          _recordedPath = null;
          _loadedPlaybackPath = null;
          _isPlaying = false;
          _audioPosition = Duration.zero;
          _audioDuration = Duration.zero;
        });

        return;
      }

      if (player.playing) {
        await player.pause();
        return;
      }

      if (_loadedPlaybackPath != path) {
        await player.setFilePath(
          path,
          tag: MediaItem(id: path, title: 'Record', album: 'Record'),
        );
        _loadedPlaybackPath = path;

        if (mounted) {
          setState(() {
            _audioPosition = Duration.zero;
          });
        }
      }

      if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);

        if (mounted) {
          setState(() {
            _audioPosition = Duration.zero;
          });
        }
      }

      await player.play();
    } catch (e, stackTrace) {
      print('BOOKMARK PLAYBACK ERROR: $e');
      print(stackTrace);

      if (!mounted) return;

      setState(() {
        _isPlaying = false;
      });
    }
  }

  Future<void> _seekAudio(double value) async {
    final player = context.read<AudioCubit>().player;

    final position = Duration(milliseconds: value.round());

    try {
      await player.seek(position);

      if (!mounted) return;

      setState(() {
        _audioPosition = position;
      });
    } catch (e, stackTrace) {
      print('BOOKMARK SEEK ERROR: $e');
      print(stackTrace);
    }
  }

  Future<void> _saveBookmark() async {
    final cubit = context.read<QuranCubit>();
    final isMemorizationSession = cubit.isMemorizationSession;

    if (_isRecording) {
      await _stopRecording();
      if (!mounted) return;
    }

    final recordedPath = _recordedPath;
    final note = _noteController.text.trim();

    print('BOOKMARK RECORDE: $recordedPath');

    if (isMemorizationSession &&
        widget.wordIndex != null &&
        widget.wordText != null) {
      final errorBookmark = ErrorBookmarkModel(
        surahNumber: widget.surahNumber,
        verseNumber: widget.verseNumber,
        wordIndex: widget.wordIndex!,
        color: _selectedColorValue,
        recorde: recordedPath,
        wordText: widget.wordText!,
        errorsData: jsonEncode([
          {
            'errorType': 'manual',
            'speechErrorType': 'note',
            'expectedPh': widget.wordText ?? '',
            'predictedPh': note,
            'expectedDuration': null,
            'actualDuration': null,
            'ruleNameAr': '',
            'ruleNameEn': '',
          },
        ]),
        createdAt: DateTime.now().toIso8601String(),
      );

      print('ERROR BOOKMARK MAP: ${errorBookmark.toMap()}');

      cubit.addErrorBookmarkToMemorizationSession(errorBookmark);

      if (mounted) {
        Navigator.pop(context);
      }

      return;
    }

    final bookmark = BookMarkModel(
      surahNumber: widget.surahNumber,
      verseNumber: widget.verseNumber,
      recorde: recordedPath,
      note: note.isEmpty ? null : note,
      colorValue: _selectedColorValue,
    );

    print('BOOKMARK MAP: ${bookmark.toMap()}');

    if (isMemorizationSession) {
      cubit.addBookmarkToMemorizationSession(bookmark);
    } else {
      cubit.addBookmark(bookmark);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return BlocBuilder<QuranCubit, QuranState>(
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  s.save_bookmark_title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _noteController,
                  decoration: InputDecoration(
                    hintText: s.add_note_optional,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                _buildRecordingSection(primaryColor, s),
                const SizedBox(height: 16),
                Text(
                  s.choose_bookmark_color,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    itemCount: _colors.length,
                    scrollDirection: Axis.horizontal,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final color = _colors[index];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColorValue = color.toARGB32();
                          });
                        },
                        child: CircleAvatar(
                          backgroundColor: color,
                          child: _selectedColorValue == color.toARGB32()
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _saveBookmark,
                    child: Text(
                      s.save_bookmark_button,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildRecordingSection(Color primaryColor, S s) {
    if (_isRecording) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _stopRecording,
                icon: const Icon(Icons.stop_rounded, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                s.recording_voice_note,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              _formatDuration(_recordingDuration),
              style: const TextStyle(
                fontFeatures: [FontFeature.tabularFigures()],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    if (_recordedPath != null) {
      final maxMilliseconds = _audioDuration.inMilliseconds > 0
          ? _audioDuration.inMilliseconds.toDouble()
          : 1.0;

      final currentMilliseconds = _audioPosition.inMilliseconds
          .clamp(0, _audioDuration.inMilliseconds)
          .toDouble();

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Material(
              color: Theme.of(context).colorScheme.primary,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: _togglePlayback,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 5,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 12,
                      ),
                      inactiveTrackColor: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.15),
                      activeTrackColor: Theme.of(context).colorScheme.primary,
                      thumbColor: Theme.of(context).colorScheme.primary,
                      overlayColor: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.12),
                    ),
                    child: Slider(
                      min: 0,
                      max: maxMilliseconds,
                      value: currentMilliseconds,
                      onChanged: _audioDuration == Duration.zero
                          ? null
                          : _seekAudio,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(_audioPosition),
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        _formatDuration(_audioDuration),
                        style: TextStyle(
                          fontSize: 11,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: _deleteRecording,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: _startRecording,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                s.add_audio_recording,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');

    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }
}