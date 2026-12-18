import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluttower/audio/music_controller.dart';

import 'support/fake_music_backend.dart';

void main() {
  late FakeMusicBackend backend;
  late MusicController music;

  setUp(() {
    backend = FakeMusicBackend();
    music = MusicController(backend: backend);
  });
  tearDown(() => music.dispose());

  test('menu plays in loop', () async {
    await music.update(track: MusicTrack.menu, playing: true);
    expect(backend.calls, ['loop', 'play:songs/menu.mp3']);
    expect(backend.currentAsset, 'songs/menu.mp3');
    expect(backend.isPlaying, isTrue);
  });

  test('switch stops menu before gameplay starts', () async {
    await music.update(track: MusicTrack.menu, playing: true);
    await music.update(track: MusicTrack.gameplay, playing: true);
    expect(backend.calls, [
      'loop',
      'play:songs/menu.mp3',
      'stop',
      'play:songs/gameplay.mp3',
    ]);
    expect(backend.currentAsset, 'songs/gameplay.mp3');
  });

  test('same track is not restarted', () async {
    await music.update(track: MusicTrack.gameplay, playing: true);
    await music.update(track: MusicTrack.gameplay, playing: true);
    expect(backend.calls, ['loop', 'play:songs/gameplay.mp3']);
  });

  test('pause and resume preserve track', () async {
    await music.update(track: MusicTrack.gameplay, playing: true);
    await music.update(track: MusicTrack.gameplay, playing: false);
    expect(backend.isPlaying, isFalse);
    await music.update(track: MusicTrack.gameplay, playing: true);
    expect(backend.calls, [
      'loop',
      'play:songs/gameplay.mp3',
      'pause',
      'resume',
    ]);
    expect(backend.currentAsset, 'songs/gameplay.mp3');
  });

  test('a new track is not started while backgrounded', () async {
    await music.update(track: MusicTrack.menu, playing: true);
    await music.update(track: MusicTrack.gameplay, playing: false);
    expect(backend.currentAsset, isNull);
    expect(backend.isPlaying, isFalse);
    await music.update(track: MusicTrack.gameplay, playing: true);
    expect(backend.calls, [
      'loop',
      'play:songs/menu.mp3',
      'stop',
      'play:songs/gameplay.mp3',
    ]);
  });

  test('rapid updates leave only latest track playing', () async {
    backend.playGate = Completer<void>();
    final starting = music.update(track: MusicTrack.menu, playing: true);
    await Future<void>.delayed(Duration.zero);
    expect(backend.calls, contains('play:songs/menu.mp3'));
    final switching = music.update(track: MusicTrack.gameplay, playing: true);
    final pausing = music.update(track: MusicTrack.gameplay, playing: false);
    expect(backend.calls, ['loop', 'play:songs/menu.mp3']);
    backend.playGate!.complete();
    await Future.wait([starting, switching, pausing]);
    expect(backend.calls, ['loop', 'play:songs/menu.mp3', 'stop']);
    expect(backend.isPlaying, isFalse);
    await music.update(track: MusicTrack.gameplay, playing: true);
    expect(backend.currentAsset, 'songs/gameplay.mp3');
  });

  test('failed playback can recover', () async {
    backend.failNextPlay = true;
    await music.update(track: MusicTrack.menu, playing: true);
    expect(backend.isPlaying, isFalse);
    await music.update(track: MusicTrack.menu, playing: true);
    expect(backend.currentAsset, 'songs/menu.mp3');
    expect(backend.isPlaying, isTrue);
  });

  test(
    'failed stop never starts the new track before stopping old audio',
    () async {
      await music.update(track: MusicTrack.menu, playing: true);
      backend.failNextStop = true;
      await music.update(track: MusicTrack.gameplay, playing: true);
      expect(
        backend.calls.where((call) => call == 'play:songs/gameplay.mp3'),
        isEmpty,
      );
      await music.update(track: MusicTrack.gameplay, playing: true);
      expect(backend.currentAsset, 'songs/gameplay.mp3');
    },
  );

  test('dispose stops and releases exactly once', () async {
    await music.update(track: MusicTrack.menu, playing: true);
    final first = music.dispose();
    final second = music.dispose();
    await Future.wait([first, second]);
    await music.update(track: MusicTrack.gameplay, playing: true);
    expect(backend.calls, ['loop', 'play:songs/menu.mp3', 'stop', 'dispose']);
    expect(backend.isPlaying, isFalse);
  });

  test(
    'dispose during pending play prevents queued track from starting',
    () async {
      backend.playGate = Completer<void>();
      final starting = music.update(track: MusicTrack.menu, playing: true);
      await Future<void>.delayed(Duration.zero);
      final switching = music.update(track: MusicTrack.gameplay, playing: true);
      final disposing = music.dispose();
      backend.playGate!.complete();
      await Future.wait([starting, switching, disposing]);
      expect(backend.calls, ['loop', 'play:songs/menu.mp3', 'stop', 'dispose']);
      expect(backend.isPlaying, isFalse);
    },
  );
}
