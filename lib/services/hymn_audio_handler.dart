import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class HymnAudioHandler extends BaseAudioHandler with SeekHandler {
  HymnAudioHandler() {
    _init();
  }

  final AudioPlayer _player = AudioPlayer();

  VoidCallback? onSkipNextCallback;
  VoidCallback? onSkipPreviousCallback;
  VoidCallback? onCompletedCallback;
  void Function(String message)? onErrorCallback;

  bool _hasPrev = false;
  bool _hasNext = false;

  AudioPlayer get player => _player;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<bool> get playingStream => _player.playingStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  Duration get currentPosition => _player.position;
  Duration? get currentDuration => _player.duration;
  bool get isPlaying => _player.playing;
  double get volume => _player.volume;

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {}

    _player.playbackEventStream.listen(
      _broadcastState,
      onError: (Object e, StackTrace st) {
        onErrorCallback?.call('No se pudo cargar o reproducir este audio.');
      },
    );

    _player.playingStream.listen((_) {
      _broadcastState(_player.playbackEvent);
    });

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        onCompletedCallback?.call();
      }
    });

    _player.durationStream.listen((dur) {
      final current = mediaItem.value;
      if (current != null && dur != null && current.duration != dur) {
        mediaItem.add(current.copyWith(duration: dur));
      }
    });
  }

  void _broadcastState(PlaybackEvent event) {
    final playing = _player.playing;
    final controls = <MediaControl>[
      if (_hasPrev) MediaControl.skipToPrevious,
      playing ? MediaControl.pause : MediaControl.play,
      if (_hasNext) MediaControl.skipToNext,
      MediaControl.stop,
    ];

    final compactIndices = <int>[];
    if (_hasPrev) compactIndices.add(0);
    compactIndices.add(_hasPrev ? 1 : 0);
    if (_hasNext) {
      compactIndices.add(_hasPrev ? 2 : 1);
    }

    playbackState.add(playbackState.value.copyWith(
      controls: controls,
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.playPause,
      },
      androidCompactActionIndices: compactIndices.take(3).toList(),
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    ));
  }

  Future<void> playUrl({
    required String url,
    required String title,
    required String artist,
    required String album,
    String? artUri,
    bool hasPrev = false,
    bool hasNext = false,
  }) async {
    _hasPrev = hasPrev;
    _hasNext = hasNext;

    final parsedArt = (artUri != null && artUri.isNotEmpty)
        ? Uri.tryParse(artUri)
        : null;

    mediaItem.add(MediaItem(
      id: url,
      title: title,
      artist: artist,
      album: album,
      artUri: parsedArt,
    ));

    try {
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      await _player.play();
      _broadcastState(_player.playbackEvent);
    } catch (e) {
      _broadcastState(_player.playbackEvent);
      rethrow;
    }
  }

  Future<void> setVolume(double value) => _player.setVolume(value.clamp(0.0, 1.0));

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    onSkipNextCallback?.call();
  }

  @override
  Future<void> skipToPrevious() async {
    onSkipPreviousCallback?.call();
  }
}

Future<HymnAudioHandler> initHymnAudioService() async {
  try {
    return await AudioService.init(
      builder: () => HymnAudioHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.daniel.HimnarioMR.media',
        androidNotificationChannelName: 'Reproducción de Himnos y Alabanzas',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'drawable/ic_stat_music',
      ),
    );
  } catch (e, st) {
    debugPrint('AudioService.init error: $e\n$st');
    // Respaldo limpio para entornos de prueba o plataformas sin servicio nativo
    return HymnAudioHandler();
  }
}
