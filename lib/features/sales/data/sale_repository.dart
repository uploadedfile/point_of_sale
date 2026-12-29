import 'package:isar_community/isar.dart';

import '../../customers/data/account_movement.dart';
import '../../customers/data/customer.dart';
import '../../payments/data/payment.dart';
import '../../products/data/product.dart';
import '../../products/data/stock_lot.dart';
import '../domain/sale_line.dart';
import 'sale.dart';
import 'sale_item.dart';

class SaleRepository {
  SaleRepository(this.isar);

  final Isar isar;

  Future<List<Sale>> list() async {
    final sales = await isar.sales.where().findAll();
    sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sales;
  }

  Future<int> balanceForCustomer(int customerId) async {
    final movements = await isar.accountMovements
        .filter()
        .customerIdEqualTo(customerId)
        .sortByCreatedAtDesc()
        .findAll();
    if (movements.isEmpty) return 0;
    return movements.first.balanceAfterMinor;
  }

  Future<List<SaleItem>> itemsForSale(int saleId) {
    return isar.saleItems.filter().saleIdEqualTo(saleId).findAll();
  }

  Future<List<Payment>> paymentsForSale(int saleId) {
    return isar.payments
        .filter()
        .saleIdEqualTo(saleId)
        .sortByCreatedAtDesc()
        .findAll();
  }

  Future<Id> createSale({
    int? customerId,
    required List<SaleLine> lines,
    required int paidMinor,
    int discountMinor = 0,
    int currencyCode = 0,
    int methodCode = 0,
    int? exchangeRateId,
  }) async {
    if (lines.isEmpty) throw ArgumentError('Agrega al menos un producto');
    if (paidMinor < 0) throw ArgumentError('El pago no puede ser negativo');
    if (discountMinor < 0) {
      throw ArgumentError('El descuento no puede ser negativo');
    }

    return isar.writeTxn(() async {
      var subtotalMinor = 0;
      final prepared =
          <({Product product, int quantityMinor, int subtotalMinor})>[];

      for (final line in lines) {
        if (line.quantityMinor <= 0) {
          throw ArgumentError('La cantidad debe ser mayor que cero');
        }
        final product = await isar.products.get(line.productId);
        if (product == null || !product.active) {
          throw ArgumentError('Producto no encontrado o inactivo');
        }
        if (line.quantityMinor > product.stockMinor) {
          throw ArgumentError('Stock insuficiente para ${product.name}');
        }

        final lineTotal = product.measureUnit == 2
            ? product.salePriceMinor * line.quantityMinor
            : product.salePriceMinor * line.quantityMinor ~/ 100;
        subtotalMinor += lineTotal;
        prepared.add((
          product: product,
          quantityMinor: line.quantityMinor,
          subtotalMinor: lineTotal,
        ));
      }

      final totalMinor = subtotalMinor - discountMinor;
      if (totalMinor < 0) throw ArgumentError('El descuento supera el total');
      if (paidMinor > totalMinor) {
        throw ArgumentError('El pago supera el total de la venta');
      }

      var balanceBefore = 0;
      Customer? customer;
      if (customerId != null) {
        customer = await isar.customers.get(customerId);
        if (customer == null || !customer.active) {
          throw ArgumentError('Cliente no encontrado o inactivo');
        }
        balanceBefore = await balanceForCustomer(customerId);
        final chargeMinor = totalMinor - paidMinor;
        if (customer.creditLimitMinor != null &&
            balanceBefore + chargeMinor > customer.creditLimitMinor!) {
          throw ArgumentError('La venta supera el límite de crédito');
        }
      } else if (paidMinor < totalMinor) {
        throw ArgumentError('Una venta sin cliente debe estar pagada');
      }

      final now = DateTime.now();
      final pendingMinor = totalMinor - paidMinor;
      final sale = Sale()
        ..number = 'V-${now.microsecondsSinceEpoch}'
        ..createdAt = now
        ..customerId = customerId
        ..status = 0
        ..currencyCode = currencyCode
        ..subtotalMinor = subtotalMinor
        ..discountMinor = discountMinor
        ..totalMinor = totalMinor
        ..paidMinor = paidMinor
        ..exchangeRateId = exchangeRateId
        ..paymentStatus = pendingMinor == 0
            ? 0
            : paidMinor == 0
            ? 2
            : 1;
      final saleId = await isar.sales.put(sale);

      for (final entry in prepared) {
        final remainingToConsume = entry.quantityMinor;
        final lots = await isar.stockLots
            .filter()
            .productIdEqualTo(entry.product.id)
            .activeEqualTo(true)
            .sortByReceivedAt()
            .findAll();

        var lotId = 0;
        var remainingLoss = remainingToConsume;
        for (final lot in lots) {
          if (remainingLoss == 0) break;
          final consumed = remainingLoss > lot.remainingQuantityMinor
              ? lot.remainingQuantityMinor
              : remainingLoss;
          if (consumed > 0) {
            lotId = lot.id;
            lot.remainingQuantityMinor -= consumed;
            remainingLoss -= consumed;
            if (lot.remainingQuantityMinor == 0) lot.active = false;
            await isar.stockLots.put(lot);
          }
        }
        entry.product.stockMinor -= entry.quantityMinor;

        entry.product.updatedAt = now;
        await isar.products.put(entry.product);

        await isar.saleItems.put(
          SaleItem()
            ..saleId = saleId
            ..productId = entry.product.id
            ..productNameSnapshot = entry.product.name
            ..measureUnit = entry.product.measureUnit
            ..quantityMinor = entry.quantityMinor
            ..unitPriceMinor = entry.product.salePriceMinor
            ..subtotalMinor = entry.subtotalMinor
            ..costAmountMinor = entry.product.costAmountMinor
            ..lotId = lotId,
        );
      }

      if (customerId != null && pendingMinor > 0) {
        await isar.accountMovements.put(
          AccountMovement()
            ..customerId = customerId
            ..saleId = saleId
            ..createdAt = now
            ..kind = 0
            ..amountMinor = pendingMinor
            ..currencyCode = currencyCode
            ..balanceAfterMinor = balanceBefore + pendingMinor
            ..description = 'Venta $saleId',
        );
      }

      if (paidMinor > 0 && customerId != null) {
        await isar.payments.put(
          Payment()
            ..createdAt = now
            ..customerId = customerId
            ..saleId = saleId
            ..amountMinor = paidMinor
            ..currencyCode = currencyCode
            ..methodCode = methodCode
            ..exchangeRateId = exchangeRateId,
        );
      }

      return saleId;
    });
  }

