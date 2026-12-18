import 'package:fluttower/audio/music_controller.dart';
import 'package:fluttower/main.dart';

import 'fake_music_backend.dart';

MyApp testApp({FakeMusicBackend? backend}) => MyApp(
  musicController: MusicController(backend: backend ?? FakeMusicBackend()),
);
