import 'dart:async';

import 'package:fluttower/audio/music_controller.dart';

class FakeMusicBackend implements MusicBackend {
  final List<String> calls = [];
  Completer<void>? playGate;
  bool failNextPlay = false;
  bool failNextStop = false;
  String? currentAsset;
  bool isPlaying = false;

  @override
  Future<void> setLooping() async => calls.add('loop');

  @override
  Future<void> play(String asset) async {
    calls.add('play:$asset');
    if (currentAsset != null) throw StateError('Previous track still loaded');
    if (failNextPlay) {
      failNextPlay = false;
      throw StateError('Playback failed');
    }
    await playGate?.future;
    currentAsset = asset;
    isPlaying = true;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    isPlaying = false;
  }

  @override
  Future<void> resume() async {
    calls.add('resume');
    if (currentAsset == null) throw StateError('No track to resume');
    isPlaying = true;
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    if (failNextStop) {
      failNextStop = false;
      throw StateError('Stop failed');
    }
    currentAsset = null;
    isPlaying = false;
  }

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    currentAsset = null;
    isPlaying = false;
  }
}
