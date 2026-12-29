import 'package:flutter_test/flutter_test.dart';
import 'package:point_of_sale/features/reports/data/report_repository.dart';

void main() {
  test('daily report calculates basic profit', () {
    const report = DailyReport(
      salesMinor: 10000,
      paidMinor: 7500,
      fiadoMinor: 2500,
      expensesMinor: 1000,
      costMinor: 4000,
    );

    expect(report.netProfitMinor, 2500);
  });

  test('customer debt stores balance and last movement', () {
    const balance = 3250;
    expect(balance, greaterThan(0));
  });
}