  Future<Id> addPayment({
    required int customerId,
    int? saleId,
    required int amountMinor,
    int currencyCode = 0,
    int methodCode = 0,
    String? note,
    int? exchangeRateId,
  }) async {
    if (amountMinor <= 0) {
      throw ArgumentError('El abono debe ser mayor que cero');
    }

    return isar.writeTxn(() async {
      final customer = await isar.customers.get(customerId);
      if (customer == null || !customer.active) {
        throw ArgumentError('Cliente no encontrado o inactivo');
      }

      var eligibleMinor = await balanceForCustomer(customerId);
      if (saleId != null) {
        final sale = await isar.sales.get(saleId);
        if (sale == null || sale.status != 0 || sale.customerId != customerId) {
          throw ArgumentError('Venta no disponible para este cliente');
        }
        eligibleMinor = sale.totalMinor - sale.paidMinor;
      }
      if (amountMinor > eligibleMinor) {
        throw ArgumentError('El abono supera la deuda elegible');
      }

      final now = DateTime.now();
      final paymentId = await isar.payments.put(
        Payment()
          ..createdAt = now
          ..customerId = customerId
          ..saleId = saleId
          ..amountMinor = amountMinor
          ..currencyCode = currencyCode
          ..methodCode = methodCode
          ..exchangeRateId = exchangeRateId
          ..note = note,
      );

      final currentBalance = await balanceForCustomer(customerId);
      await isar.accountMovements.put(
        AccountMovement()
          ..customerId = customerId
          ..saleId = saleId
          ..paymentId = paymentId
          ..createdAt = now
          ..kind = 1
          ..amountMinor = amountMinor
          ..currencyCode = currencyCode
          ..balanceAfterMinor = currentBalance - amountMinor
          ..description = 'Abono',
      );

      if (saleId != null) {
        final sale = await isar.sales.get(saleId);
        if (sale != null) {
          sale.paidMinor += amountMinor;
          final pendingMinor = sale.totalMinor - sale.paidMinor;
          sale.paymentStatus = pendingMinor == 0 ? 0 : 1;
          await isar.sales.put(sale);
        }
      }

      return paymentId;
    });
  }

