import 'package:isar_community/isar.dart';

import 'product.dart';
import 'stock_adjustment.dart';

class StockAdjustmentRepository {
  StockAdjustmentRepository(this.isar);

  final Isar isar;

  Future<List<StockAdjustment>> list() async {
    final items = await isar.stockAdjustments.where().findAll();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<Id> adjust({
    required int productId,
    required int quantityMinor,
    required int kind,
    required String reason,
    String? note,
  }) async {
    if (quantityMinor == 0) {
      throw ArgumentError('La cantidad no puede ser cero');
    }

    return isar.writeTxn(() async {
      final product = await isar.products.get(productId);
      if (product == null) throw ArgumentError('Producto no encontrado');

      final deltaMinor = kind == 6
          ? quantityMinor
          : (kind == 4 ? -quantityMinor.abs() : quantityMinor.abs());
      final nextStock = product.stockMinor + deltaMinor;
      if (nextStock < 0) {
        throw ArgumentError('La merma supera el stock disponible');
      }

      product.stockMinor = nextStock;
      product.updatedAt = DateTime.now();
      await isar.products.put(product);

      return isar.stockAdjustments.put(
        StockAdjustment()
          ..productId = productId
          ..createdAt = DateTime.now()
          ..quantityMinor = deltaMinor
          ..kind = kind
          ..reason = reason
          ..note = note,
      );
    });
  }

  Future<void> update({
    required int adjustmentId,
    required int quantityMinor,
    required String reason,
    String? note,
  }) async {
    if (quantityMinor == 0) {
      throw ArgumentError('La cantidad no puede ser cero');
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError('El motivo es obligatorio');
    }

    await isar.writeTxn(() async {
      final adjustment = await isar.stockAdjustments.get(adjustmentId);
      if (adjustment == null) {
        throw ArgumentError('Movimiento de inventario no encontrado');
      }

      final product = await isar.products.get(adjustment.productId);
      if (product == null) throw ArgumentError('Producto no encontrado');

      final deltaMinor = adjustment.kind == 4
          ? -quantityMinor.abs()
          : adjustment.kind == 6
          ? quantityMinor
          : quantityMinor.abs();
      final nextStock =
          product.stockMinor + deltaMinor - adjustment.quantityMinor;
      if (nextStock < 0) {
        throw ArgumentError('La corrección dejaría stock negativo');
      }

      product
        ..stockMinor = nextStock
        ..updatedAt = DateTime.now();
      await isar.products.put(product);

      adjustment
        ..quantityMinor = deltaMinor
        ..reason = reason.trim()
        ..note = note?.trim().isEmpty ?? true ? null : note!.trim();
      await isar.stockAdjustments.put(adjustment);
    });
  }
}
