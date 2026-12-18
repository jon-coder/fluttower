// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get play => 'Jogar';

  @override
  String get mainMenu => 'Menu principal';

  @override
  String get leaveMatchTitle => 'Abandonar partida?';

  @override
  String get leaveMatchDescription => 'O progresso desta partida será perdido.';

  @override
  String get cancel => 'Cancelar';

  @override
  String livesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vidas $count',
      one: 'Vida $count',
      zero: 'Vidas $count',
    );
    return '$_temp0';
  }

  @override
  String coinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moedas $count',
      one: 'Moeda $count',
      zero: 'Moedas $count',
    );
    return '$_temp0';
  }

  @override
  String waveCount(int current, int total) {
    return 'Onda $current/$total';
  }

  @override
  String get preparation => 'Preparação';

  @override
  String get activeWave => 'Em combate';

  @override
  String get interval => 'Intervalo';

  @override
  String get paused => 'Pausado';

  @override
  String get finished => 'Partida encerrada';

  @override
  String get startWave => 'Iniciar onda';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Retomar';

  @override
  String get construction => 'Construção';

  @override
  String buildInstruction(int cost) {
    String _temp0 = intl.Intl.pluralLogic(
      cost,
      locale: localeName,
      other: '$cost moedas',
      one: '$cost moeda',
    );
    return 'Toque na grama para construir por $_temp0.';
  }

  @override
  String get blockedRoad => 'A estrada bloqueia a construção.';

  @override
  String get insufficientBuild => 'Saldo insuficiente para construir.';

  @override
  String towerLevel(int level) {
    return 'Torre · Nível $level';
  }

  @override
  String towerStats(int damage, double range) {
    final intl.NumberFormat rangeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String rangeString = rangeNumberFormat.format(range);

    return 'Dano $damage · Raio $rangeString';
  }

  @override
  String nextStats(int damage, double range) {
    final intl.NumberFormat rangeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String rangeString = rangeNumberFormat.format(range);

    return 'Próximo: dano $damage · raio $rangeString';
  }

  @override
  String upgrade(int cost) {
    return 'Melhorar ($cost)';
  }

  @override
  String get insufficientUpgrade => 'Saldo insuficiente';

  @override
  String get maxLevel => 'Nível máximo';

  @override
  String enemiesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count inimigos restantes',
      one: '1 inimigo restante',
      zero: 'Nenhum inimigo restante',
    );
    return '$_temp0';
  }

  @override
  String waveProgress(int completed, int total) {
    return 'Progresso da onda: $completed/$total';
  }

  @override
  String get pausedTitle => 'Partida pausada';

  @override
  String get pausedDescription => 'Retome quando estiver pronto.';

  @override
  String get victory => 'Vitória!';

  @override
  String get defeat => 'Derrota!';

  @override
  String get victoryDescription => 'Você defendeu a fortaleza nas cinco ondas.';

  @override
  String get defeatDescription => 'A fortaleza perdeu todas as vidas.';

  @override
  String get playAgain => 'Jogar novamente';

  @override
  String resultSummary(int current, int total, int lives) {
    String _temp0 = intl.Intl.pluralLogic(
      lives,
      locale: localeName,
      other: '$lives vidas',
      one: '1 vida',
      zero: '0 vidas',
    );
    return 'Onda $current/$total · $_temp0';
  }

  @override
  String get entrance => 'ENTRADA';

  @override
  String get base => 'BASE';

  @override
  String boardLabel(String entrance, String base) {
    return 'Tabuleiro de defesa. $entrance até a $base.';
  }

  @override
  String reward(int coins) {
    return '+$coins';
  }

  @override
  String get gateIntact => 'Portão da fortaleza intacto';

  @override
  String get gateDamaged => 'Portão da fortaleza danificado';

  @override
  String buildCell(int column, int row, int cost) {
    return 'Construir torre na coluna $column, linha $row, por $cost moedas';
  }

  @override
  String towerCell(int level, int column, int row) {
    return 'Selecionar torre de nível $level na coluna $column, linha $row';
  }

  @override
  String roadCell(int column, int row) {
    return 'Estrada na coluna $column, linha $row. Construção bloqueada.';
  }

  @override
  String unaffordableCell(int column, int row) {
    return 'Grama na coluna $column, linha $row. Saldo insuficiente.';
  }
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');
}
