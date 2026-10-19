import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'audio_state.dart';

class AudioCubit extends Cubit<AudioState> {
  final AudioPlayer player;

  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _sequenceStateSubscription;

  AudioCubit(this.player) : super(AudioState.initial()) {
    player.setLoopMode(LoopMode.off);
    _listenToPlayer();
  }

  String? get currentAudioId => state.currentMediaItem?.id;

  void _listenToPlayer() {
    _playerStateSubscription = player.playerStateStream.listen((playerState) {
      emit(
        state.copyWith(
          processingState: playerState.processingState,
          isPlaying: playerState.playing,
        ),
      );
    });

    _durationSubscription = player.durationStream.listen((d) {
      emit(state.copyWith(duration: d ?? Duration.zero));
    });

    _positionSubscription = player.positionStream.listen((p) {
      emit(state.copyWith(position: p));
    });

    _sequenceStateSubscription = player.sequenceStateStream.listen(
      (sequenceState) {
        final index = sequenceState.currentIndex ?? 0;
        final mediaItem = sequenceState.currentSource?.tag as MediaItem?;
        emit(
          state.copyWith(
            currentIndex: index,
            currentMediaItem: mediaItem,
          ),
        );
      },
    );
  }

  /// ✅ تشغيل مصدر صوتي واحد (آية واحدة أو ملف واحد)
  Future<void> playAudio(AudioSource source) async {
    try {
      await player.setAudioSource(source);
      await player.play();
    } catch (e) {
      // ignore: avoid_print
      print('Error playing audio source: $e');
      emit(AudioState.initial());
    }
  }

  /// ✅ تشغيل قائمة تشغيل كاملة مع تحميل مسبق لجميع المصادر (Gapless)
  Future<void> setAndPlayPlaylist(
    List<AudioSource> sources, {
    int initialIndex = 0,
  }) async {
    try {
      await player.setAudioSources(
        sources,
        initialIndex: initialIndex,
        initialPosition: Duration.zero,
        preload: true, // ⚡️ تحميل كامل مسبق
      );
      await player.play();
    } catch (e) {
      // ignore: avoid_print
      print('Error setting playlist: $e');
      emit(AudioState.initial());
    }
  }

  Future<void> pause() async => await player.pause();
  Future<void> resume() async => await player.play();
  Future<void> stop() async => await player.stop();

  Future<void> seek(Duration position, {int? index}) async {
    await player.seek(position, index: index);
  }

  Future<void> seekToNext() async => await player.seekToNext();
  Future<void> seekToPrevious() async => await player.seekToPrevious();

  @override
  Future<void> close() {
    _playerStateSubscription?.cancel();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _sequenceStateSubscription?.cancel();
    player.dispose();
    return super.close();
  }
}