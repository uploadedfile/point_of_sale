import 'package:flutter_test/flutter_test.dart';
import 'package:point_of_sale/core/money.dart';
import 'package:point_of_sale/core/quantity.dart';

void main() {
  group('Money', () {
    test('adds and subtracts exact minor amounts', () {
      const subtotal = Money.minor(1500, Currency.cup);
      const paid = Money.minor(500, Currency.cup);

      expect(subtotal + paid, const Money.minor(2000, Currency.cup));
      expect(subtotal - paid, const Money.minor(1000, Currency.cup));
    });

    test('does not mix currencies', () {
      const cup = Money.minor(100, Currency.cup);
      const usd = Money.minor(100, Currency.usd);

      expect(() => cup + usd, throwsArgumentError);
    });
  });

  group('Quantity', () {
    test('tracks decimal quantities in minor units', () {
      const sold = Quantity.minor(3500, MeasureUnit.gram);
      const returnedPart = Quantity.minor(500, MeasureUnit.gram);

      expect(sold - returnedPart, const Quantity.minor(3000, MeasureUnit.gram));
    });
  });
}
