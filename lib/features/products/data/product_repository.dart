import 'package:isar_community/isar.dart';

import 'product.dart';
import 'stock_lot.dart';
import 'stock_adjustment.dart';

class ProductRepository {
  ProductRepository(this.isar);

  final Isar isar;

  Future<List<Product>> list({bool includeInactive = false}) async {
    final products = await isar.products.where().findAll();
    if (includeInactive) return products;
    return products.where((product) => product.active).toList();
  }

  Future<void> deactivate(Id productId) async {
    await isar.writeTxn(() async {
      final product = await isar.products.get(productId);
      if (product == null || !product.active) {
        throw ArgumentError('El producto no está disponible');
      }

      product
        ..active = false
        ..updatedAt = DateTime.now();
      await isar.products.put(product);
    });
  }

  Future<Id> save(Product product, {int quantityEnteredMinor = 0}) async {
    if (product.name.trim().isEmpty) {
      throw ArgumentError('El nombre del producto es obligatorio');
    }
    if (product.costAmountMinor < 0 || product.salePriceMinor < 0) {
      throw ArgumentError('Los precios no pueden ser negativos');
    }
    if (product.stockMinor < 0) {
      throw ArgumentError('El stock no puede ser negativo');
    }

    final now = DateTime.now();
    product.name = product.name.trim();
    product.updatedAt = now;

    return isar.writeTxn(() async {
      final id = await isar.products.put(product);
      if (quantityEnteredMinor > 0) {
        final lot = StockLot()
          ..productId = id
          ..receivedAt = now
          ..initialQuantityMinor = quantityEnteredMinor
          ..remainingQuantityMinor = quantityEnteredMinor
          ..costAmountMinor = product.costAmountMinor
          ..currencyCode = 0
          ..active = true;
        await isar.stockLots.put(lot);
      }
      return id;
    });
  }

  Future<void> setStock(Id productId, int targetStockMinor) async {
    if (targetStockMinor < 0) {
      throw ArgumentError('El stock no puede ser negativo');
    }

    await isar.writeTxn(() async {
      final product = await isar.products.get(productId);
      if (product == null) throw ArgumentError('Producto no encontrado');

      final difference = targetStockMinor - product.stockMinor;
      if (difference == 0) return;

      product.stockMinor = targetStockMinor;
      product.updatedAt = DateTime.now();
      await isar.products.put(product);

      await isar.stockAdjustments.put(
        StockAdjustment()
          ..productId = productId
          ..createdAt = DateTime.now()
          ..quantityMinor = difference
          ..kind = 6
          ..reason = 'Corrección de stock inicial'
          ..note = 'Ajuste directo desde edición del producto',
      );

      if (difference > 0) {
        final lot = StockLot()
          ..productId = productId
          ..receivedAt = DateTime.now()
          ..initialQuantityMinor = difference
          ..remainingQuantityMinor = difference
          ..costAmountMinor = product.costAmountMinor
          ..currencyCode = 0
          ..active = true;
        await isar.stockLots.put(lot);
      } else {
        var remainingToRemove = -difference;
        final lots = await isar.stockLots
            .filter()
            .productIdEqualTo(productId)
            .activeEqualTo(true)
            .sortByReceivedAt()
            .findAll();
        for (final lot in lots) {
          if (remainingToRemove == 0) break;
          final removed = remainingToRemove > lot.remainingQuantityMinor
              ? lot.remainingQuantityMinor
              : remainingToRemove;
          lot.remainingQuantityMinor -= removed;
          remainingToRemove -= removed;
          if (lot.remainingQuantityMinor == 0) lot.active = false;
          await isar.stockLots.put(lot);
        }
      }
    });
  }

  Future<void> adjustStock(Id productId, int quantityMinor) async {
    if (quantityMinor == 0) {
      throw ArgumentError('La cantidad de ajuste no puede ser cero');
    }

    await isar.writeTxn(() async {
      final product = await isar.products.get(productId);
      if (product == null) throw ArgumentError('Producto no encontrado');

      final nextStock = product.stockMinor + quantityMinor;
      if (nextStock < 0) {
        throw ArgumentError('El ajuste dejaría stock negativo');
      }

      product.stockMinor = nextStock;
      product.updatedAt = DateTime.now();
      await isar.products.put(product);

      if (quantityMinor > 0) {
        final lot = StockLot()
          ..productId = productId
          ..receivedAt = DateTime.now()
          ..initialQuantityMinor = quantityMinor
          ..remainingQuantityMinor = quantityMinor
          ..costAmountMinor = product.costAmountMinor
          ..currencyCode = 0
          ..active = true;
        await isar.stockLots.put(lot);
      }
    });
  }
}
