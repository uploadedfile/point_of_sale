enum MeasureUnit { gram, kilogram, unit, pound }

class Quantity {
  const Quantity.minor(this.minorAmount, this.unit)
      : assert(minorAmount >= 0);

  final int minorAmount;
  final MeasureUnit unit;

  Quantity operator +(Quantity other) {
    _ensureSameUnit(other);
    return Quantity.minor(minorAmount + other.minorAmount, unit);
  }

  Quantity operator -(Quantity other) {
    _ensureSameUnit(other);
    if (other.minorAmount > minorAmount) {
      throw ArgumentError('The result cannot be negative');
    }
    return Quantity.minor(minorAmount - other.minorAmount, unit);
  }

  void _ensureSameUnit(Quantity other) {
    if (unit != other.unit) {
      throw ArgumentError('Quantity values must use the same unit');
    }
  }

  @override
  bool operator ==(Object other) {
    return other is Quantity &&
        minorAmount == other.minorAmount &&
        unit == other.unit;
  }

  @override
  int get hashCode => Object.hash(minorAmount, unit);
}
