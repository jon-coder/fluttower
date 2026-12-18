class Economy {
  static const initialBalance = 100;
  static const eliminationReward = 10;

  int _balance = initialBalance;

  int get balance => _balance;

  bool trySpend(int amount) {
    if (amount < 0 || amount > _balance) return false;
    _balance -= amount;
    return true;
  }

  void creditEliminations(int count) {
    if (count < 0) {
      throw ArgumentError.value(count, 'count', 'Must be non-negative');
    }
    _balance += count * eliminationReward;
  }
}
