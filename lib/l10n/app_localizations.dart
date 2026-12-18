import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
    Locale('pt', 'BR'),
  ];

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenu;

  /// No description provided for @leaveMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave match?'**
  String get leaveMatchTitle;

  /// No description provided for @leaveMatchDescription.
  ///
  /// In en, this message translates to:
  /// **'Progress in this match will be lost.'**
  String get leaveMatchDescription;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @livesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Lives {count}} =1{Life {count}} other{Lives {count}}}'**
  String livesCount(int count);

  /// No description provided for @coinsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Coins {count}} =1{Coin {count}} other{Coins {count}}}'**
  String coinsCount(int count);

  /// No description provided for @waveCount.
  ///
  /// In en, this message translates to:
  /// **'Wave {current}/{total}'**
  String waveCount(int current, int total);

  /// No description provided for @preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparation;

  /// No description provided for @activeWave.
  ///
  /// In en, this message translates to:
  /// **'In combat'**
  String get activeWave;

  /// No description provided for @interval.
  ///
  /// In en, this message translates to:
  /// **'Intermission'**
  String get interval;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Match finished'**
  String get finished;

  /// No description provided for @startWave.
  ///
  /// In en, this message translates to:
  /// **'Start wave'**
  String get startWave;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @construction.
  ///
  /// In en, this message translates to:
  /// **'Build a tower'**
  String get construction;

  /// No description provided for @buildInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap the grass to build for {cost, plural, =1{{cost} coin} other{{cost} coins}}.'**
  String buildInstruction(int cost);

  /// No description provided for @blockedRoad.
  ///
  /// In en, this message translates to:
  /// **'The road blocks construction.'**
  String get blockedRoad;

  /// No description provided for @insufficientBuild.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins to build.'**
  String get insufficientBuild;

  /// No description provided for @towerLevel.
  ///
  /// In en, this message translates to:
  /// **'Tower · Level {level}'**
  String towerLevel(int level);

  /// No description provided for @towerStats.
  ///
  /// In en, this message translates to:
  /// **'Damage {damage} · Range {range}'**
  String towerStats(int damage, double range);

  /// No description provided for @nextStats.
  ///
  /// In en, this message translates to:
  /// **'Next: damage {damage} · range {range}'**
  String nextStats(int damage, double range);

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade ({cost})'**
  String upgrade(int cost);

  /// No description provided for @insufficientUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get insufficientUpgrade;

  /// No description provided for @maxLevel.
  ///
  /// In en, this message translates to:
  /// **'Maximum level'**
  String get maxLevel;

  /// No description provided for @enemiesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No enemies remaining} =1{1 enemy remaining} other{{count} enemies remaining}}'**
  String enemiesRemaining(int count);

  /// No description provided for @waveProgress.
  ///
  /// In en, this message translates to:
  /// **'Wave progress: {completed}/{total}'**
  String waveProgress(int completed, int total);

  /// No description provided for @pausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Match paused'**
  String get pausedTitle;

  /// No description provided for @pausedDescription.
  ///
  /// In en, this message translates to:
  /// **'Resume when you are ready.'**
  String get pausedDescription;

  /// No description provided for @victory.
  ///
  /// In en, this message translates to:
  /// **'Victory!'**
  String get victory;

  /// No description provided for @defeat.
  ///
  /// In en, this message translates to:
  /// **'Defeat!'**
  String get defeat;

  /// No description provided for @victoryDescription.
  ///
  /// In en, this message translates to:
  /// **'You defended the fortress through all five waves.'**
  String get victoryDescription;

  /// No description provided for @defeatDescription.
  ///
  /// In en, this message translates to:
  /// **'The fortress lost all its lives.'**
  String get defeatDescription;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @resultSummary.
  ///
  /// In en, this message translates to:
  /// **'Wave {current}/{total} · {lives, plural, =0{0 lives} =1{1 life} other{{lives} lives}}'**
  String resultSummary(int current, int total, int lives);

  /// No description provided for @entrance.
  ///
  /// In en, this message translates to:
  /// **'ENTRANCE'**
  String get entrance;

  /// No description provided for @base.
  ///
  /// In en, this message translates to:
  /// **'BASE'**
  String get base;

  /// No description provided for @boardLabel.
  ///
  /// In en, this message translates to:
  /// **'Defense board. {entrance} to {base}.'**
  String boardLabel(String entrance, String base);

  /// No description provided for @reward.
  ///
  /// In en, this message translates to:
  /// **'+{coins}'**
  String reward(int coins);

  /// No description provided for @gateIntact.
  ///
  /// In en, this message translates to:
  /// **'Fortress gate intact'**
  String get gateIntact;

  /// No description provided for @gateDamaged.
  ///
  /// In en, this message translates to:
  /// **'Fortress gate damaged'**
  String get gateDamaged;

  /// No description provided for @buildCell.
  ///
  /// In en, this message translates to:
  /// **'Build tower at column {column}, row {row}, for {cost} coins'**
  String buildCell(int column, int row, int cost);

  /// No description provided for @towerCell.
  ///
  /// In en, this message translates to:
  /// **'Select level {level} tower at column {column}, row {row}'**
  String towerCell(int level, int column, int row);

  /// No description provided for @roadCell.
  ///
  /// In en, this message translates to:
  /// **'Road at column {column}, row {row}. Construction blocked.'**
  String roadCell(int column, int row);

  /// No description provided for @unaffordableCell.
  ///
  /// In en, this message translates to:
  /// **'Grass at column {column}, row {row}. Not enough coins.'**
  String unaffordableCell(int column, int row);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
