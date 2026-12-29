import 'package:flutter_test/flutter_test.dart';
import 'package:point_of_sale/core/decimal_input_formatter.dart';

void main() {
  const formatter = PositiveDecimalInputFormatter();

  test('removes letters and negative signs', () {
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      const TextEditingValue(text: '12abc-'),
    );

    expect(result.text, '12');
  });

  test('normalizes comma and limits decimal digits', () {
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      const TextEditingValue(text: '12,345'),
    );

    expect(result.text, '12.34');
  });

  test('supports zero decimal prefix', () {
    final result = formatter.formatEditUpdate(
      const TextEditingValue(),
      const TextEditingValue(text: '.5'),
    );

    expect(result.text, '0.5');
  });
}
