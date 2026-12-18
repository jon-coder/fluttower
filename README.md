<p align="center">
  <img src="ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png" width="112" alt="Fluttower app icon, a crystal-powered fortress tower">
</p>

<h1 align="center">Fluttower</h1>

<p align="center">
  A mobile tower defense game built with Flutter and Flame.
  <br>
  Build your defenses, protect the forest fortress, and survive five waves of enemies.
</p>

<p align="center">
  <a href="#gameplay">Gameplay</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#architecture">Architecture</a> ·
  <a href="#testing">Testing</a>
</p>

## Gameplay

<p align="center">
  <img src=".github/media/gameplay.gif" width="844" alt="Animated gameplay of the fifth wave in landscape mode, showing enemy movement, tower attacks, and earned coins">
  <br>
  <sub>Wave 5 in landscape mode, captured from the current game at 12.5 frames per second.</sub>
</p>

Fluttower is set in a stylized woodland fortress. Enemies follow a winding path across a **9 × 12 grid** while crystal-powered towers defend the gate. Each wave introduces stronger enemies, and coins earned in battle fund the next line of defense.

<p align="center">
  <img src=".github/media/preparation.png" width="260" alt="Portrait preparation screen with a selected tower, its attack range, and upgrade cost">
  &nbsp;
  <img src=".github/media/combat.png" width="260" alt="Portrait combat screen with enemies, health bars, and wave progress">
  <br>
  <sub>Preparation and combat in portrait mode.</sub>
</p>

The screenshots and GIF were captured from the Flutter game running a scripted match using its real simulation and rendering code. [View the completed five-wave victory](.github/media/victory.png).

### How to play

1. Select **Play** from the main menu. Each match begins with 10 lives and 100 coins.
2. Tap an available grass tile to build a tower for 50 coins. Position towers near the enemy path to cover strategic areas.
3. Select a tower to inspect its range and damage. Upgrade it between waves as your budget allows.
4. Select **Start wave** to begin combat. Towers attack automatically, and each defeated enemy rewards 10 coins.
5. Survive all five waves to win. Enemies that reach the gate cost one life each, and losing all lives ends the match.

### Features

- **Strategic tower placement** — a fixed enemy route with a grid-based building system and attack-range indicators.
- **Progressive combat** — five increasingly difficult waves, 45 enemies in total, and three tower upgrade levels.
- **Resource management** — coin rewards, tower purchase costs, and upgrade decisions between waves.
- **Original procedural artwork** — woodland terrain, crystal towers, animated beetles, projectiles, and combat effects drawn with Canvas.
- **Mobile-first interface** — portrait and landscape layouts, English and Brazilian Portuguese localization, screen-reader actions, and reduced-motion support.
- **Interactive menu and audio** — a dedicated main menu, looping menu and gameplay soundtracks, pause and resume, and replay or return-to-menu actions.

## Getting started

### Requirements

| Tool    | Version / requirement                                   |
| ------- | ------------------------------------------------------- |
| Flutter | 3.47.8 stable (validated toolchain)                     |
| Dart    | 3.13.7 or a compatible 3.x SDK                          |
| Android | Android SDK and an emulator or physical device          |
| iOS     | macOS, Xcode, and an iOS simulator or configured device |

### Run locally

From the project root, install the dependencies and start the application.

```sh
flutter doctor
flutter pub get
flutter devices
flutter run
```

To run on a specific connected device, use `flutter run -d DEVICE_ID` with an identifier from `flutter devices`.

### Build for Android

```sh
flutter build apk --debug
```

The generated APK is available at `build/app/outputs/flutter-apk/app-debug.apk`.

## Technology stack

| Technology                      | Role                                                                |
| ------------------------------- | ------------------------------------------------------------------- |
| Flutter                         | Application shell, menus, localized HUD, input, and accessibility   |
| Flame                           | Game loop, canvas rendering, and board interaction                  |
| Dart                            | Match simulation, combat, wave progression, and economy             |
| audioplayers                    | Looping background music and playback lifecycle                     |
| Flutter localization / intl     | English and Brazilian Portuguese translations and number formatting |
| flutter_test / integration_test | Unit, widget, visual regression, and device-level tests             |

## Architecture

The Flutter application owns navigation, theme, and lifecycle. Flame handles the board and game loop, while the Dart match model controls the rules. Combat events drive the rendering effects, keeping damage, rewards, and presentation aligned independently of the frame rate.

```text
lib/
├── main.dart                 # Application and match lifecycle
├── audio/
│   └── music_controller.dart # Serialized soundtrack playback
├── design/
│   └── game_theme.dart        # Shared palette, typography, and controls
├── game/
│   ├── tower_defense_game.dart # Flame game integration
│   ├── match_state.dart       # Match state and simulation
│   ├── board.dart             # Grid geometry and enemy route
│   ├── wave_controller.dart   # Wave scheduling and enemy spawning
│   ├── combat.dart            # Targeting and damage resolution
│   ├── economy.dart           # Coins and elimination rewards
│   ├── tower.dart             # Tower levels, range, and upgrades
│   ├── enemy.dart             # Enemy movement and health
│   └── rendering/             # Terrain, pieces, and animated effects
├── l10n/                      # Localization resources and generated API
└── ui/                        # Main menu, HUD, result, and board accessibility
```

### Soundtracks

| Asset                       | Playback                                    |
| --------------------------- | ------------------------------------------- |
| `assets/songs/menu.mp3`     | Loops while the main menu is visible        |
| `assets/songs/gameplay.mp3` | Loops during match preparation and gameplay |

A single [music controller](lib/audio/music_controller.dart) serializes playback operations, switches tracks when navigation changes, and coordinates audio with pause, resume, and application lifecycle events.

## Testing

Run static analysis and the automated test suite from the project root.

```sh
flutter analyze
flutter test
```

The suite includes board geometry, wave progression, combat and economy, complete match flows, localized controls, accessibility, visual regression, and music-controller behavior. Visual references are stored in [`test/goldens/game`](test/goldens/game).

For integration tests on a connected device, run:

```sh
flutter test integration_test/device_matrix_test.dart -d DEVICE_ID
```

### Current validation

| Check                                     | Status                |
| ----------------------------------------- | --------------------- |
| Static analysis                           | Passed                |
| Automated tests                           | 87 passed             |
| Android debug build                       | Passed                |
| Soundtrack assets in Android APK          | Verified              |
| Physical-device audio and loop validation | Planned for Sprint 13 |
