import 'package:isar_community/isar.dart';

import 'expense.dart';

class ExpenseRepository {
  ExpenseRepository(this.isar);

  final Isar isar;

  Future<List<Expense>> list() async {
    final items = await isar.expenses.where().findAll();
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<Id> save({
    required String category,
    required String concept,
    required int amountMinor,
  }) async {
    if (category.trim().isEmpty) {
      throw ArgumentError('Selecciona una categoría');
    }
    if (concept.trim().isEmpty) {
      throw ArgumentError('El concepto es obligatorio');
    }
    if (amountMinor <= 0) {
      throw ArgumentError('El gasto debe ser mayor que cero');
    }

    final expense = Expense()
      ..createdAt = DateTime.now()
      ..category = category.trim()
      ..concept = concept.trim()
      ..amountMinor = amountMinor
      ..currencyCode = 0;

    return isar.writeTxn(() => isar.expenses.put(expense));
  }

  Future<void> update({
    required int expenseId,
    required String category,
    required String concept,
    required int amountMinor,
  }) async {
    if (category.trim().isEmpty) {
      throw ArgumentError('Selecciona una categoría');
    }
    if (concept.trim().isEmpty) {
      throw ArgumentError('El concepto es obligatorio');
    }
    if (amountMinor <= 0) {
      throw ArgumentError('El gasto debe ser mayor que cero');
    }

    await isar.writeTxn(() async {
      final expense = await isar.expenses.get(expenseId);
      if (expense == null) throw ArgumentError('Gasto no encontrado');

      expense
        ..category = category.trim()
        ..concept = concept.trim()
        ..amountMinor = amountMinor;
      await isar.expenses.put(expense);
    });
  }
}