  Future<void> reversePayment(int paymentId) async {
    await isar.writeTxn(() async {
      final payment = await isar.payments.get(paymentId);
      if (payment == null || payment.amountMinor <= 0) {
        throw ArgumentError('El abono no está disponible');
      }

      final movements = await isar.accountMovements
          .filter()
          .paymentIdEqualTo(paymentId)
          .findAll();
      if (movements.any(
        (movement) => movement.paymentId == paymentId && movement.kind == 4,
      )) {
        throw ArgumentError('El abono ya fue revertido');
      }

      Sale? sale;
      if (payment.saleId != null) {
        sale = await isar.sales.get(payment.saleId!);
        if (sale == null || sale.status != 0) {
          throw ArgumentError(
            'No se puede revertir el abono de una venta cancelada',
          );
        }
        if (payment.amountMinor > sale.paidMinor) {
          throw ArgumentError('El abono supera el monto pagado de la venta');
        }
      }

      final balanceBefore = await balanceForCustomer(payment.customerId);
      final now = DateTime.now();
      await isar.accountMovements.put(
        AccountMovement()
          ..customerId = payment.customerId
          ..saleId = payment.saleId
          ..paymentId = paymentId
          ..createdAt = now
          ..kind = 4
          ..amountMinor = payment.amountMinor
          ..currencyCode = payment.currencyCode
          ..balanceAfterMinor = balanceBefore + payment.amountMinor
          ..description = 'Reversión de abono',
      );

      if (sale != null) {
        sale
          ..paidMinor -= payment.amountMinor
          ..paymentStatus = sale.paidMinor == 0
              ? 2
              : sale.paidMinor == sale.totalMinor
              ? 0
              : 1;
        await isar.sales.put(sale);
      }
    });
  }

  Future<void> cancelSale(int saleId) async {
    await isar.writeTxn(() async {
      final sale = await isar.sales.get(saleId);
      if (sale == null) throw ArgumentError('Venta no encontrada');
      if (sale.status != 0) throw ArgumentError('La venta ya fue cancelada');

      final items = await isar.saleItems
          .filter()
          .saleIdEqualTo(saleId)
          .findAll();

      for (final item in items) {
        final product = await isar.products.get(item.productId);
        if (product != null) {
          product.stockMinor += item.quantityMinor;
          product.updatedAt = DateTime.now();
          await isar.products.put(product);
        }

        if (item.lotId != null) {
          final lot = await isar.stockLots.get(item.lotId!);
          if (lot != null) {
            lot.remainingQuantityMinor += item.quantityMinor;
            lot.active = true;
            await isar.stockLots.put(lot);
          }
        }
      }

      if (sale.customerId != null) {
        final customerId = sale.customerId!;
        final balanceBefore = await balanceForCustomer(customerId);
        await isar.accountMovements.put(
          AccountMovement()
            ..customerId = customerId
            ..saleId = saleId
            ..createdAt = DateTime.now()
            ..kind = 3
            ..amountMinor = sale.totalMinor
            ..currencyCode = sale.currencyCode
            ..balanceAfterMinor =
                balanceBefore - (sale.totalMinor - sale.paidMinor)
            ..description = 'Cancelación de venta',
        );
      }

      sale.status = 1;
      sale.cancelledAt = DateTime.now();
      sale.paymentStatus = 2;
      await isar.sales.put(sale);
    });
  }
}
