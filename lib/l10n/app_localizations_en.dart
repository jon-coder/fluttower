// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get play => 'Play';

  @override
  String get mainMenu => 'Main menu';

  @override
  String get leaveMatchTitle => 'Leave match?';

  @override
  String get leaveMatchDescription => 'Progress in this match will be lost.';

  @override
  String get cancel => 'Cancel';

  @override
  String livesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lives $count',
      one: 'Life $count',
      zero: 'Lives $count',
    );
    return '$_temp0';
  }

  @override
  String coinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Coins $count',
      one: 'Coin $count',
      zero: 'Coins $count',
    );
    return '$_temp0';
  }

  @override
  String waveCount(int current, int total) {
    return 'Wave $current/$total';
  }

  @override
  String get preparation => 'Preparation';

  @override
  String get activeWave => 'In combat';

  @override
  String get interval => 'Intermission';

  @override
  String get paused => 'Paused';

  @override
  String get finished => 'Match finished';

  @override
  String get startWave => 'Start wave';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get construction => 'Build a tower';

  @override
  String buildInstruction(int cost) {
    String _temp0 = intl.Intl.pluralLogic(
      cost,
      locale: localeName,
      other: '$cost coins',
      one: '$cost coin',
    );
    return 'Tap the grass to build for $_temp0.';
  }

  @override
  String get blockedRoad => 'The road blocks construction.';

  @override
  String get insufficientBuild => 'Not enough coins to build.';

  @override
  String towerLevel(int level) {
    return 'Tower · Level $level';
  }

  @override
  String towerStats(int damage, double range) {
    final intl.NumberFormat rangeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String rangeString = rangeNumberFormat.format(range);

    return 'Damage $damage · Range $rangeString';
  }

  @override
  String nextStats(int damage, double range) {
    final intl.NumberFormat rangeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String rangeString = rangeNumberFormat.format(range);

    return 'Next: damage $damage · range $rangeString';
  }

  @override
  String upgrade(int cost) {
    return 'Upgrade ($cost)';
  }

  @override
  String get insufficientUpgrade => 'Not enough coins';

  @override
  String get maxLevel => 'Maximum level';

  @override
  String enemiesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enemies remaining',
      one: '1 enemy remaining',
      zero: 'No enemies remaining',
    );
    return '$_temp0';
  }

  @override
  String waveProgress(int completed, int total) {
    return 'Wave progress: $completed/$total';
  }

  @override
  String get pausedTitle => 'Match paused';

  @override
  String get pausedDescription => 'Resume when you are ready.';

  @override
  String get victory => 'Victory!';

  @override
  String get defeat => 'Defeat!';

  @override
  String get victoryDescription =>
      'You defended the fortress through all five waves.';

  @override
  String get defeatDescription => 'The fortress lost all its lives.';

  @override
  String get playAgain => 'Play again';

  @override
  String resultSummary(int current, int total, int lives) {
    String _temp0 = intl.Intl.pluralLogic(
      lives,
      locale: localeName,
      other: '$lives lives',
      one: '1 life',
      zero: '0 lives',
    );
    return 'Wave $current/$total · $_temp0';
  }

  @override
  String get entrance => 'ENTRANCE';

  @override
  String get base => 'BASE';

  @override
  String boardLabel(String entrance, String base) {
    return 'Defense board. $entrance to $base.';
  }

  @override
  String reward(int coins) {
    return '+$coins';
  }

  @override
  String get gateIntact => 'Fortress gate intact';

  @override
  String get gateDamaged => 'Fortress gate damaged';

  @override
  String buildCell(int column, int row, int cost) {
    return 'Build tower at column $column, row $row, for $cost coins';
  }

  @override
  String towerCell(int level, int column, int row) {
    return 'Select level $level tower at column $column, row $row';
  }

  @override
  String roadCell(int column, int row) {
    return 'Road at column $column, row $row. Construction blocked.';
  }

  @override
  String unaffordableCell(int column, int row) {
    return 'Grass at column $column, row $row. Not enough coins.';
  }
}
