import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';

const url = 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3';

@immutable
class DemoPlaybackState {
  const DemoPlaybackState({
    required this.playing,
    required this.isLoading,
    required this.isCompleted,
    required this.isSimulated,
  });

  final bool playing;
  final bool isLoading;
  final bool isCompleted;
  final bool isSimulated;
}

class AudioPlayerManager {
  static const Duration _simulatedTotal = Duration(minutes: 3, seconds: 42);
  static const Duration _simulatedBuffered = Duration(minutes: 2, seconds: 15);

  AudioPlayer? _player;
  StreamSubscription<DurationState>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  Timer? _simulationTimer;
  Timer? _loadTimeoutTimer;

  bool _isSimulated = false;
  bool _disposed = false;
  bool _simulatedPlaying = false;
  Duration _simulatedProgress = const Duration(seconds: 27);
  Duration _currentProgress = Duration.zero;
  Duration _currentTotal = Duration.zero;

  final _durationSubject = BehaviorSubject<DurationState>.seeded(
    const DurationState(
      progress: Duration.zero,
      buffered: Duration.zero,
      total: Duration.zero,
    ),
  );

  final _playbackSubject = BehaviorSubject<DemoPlaybackState>.seeded(
    const DemoPlaybackState(
      playing: false,
      isLoading: true,
      isCompleted: false,
      isSimulated: false,
    ),
  );

  Stream<DurationState> get durationState => _durationSubject.stream;
  Stream<DemoPlaybackState> get playbackState => _playbackSubject.stream;

  void init() {
    try {
      final player = AudioPlayer();
      _player = player;
      final audioDurationStream =
          Rx.combineLatest2<Duration, PlaybackEvent, DurationState>(
        player.positionStream,
        player.playbackEventStream,
        (position, playbackEvent) => DurationState(
          progress: position,
          buffered: playbackEvent.bufferedPosition,
          total: playbackEvent.duration,
        ),
      );
      _durationSub = audioDurationStream.listen((state) {
        if (_disposed || _isSimulated) return;
        _currentProgress = state.progress;
        _currentTotal = state.total ?? Duration.zero;
        _durationSubject.add(state);
      });
      _playerStateSub = player.playerStateStream.listen((state) {
        if (_disposed || _isSimulated) return;
        final processing = state.processingState;
        _playbackSubject.add(
          DemoPlaybackState(
            playing: state.playing,
            isLoading: processing == ProcessingState.loading ||
                processing == ProcessingState.buffering,
            isCompleted: processing == ProcessingState.completed,
            isSimulated: false,
          ),
        );
      });
    } catch (e) {
      debugPrint('AudioPlayer unavailable, using simulated playback: $e');
      _enableSimulation();
    }
  }

  Future<void> load() async {
    if (_disposed || _isSimulated) return;
    final player = _player;
    if (player == null) {
      _enableSimulation();
      return;
    }
    _loadTimeoutTimer?.cancel();
    _loadTimeoutTimer = Timer(const Duration(seconds: 6), () {
      if (!_disposed && !_isSimulated) {
        debugPrint('Timed out loading audio source, switching to demo timer');
        _enableSimulation();
      }
    });
    try {
      await player.setUrl(url);
      _loadTimeoutTimer?.cancel();
      _loadTimeoutTimer = null;
    } catch (e) {
      _loadTimeoutTimer?.cancel();
      _loadTimeoutTimer = null;
      debugPrint('Error loading audio source, switching to demo timer: $e');
      if (!_disposed) {
        _enableSimulation();
      }
    }
  }

  void _enableSimulation() {
    if (_disposed || _isSimulated) return;
    _isSimulated = true;
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    _currentProgress = _simulatedProgress;
    _currentTotal = _simulatedTotal;
    _emitSimulatedState();
  }

  void _emitSimulatedState() {
    if (_disposed) return;
    final buffered = _simulatedProgress > _simulatedBuffered
        ? _simulatedProgress
        : _simulatedBuffered;
    _durationSubject.add(
      DurationState(
        progress: _simulatedProgress,
        buffered: buffered,
        total: _simulatedTotal,
      ),
    );
    _playbackSubject.add(
      DemoPlaybackState(
        playing: _simulatedPlaying,
        isLoading: false,
        isCompleted: _simulatedProgress >= _simulatedTotal,
        isSimulated: true,
      ),
    );
  }

  Future<void> play() async {
    if (_disposed) return;
    if (_isSimulated) {
      if (_simulatedProgress >= _simulatedTotal) {
        _simulatedProgress = Duration.zero;
      }
      _simulatedPlaying = true;
      _simulationTimer?.cancel();
      _simulationTimer = Timer.periodic(
        const Duration(milliseconds: 200),
        (_) {
          if (_disposed || !_simulatedPlaying) return;
          final next = _simulatedProgress + const Duration(milliseconds: 200);
          if (next >= _simulatedTotal) {
            _simulatedProgress = _simulatedTotal;
            _simulatedPlaying = false;
            _simulationTimer?.cancel();
          } else {
            _simulatedProgress = next;
          }
          _currentProgress = _simulatedProgress;
          _emitSimulatedState();
        },
      );
      _emitSimulatedState();
      return;
    }
    try {
      await _player?.play();
    } catch (e) {
      debugPrint('Error playing audio, switching to demo timer: $e');
      _enableSimulation();
      await play();
    }
  }

  Future<void> pause() async {
    if (_disposed) return;
    if (_isSimulated) {
      _simulatedPlaying = false;
      _simulationTimer?.cancel();
      _emitSimulatedState();
      return;
    }
    await _player?.pause();
  }

  Future<void> seek(Duration position) async {
    if (_disposed) return;
    final maxDuration = _isSimulated ? _simulatedTotal : _currentTotal;
    var clamped = position.isNegative ? Duration.zero : position;
    if (maxDuration > Duration.zero && clamped > maxDuration) {
      clamped = maxDuration;
    }
    if (_isSimulated) {
      _simulatedProgress = clamped;
      _currentProgress = clamped;
      _emitSimulatedState();
      return;
    }
    await _player?.seek(clamped);
  }

  Future<void> seekBy(Duration delta) {
    return seek(_currentProgress + delta);
  }

  void dispose() {
    _disposed = true;
    _loadTimeoutTimer?.cancel();
    _loadTimeoutTimer = null;
    _simulationTimer?.cancel();
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    _durationSubject.close();
    _playbackSubject.close();
    try {
      _player?.dispose();
    } catch (_) {}
  }
}

class DurationState {
  const DurationState({
    required this.progress,
    required this.buffered,
    this.total,
  });
  final Duration progress;
  final Duration buffered;
  final Duration? total;
}
