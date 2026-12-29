import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:point_of_sale/features/customers/data/account_movement.dart';
import 'package:point_of_sale/features/expenses/data/expense.dart';
import 'package:point_of_sale/features/expenses/data/expense_repository.dart';
import 'package:point_of_sale/features/payments/data/payment.dart';
import 'package:point_of_sale/features/products/data/product.dart';
import 'package:point_of_sale/features/products/data/product_repository.dart';
import 'package:point_of_sale/features/products/data/stock_adjustment.dart';
import 'package:point_of_sale/features/products/data/stock_adjustment_repository.dart';
import 'package:point_of_sale/features/products/presentation/product_screen.dart';
import 'package:point_of_sale/features/reports/data/report_repository.dart';
import 'package:point_of_sale/features/sales/data/sale.dart';
import 'package:point_of_sale/features/sales/data/sale_item.dart';
import 'package:point_of_sale/features/sales/data/sale_repository.dart';

void main() {
  late Directory directory;
  late Isar isar;

  setUpAll(() async {
    final packageConfig = jsonDecode(
      await File('.dart_tool/package_config.json').readAsString(),
    ) as Map<String, dynamic>;
    final packages = packageConfig['packages'] as List<dynamic>;
    final isarFlutterLibs = packages.cast<Map<String, dynamic>>().firstWhere(
      (package) => package['name'] == 'isar_community_flutter_libs',
    );
    final packageDirectory = Uri.parse(isarFlutterLibs['rootUri'] as String)
        .toFilePath();
    final libraryPath = switch (true) {
      _ when Platform.isWindows => '$packageDirectory\\windows\\libisar.dll',
      _ when Platform.isLinux => '$packageDirectory/linux/libisar.so',
      _ when Platform.isMacOS => '$packageDirectory/macos/libisar.dylib',
      _ => throw UnsupportedError('Isar no está disponible en esta plataforma'),
    };
    await Isar.initializeIsarCore(libraries: {Abi.current(): libraryPath});
  });

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('movement-test-');
    isar = await Isar.open([
      AccountMovementSchema,
      ExpenseSchema,
      PaymentSchema,
      ProductSchema,
      StockAdjustmentSchema,
      SaleSchema,
      SaleItemSchema,
    ], directory: directory.path);
  });

  tearDown(() async {
    await isar.close();
    await directory.delete(recursive: true);
  });

  test('editing an inventory adjustment updates stock by the delta', () async {
    final now = DateTime.now();
    final product = Product()
      ..name = 'Producto'
      ..measureUnit = 2
      ..costAmountMinor = 100
      ..salePriceMinor = 200
      ..stockMinor = 10
      ..active = true
      ..createdAt = now
      ..updatedAt = now;
    await isar.writeTxn(() => isar.products.put(product));

    final repository = StockAdjustmentRepository(isar);
    final adjustmentId = await repository.adjust(
      productId: product.id,
      quantityMinor: 5,
      kind: 1,
      reason: 'Entrada',
    );

    await repository.update(
      adjustmentId: adjustmentId,
      quantityMinor: 8,
      reason: 'Entrada corregida',
    );

    expect((await isar.products.get(product.id))!.stockMinor, 18);
    expect((await isar.stockAdjustments.get(adjustmentId))!.quantityMinor, 8);

    final damageId = await repository.adjust(
      productId: product.id,
      quantityMinor: 12,
      kind: 4,
      reason: 'Merma',
    );
    await expectLater(
      repository.update(
        adjustmentId: damageId,
        quantityMinor: 20,
        reason: 'Merma corregida',
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect((await isar.products.get(product.id))!.stockMinor, 6);
  });

  test('editing an expense preserves its original date', () async {
    final repository = ExpenseRepository(isar);
    final expenseId = await repository.save(
      category: 'Operativo',
      concept: 'Compra',
      amountMinor: 1000,
    );
    final originalDate = (await isar.expenses.get(expenseId))!.createdAt;

    await repository.update(
      expenseId: expenseId,
      category: 'Suministros',
      concept: 'Compra corregida',
      amountMinor: 1500,
    );

    final updated = (await isar.expenses.get(expenseId))!;
    expect(updated.createdAt, originalDate);
    expect(updated.concept, 'Compra corregida');
    expect(updated.amountMinor, 1500);
  });

  test('deactivating a product hides it from active inventory', () async {
    final now = DateTime.now();
    final product = Product()
      ..name = 'Producto fuera de catálogo'
      ..measureUnit = 2
      ..costAmountMinor = 100
      ..salePriceMinor = 200
      ..stockMinor = 5
      ..active = true
      ..createdAt = now
      ..updatedAt = now;
    await isar.writeTxn(() => isar.products.put(product));

    await ProductRepository(isar).deactivate(product.id);

    expect(await ProductRepository(isar).list(), isEmpty);
    expect(
      (await ProductRepository(isar).list(includeInactive: true)).single.active,
      isFalse,
    );
  });

  test('product stock formatting respects its measure unit', () {
    final product = Product()
      ..name = 'Producto unitario'
      ..measureUnit = 2
      ..costAmountMinor = 100
      ..salePriceMinor = 200
      ..stockMinor = 1000
      ..active = true
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();

    expect(formatProductStock(product), '1000');

    product
      ..measureUnit = 1
      ..stockMinor = 10000;
    expect(formatProductStock(product), '100');
  });

  test('product change stream emits after a product is saved', () async {
    final change = isar.products.watchLazy().first;
    final now = DateTime.now();
    final product = Product()
      ..name = 'Producto nuevo'
      ..measureUnit = 2
      ..costAmountMinor = 100
      ..salePriceMinor = 200
      ..stockMinor = 5
      ..active = true
      ..createdAt = now
      ..updatedAt = now;
    await isar.writeTxn(() => isar.products.put(product));
    await expectLater(change, completes);
  });

  test('reverting a payment restores the customer balance once', () async {
    final now = DateTime.now();
    final sale = Sale()
      ..number = 'V-test'
      ..createdAt = now
      ..customerId = 7
      ..status = 0
      ..currencyCode = 0
      ..subtotalMinor = 1000
      ..discountMinor = 0
      ..totalMinor = 1000
      ..paidMinor = 500
      ..paymentStatus = 1;
    final payment = Payment()
      ..createdAt = now
      ..customerId = 7
      ..saleId = sale.id
      ..amountMinor = 200
      ..currencyCode = 0
      ..methodCode = 0;
    await isar.writeTxn(() async {
      await isar.sales.put(sale);
      payment.saleId = sale.id;
      await isar.payments.put(payment);
      await isar.accountMovements.put(
        AccountMovement()
          ..customerId = 7
          ..saleId = sale.id
          ..createdAt = now
          ..kind = 0
          ..amountMinor = 500
          ..currencyCode = 0
          ..balanceAfterMinor = 500
          ..description = 'Venta a crédito',
      );
    });

    final repository = SaleRepository(isar);
    await repository.reversePayment(payment.id);

    expect((await isar.sales.get(sale.id))!.paidMinor, 300);
    expect(await repository.balanceForCustomer(7), 700);
    await expectLater(
      repository.reversePayment(payment.id),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('profit scales weighted product costs by hundredths', () async {
    final now = DateTime.now();
    final product = Product()
      ..name = 'Producto por peso'
      ..measureUnit = 2
      ..costAmountMinor = 200
      ..salePriceMinor = 500
      ..stockMinor = 100
      ..active = true
      ..createdAt = now
      ..updatedAt = now;
    final sale = Sale()
      ..number = 'V-peso'
      ..createdAt = now
      ..status = 0
      ..currencyCode = 0
      ..subtotalMinor = 750
      ..discountMinor = 0
      ..totalMinor = 750
      ..paidMinor = 750
      ..paymentStatus = 0;

    await isar.writeTxn(() async {
      await isar.products.put(product);
      await isar.sales.put(sale);
      await isar.saleItems.put(
        SaleItem()
          ..saleId = sale.id
          ..productId = product.id
          ..productNameSnapshot = product.name
          ..measureUnit = 1
          ..quantityMinor = 150
          ..unitPriceMinor = 500
          ..subtotalMinor = 750
          ..costAmountMinor = 200,
      );
    });

    final report = await ReportRepository(isar).today();

    expect(report.costMinor, 300);
    expect(report.netProfitMinor, 450);
  });

  test('today includes customer payments made against older sales', () async {
    final now = DateTime.now();
    final olderSale = Sale()
      ..number = 'V-anterior'
      ..createdAt = now.subtract(const Duration(days: 1))
      ..customerId = 7
      ..status = 0
      ..currencyCode = 0
      ..subtotalMinor = 1000
      ..discountMinor = 0
      ..totalMinor = 1000
      ..paidMinor = 0
      ..paymentStatus = 2;
    final todaysSale = Sale()
      ..number = 'V-hoy'
      ..createdAt = now
      ..customerId = 7
      ..status = 0
      ..currencyCode = 0
      ..subtotalMinor = 1000
      ..discountMinor = 0
      ..totalMinor = 1000
      ..paidMinor = 300
      ..paymentStatus = 1;

    await isar.writeTxn(() async {
      await isar.sales.putAll([olderSale, todaysSale]);
      await isar.payments.putAll([
        Payment()
          ..createdAt = now
          ..customerId = 7
          ..saleId = todaysSale.id
          ..amountMinor = 300
          ..currencyCode = 0
          ..methodCode = 0,
        Payment()
          ..createdAt = now
          ..customerId = 7
          ..saleId = olderSale.id
          ..amountMinor = 200
          ..currencyCode = 0
          ..methodCode = 0,
      ]);
    });

    final report = await ReportRepository(isar).today();

    expect(report.paidMinor, 500);
    expect(report.fiadoMinor, 700);
  });
}
