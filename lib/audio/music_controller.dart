import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum MusicTrack {
  menu('songs/menu.mp3'),
  gameplay('songs/gameplay.mp3');

  const MusicTrack(this.asset);

  final String asset;
}

abstract interface class MusicBackend {
  Future<void> setLooping();
  Future<void> play(String asset);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> dispose();
}

class _AudioPlayerBackend implements MusicBackend {
  AudioPlayer? _instance;

  // Music needs no position stream; avoid polling the native player every frame.
  AudioPlayer get _player =>
      _instance ??= (AudioPlayer()..positionUpdater = null);

  @override
  Future<void> setLooping() => _player.setReleaseMode(ReleaseMode.loop);

  @override
  Future<void> play(String asset) => _player.play(AssetSource(asset));

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() async {
    await _instance?.stop();
  }

  @override
  Future<void> dispose() async {
    await _instance?.dispose();
  }
}

class MusicController {
  MusicController({MusicBackend? backend})
    : _backend = backend ?? _AudioPlayerBackend();

  final MusicBackend _backend;
  Future<void> _pending = Future.value();
  Future<void>? _disposal;
  ({MusicTrack track, bool playing})? _requested;
  MusicTrack? _loadedTrack;
  bool _playing = false;
  bool _loopConfigured = false;
  bool _needsStop = false;

  Future<void> update({required MusicTrack track, required bool playing}) {
    if (_disposal != null) return _disposal!;
    final request = (track: track, playing: playing);
    if (_requested == request) return _pending;
    _requested = request;

    // Serialize native calls and skip requests superseded while waiting.
    return _pending = _pending.then((_) async {
      if (_disposal != null || _requested != request) return;
      try {
        if (_needsStop || (_loadedTrack != null && _loadedTrack != track)) {
          await _stop();
        }
        if (_disposal != null || _requested != request) return;
        if (!playing) {
          if (_playing) {
            await _backend.pause();
            _playing = false;
          }
          return;
        }
        if (_loadedTrack == track) {
          if (!_playing) {
            await _backend.resume();
            _playing = true;
          }
          return;
        }
        if (!_loopConfigured) {
          await _backend.setLooping();
          _loopConfigured = true;
        }
        if (_disposal != null || _requested != request) return;
        await _backend.play(track.asset);
        _loadedTrack = track;
        _playing = true;
      } catch (error) {
        debugPrint('Music playback failed: $error');
        // A failed native operation may have partially succeeded. Stop before
        // accepting new playback and allow the same request to be retried.
        _needsStop = true;
        if (_requested == request) _requested = null;
        try {
          await _stop();
        } catch (error) {
          debugPrint('Music stop failed: $error');
        }
      }
    });
  }

  Future<void> _stop() async {
    await _backend.stop();
    _loadedTrack = null;
    _playing = false;
    _needsStop = false;
  }

  Future<void> dispose() => _disposal ??= _pending.then((_) async {
    try {
      await _stop();
    } catch (error) {
      debugPrint('Music stop failed: $error');
    } finally {
      try {
        await _backend.dispose();
      } catch (error) {
        debugPrint('Music disposal failed: $error');
      }
    }
  });
}
