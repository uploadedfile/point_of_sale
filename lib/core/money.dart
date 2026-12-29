enum Currency { cup, usd }

class Money {
  const Money.minor(this.minorAmount, this.currency)
      : assert(minorAmount >= 0);

  final int minorAmount;
  final Currency currency;

  Money operator +(Money other) {
    _ensureSameCurrency(other);
    return Money.minor(minorAmount + other.minorAmount, currency);
  }

  Money operator -(Money other) {
    _ensureSameCurrency(other);
    if (other.minorAmount > minorAmount) {
      throw ArgumentError('The result cannot be negative');
    }
    return Money.minor(minorAmount - other.minorAmount, currency);
  }

  void _ensureSameCurrency(Money other) {
    if (currency != other.currency) {
      throw ArgumentError('Money values must use the same currency');
    }
  }

  @override
  bool operator ==(Object other) {
    return other is Money &&
        minorAmount == other.minorAmount &&
        currency == other.currency;
  }

  @override
  int get hashCode => Object.hash(minorAmount, currency);
}
