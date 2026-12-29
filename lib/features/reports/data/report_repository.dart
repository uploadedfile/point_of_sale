import 'package:isar_community/isar.dart';

import '../../customers/data/account_movement.dart';
import '../../customers/data/customer.dart';
import '../../expenses/data/expense.dart';
import '../../payments/data/payment.dart';
import '../../products/data/product.dart';
import '../../sales/data/sale.dart';
import '../../sales/data/sale_item.dart';

class DailyReport {
  const DailyReport({
    required this.salesMinor,
    required this.paidMinor,
    required this.fiadoMinor,
    required this.expensesMinor,
    required this.costMinor,
    this.salesCount = 0,
  });

  final int salesMinor;
  final int paidMinor;
  final int fiadoMinor;
  final int expensesMinor;
  final int costMinor;
  final int salesCount;

  int get netProfitMinor => paidMinor - expensesMinor - costMinor;
}

class CustomerDebt {
  const CustomerDebt({
    required this.customer,
    required this.balanceMinor,
    required this.lastMovement,
  });

  final Customer customer;
  final int balanceMinor;
  final DateTime? lastMovement;
}

class DailyTrend {
  const DailyTrend({
    required this.date,
    required this.salesMinor,
    required this.expensesMinor,
  });

  final DateTime date;
  final int salesMinor;
  final int expensesMinor;
}

class ReportRepository {
  ReportRepository(this.isar);

  final Isar isar;

  Future<DailyReport> today() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);

    final sales = await isar.sales
        .filter()
        .createdAtGreaterThan(start.subtract(const Duration(microseconds: 1)))
        .statusEqualTo(0)
        .findAll();

    var salesMinor = 0;
    var paidMinor = 0;
    var fiadoMinor = 0;
    var costMinor = 0;

    for (final sale in sales) {
      salesMinor += sale.totalMinor;
      if (sale.customerId == null) paidMinor += sale.paidMinor;
      fiadoMinor += sale.totalMinor - sale.paidMinor;

      final items = await isar.saleItems
          .filter()
          .saleIdEqualTo(sale.id)
          .findAll();
      for (final item in items) {
        final product = item.measureUnit == null
            ? await isar.products.get(item.productId)
            : null;
        final measureUnit = item.measureUnit ?? product?.measureUnit;
        if (measureUnit == null) {
          throw StateError(
            'No se pudo determinar la unidad de ${item.productNameSnapshot}',
          );
        }
        final divisor = measureUnit == 2 ? 1 : 100;
        costMinor += item.costAmountMinor * item.quantityMinor ~/ divisor;
      }
    }

    final payments = await isar.payments
        .filter()
        .createdAtGreaterThan(start.subtract(const Duration(microseconds: 1)))
        .createdAtLessThan(start.add(const Duration(days: 1)))
        .findAll();
    paidMinor += payments.fold<int>(
      0,
      (sum, payment) => sum + payment.amountMinor,
    );

    final expenses = await isar.expenses
        .filter()
        .createdAtGreaterThan(start.subtract(const Duration(microseconds: 1)))
        .findAll();
    final expensesMinor = expenses.fold<int>(
      0,
      (sum, expense) => sum + expense.amountMinor,
    );

    return DailyReport(
      salesMinor: salesMinor,
      paidMinor: paidMinor,
      fiadoMinor: fiadoMinor,
      expensesMinor: expensesMinor,
      costMinor: costMinor,
      salesCount: sales.length,
    );
  }

  Future<List<DailyTrend>> lastSevenDays() async {
    final today = DateTime.now();
    final firstDay = DateTime(today.year, today.month, today.day - 6);
    final endExclusive = DateTime(today.year, today.month, today.day + 1);
    final sales = await isar.sales
        .filter()
        .createdAtGreaterThan(
          firstDay.subtract(const Duration(microseconds: 1)),
        )
        .createdAtLessThan(endExclusive)
        .statusEqualTo(0)
        .findAll();
    final expenses = await isar.expenses
        .filter()
        .createdAtGreaterThan(
          firstDay.subtract(const Duration(microseconds: 1)),
        )
        .createdAtLessThan(endExclusive)
        .findAll();

    final salesByDay = <DateTime, int>{};
    final expensesByDay = <DateTime, int>{};
    for (final sale in sales) {
      final date = DateTime(
        sale.createdAt.year,
        sale.createdAt.month,
        sale.createdAt.day,
      );
      salesByDay.update(
        date,
        (total) => total + sale.totalMinor,
        ifAbsent: () => sale.totalMinor,
      );
    }
    for (final expense in expenses) {
      final date = DateTime(
        expense.createdAt.year,
        expense.createdAt.month,
        expense.createdAt.day,
      );
      expensesByDay.update(
        date,
        (total) => total + expense.amountMinor,
        ifAbsent: () => expense.amountMinor,
      );
    }

    return List.generate(7, (index) {
      final date = DateTime(
        firstDay.year,
        firstDay.month,
        firstDay.day + index,
      );
      return DailyTrend(
        date: date,
        salesMinor: salesByDay[date] ?? 0,
        expensesMinor: expensesByDay[date] ?? 0,
      );
    });
  }

  Future<List<CustomerDebt>> debts() async {
    final customers = await isar.customers
        .filter()
        .activeEqualTo(true)
        .findAll();
    final result = <CustomerDebt>[];

    for (final customer in customers) {
      final movements = await isar.accountMovements
          .filter()
          .customerIdEqualTo(customer.id)
          .sortByCreatedAtDesc()
          .findAll();
      if (movements.isEmpty) continue;

      final balance = movements.first.balanceAfterMinor;
      if (balance > 0) {
        result.add(
          CustomerDebt(
            customer: customer,
            balanceMinor: balance,
            lastMovement: movements.first.createdAt,
          ),
        );
      }
    }

    result.sort((a, b) => b.balanceMinor.compareTo(a.balanceMinor));
    return result;
  }

  Future<List<Sale>> sales() => isar.sales.where().findAll();
  Future<List<Payment>> payments() => isar.payments.where().findAll();
  Future<List<Expense>> expenses() => isar.expenses.where().findAll();
  Future<List<AccountMovement>> movements() =>
      isar.accountMovements.where().findAll();
}
