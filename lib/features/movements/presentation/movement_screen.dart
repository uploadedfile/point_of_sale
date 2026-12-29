import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database.dart';
import '../../../core/decimal_input_formatter.dart';
import '../../customers/data/account_movement.dart';
import '../../customers/data/customer.dart';
import '../../expenses/data/expense.dart';
import '../../expenses/data/expense_repository.dart';
import '../../payments/data/payment.dart';
import '../../products/data/product.dart';
import '../../products/data/stock_adjustment.dart';
import '../../products/data/stock_adjustment_repository.dart';
import '../../sales/data/sale.dart';
import '../../sales/data/sale_repository.dart';

enum _MovementType { sale, payment, expense, inventory, account }

class _MovementEntry {
  const _MovementEntry({
    required this.type,
    required this.date,
    required this.title,
    required this.subtitle,
    required this.amountMinor,
    this.sale,
    this.payment,
    this.expense,
    this.adjustment,
    this.product,
    this.accountMovement,
    this.reversed = false,
    this.accountDeltaMinor,
  });

  final _MovementType type;
  final DateTime date;
  final String title;
  final String subtitle;
  final int amountMinor;
  final Sale? sale;
  final Payment? payment;
  final Expense? expense;
  final StockAdjustment? adjustment;
  final Product? product;
  final AccountMovement? accountMovement;
  final bool reversed;
  final int? accountDeltaMinor;
}

class MovementScreen extends ConsumerStatefulWidget {
  const MovementScreen({super.key});

  @override
  ConsumerState<MovementScreen> createState() => _MovementScreenState();
}

class _MovementScreenState extends ConsumerState<MovementScreen> {
  static const _filters = <_MovementType?>[
    null,
    _MovementType.sale,
    _MovementType.payment,
    _MovementType.expense,
    _MovementType.inventory,
    _MovementType.account,
  ];

  _MovementType? _filter;
  late Future<List<_MovementEntry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    _entriesFuture = _loadEntries();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: FutureBuilder<List<_MovementEntry>>(
        future: _entriesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final entries = snapshot.data ?? const <_MovementEntry>[];
          final visibleEntries = _filter == null
              ? entries
              : entries.where((entry) => entry.type == _filter).toList();

          return Column(
            children: [
              SizedBox(
                height: 58,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _filters.map((filter) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_filterLabel(filter)),
                        selected: _filter == filter,
                        onSelected: (_) => setState(() => _filter = filter),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: visibleEntries.isEmpty
                    ? const Center(child: Text('No hay movimientos'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: visibleEntries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final entry = visibleEntries[index];
                          return Card(
                            child: ListTile(
                              onTap: () => _showEntry(entry),
                              leading: CircleAvatar(
                                child: Icon(_iconFor(entry.type)),
                              ),
                              title: Text(entry.title),
                              subtitle: Text(
                                '${_formatDate(entry.date)} · ${entry.subtitle}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _amountLabel(entry),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  if (entry.reversed)
                                    Text(
                                      'Revertido',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    )
                                  else if (entry.sale?.status == 1)
                                    Text(
                                      'Anulada',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<List<_MovementEntry>> _loadEntries() async {
    final isar = ref.read(isarProvider);
    final sales = await isar.sales.where().findAll();
    final payments = await isar.payments.where().findAll();
    final expenses = await isar.expenses.where().findAll();
    final adjustments = await isar.stockAdjustments.where().findAll();
    final accountMovements = await isar.accountMovements.where().findAll();
    final customers = await isar.customers.where().findAll();
    final products = await isar.products.where().findAll();

    final customerNames = {
      for (final customer in customers) customer.id: customer.name,
    };
    final productById = {for (final product in products) product.id: product};
    final saleById = {for (final sale in sales) sale.id: sale};
    final reversedPaymentIds = accountMovements
        .where((movement) => movement.kind == 4 && movement.paymentId != null)
        .map((movement) => movement.paymentId!)
        .toSet();

    final entries = <_MovementEntry>[];
    for (final sale in sales) {
      final customerName = sale.customerId == null
          ? 'Venta de contado'
          : customerNames[sale.customerId] ?? 'Cliente';
      final status = sale.status == 1
          ? 'Anulada'
          : sale.paymentStatus == 0
          ? 'Pagada'
          : sale.paymentStatus == 1
          ? 'Parcial'
          : 'Pendiente';
      entries.add(
        _MovementEntry(
          type: _MovementType.sale,
          date: sale.createdAt,
          title: sale.number,
          subtitle: '$customerName · $status',
          amountMinor: sale.totalMinor,
          sale: sale,
        ),
      );
    }

    for (final payment in payments) {
      final customerName = customerNames[payment.customerId] ?? 'Cliente';
      final sale = payment.saleId == null ? null : saleById[payment.saleId];
      final description = sale == null
          ? (payment.note?.trim().isNotEmpty == true
                ? payment.note!.trim()
                : 'Abono de cuenta')
          : 'Abono de ${sale.number} · $customerName';
      entries.add(
        _MovementEntry(
          type: _MovementType.payment,
          date: payment.createdAt,
          title: 'Abono · $customerName',
          subtitle: description,
          amountMinor: payment.amountMinor,
          payment: payment,
          reversed: reversedPaymentIds.contains(payment.id),
        ),
      );
    }

    for (final expense in expenses) {
      entries.add(
        _MovementEntry(
          type: _MovementType.expense,
          date: expense.createdAt,
          title: expense.concept,
          subtitle: expense.category,
          amountMinor: expense.amountMinor,
          expense: expense,
        ),
      );
    }

    for (final adjustment in adjustments) {
      final product = productById[adjustment.productId];
      entries.add(
        _MovementEntry(
          type: _MovementType.inventory,
          date: adjustment.createdAt,
          title: product?.name ?? 'Producto eliminado',
          subtitle: [
            _adjustmentTypeLabel(adjustment.kind),
            adjustment.reason,
            if (adjustment.note?.trim().isNotEmpty == true)
              adjustment.note!.trim(),
          ].join(' · '),
          amountMinor: adjustment.quantityMinor,
          adjustment: adjustment,
          product: product,
        ),
      );
    }

    accountMovements.sort((a, b) {
      final dateOrder = a.createdAt.compareTo(b.createdAt);
      return dateOrder != 0 ? dateOrder : a.id.compareTo(b.id);
    });
    final balances = <int, int>{};
    for (final movement in accountMovements) {
      final previous = balances[movement.customerId] ?? 0;
      final delta = movement.balanceAfterMinor - previous;
      balances[movement.customerId] = movement.balanceAfterMinor;
      entries.add(
        _MovementEntry(
          type: _MovementType.account,
          date: movement.createdAt,
          title: _accountMovementLabel(movement.kind),
          subtitle:
              '${customerNames[movement.customerId] ?? 'Cliente'} · ${movement.description}',
          amountMinor: movement.amountMinor,
          accountMovement: movement,
          accountDeltaMinor: delta,
        ),
      );
    }

    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  Future<void> _showEntry(_MovementEntry entry) async {
    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(entry.title),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_formatDate(entry.date)),
              const SizedBox(height: 8),
              Text(entry.subtitle),
              const SizedBox(height: 8),
              Text(_amountLabel(entry)),
              if (entry.type == _MovementType.account)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Este saldo se genera desde ventas y abonos. Edita o revierte el movimiento original para mantener la cuenta consistente.',
                  ),
                ),
              if (entry.type == _MovementType.sale && entry.sale?.status == 0)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Si se recibieron abonos, revierte esos abonos primero. La anulación restituye el stock y elimina el saldo pendiente; no devuelve efectivo automáticamente.',
                  ),
                ),
              if (entry.type == _MovementType.payment && !entry.reversed)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'La reversión ajusta el saldo del cliente y, si aplica, el monto pagado de la venta. No realiza una devolución de efectivo.',
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
          if (entry.type == _MovementType.expense)
            FilledButton.tonal(
              onPressed: () => Navigator.pop(dialogContext, 'edit-expense'),
              child: const Text('Editar'),
            ),
          if (entry.type == _MovementType.inventory &&
              entry.adjustment != null &&
              entry.product != null)
            FilledButton.tonal(
              onPressed: () => Navigator.pop(dialogContext, 'edit-inventory'),
              child: const Text('Editar'),
            ),
          if (entry.type == _MovementType.sale && entry.sale?.status == 0)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, 'cancel-sale'),
              child: const Text('Anular venta'),
            ),
          if (entry.type == _MovementType.payment && !entry.reversed)
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              onPressed: () => Navigator.pop(dialogContext, 'reverse-payment'),
              child: const Text('Revertir abono'),
            ),
        ],
      ),
    );

    if (!mounted || action == null) return;
    switch (action) {
      case 'edit-expense':
        await _editExpense(entry.expense!);
      case 'edit-inventory':
        await _editAdjustment(entry.adjustment!, entry.product!);
      case 'cancel-sale':
        await _cancelSale(entry.sale!);
      case 'reverse-payment':
        await _reversePayment(entry.payment!);
    }
  }

  Future<void> _editExpense(Expense expense) async {
    const categories = ['Operativo', 'Transporte', 'Suministros', 'Otros'];
    final categoryController = ValueNotifier<String>(expense.category);
    final conceptController = TextEditingController(text: expense.concept);
    final amountController = TextEditingController(
      text: _formatMoneyInput(expense.amountMinor),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar gasto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ValueListenableBuilder<String>(
              valueListenable: categoryController,
              builder: (context, category, _) =>
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    items: [
                      if (!categories.contains(category))
                        DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      ...categories.map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) categoryController.value = value;
                    },
                  ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: conceptController,
              decoration: const InputDecoration(labelText: 'Concepto'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: const [PositiveDecimalInputFormatter()],
              decoration: const InputDecoration(labelText: 'Monto CUP'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (saved != true) {
      categoryController.dispose();
      conceptController.dispose();
      amountController.dispose();
      return;
    }

    await _runAndReload(
      () => ExpenseRepository(ref.read(isarProvider)).update(
        expenseId: expense.id,
        category: categoryController.value,
        concept: conceptController.text,
        amountMinor: _parseMoney(amountController.text),
      ),
    );
    categoryController.dispose();
    conceptController.dispose();
    amountController.dispose();
  }

  Future<void> _editAdjustment(
    StockAdjustment adjustment,
    Product product,
  ) async {
    final initialQuantity = adjustment.kind == 4
        ? -adjustment.quantityMinor
        : adjustment.quantityMinor;
    final quantityController = TextEditingController(
      text: product.measureUnit == 2
          ? initialQuantity.toString()
          : _formatQuantity(initialQuantity),
    );
    final reasonController = TextEditingController(text: adjustment.reason);
    final noteController = TextEditingController(text: adjustment.note);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar movimiento de inventario'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: quantityController,
              keyboardType: product.measureUnit == 2
                  ? TextInputType.number
                  : const TextInputType.numberWithOptions(
                      signed: true,
                      decimal: true,
                    ),
              inputFormatters: product.measureUnit == 2
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : const [SignedDecimalInputFormatter()],
              decoration: InputDecoration(
                labelText: 'Cantidad (${_unitLabel(product.measureUnit)})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(labelText: 'Motivo'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Nota'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (saved != true) {
      quantityController.dispose();
      reasonController.dispose();
      noteController.dispose();
      return;
    }

    final quantity = product.measureUnit == 2
        ? int.tryParse(quantityController.text.trim()) ?? 0
        : _parseQuantity(quantityController.text);
    await _runAndReload(
      () => StockAdjustmentRepository(ref.read(isarProvider)).update(
        adjustmentId: adjustment.id,
        quantityMinor: quantity,
        reason: reasonController.text,
        note: noteController.text,
      ),
    );
    quantityController.dispose();
    reasonController.dispose();
    noteController.dispose();
  }

  Future<void> _cancelSale(Sale sale) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anular venta'),
        content: const Text(
          'Se restituirá el stock y se eliminará el saldo pendiente. Revierte primero los abonos que deban devolverse; esta acción no devuelve efectivo automáticamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Anular venta'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _runAndReload(
      () => SaleRepository(ref.read(isarProvider)).cancelSale(sale.id),
    );
  }

  Future<void> _reversePayment(Payment payment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Revertir abono'),
        content: const Text(
          'El abono se mantendrá en el historial como revertido y aumentará el saldo pendiente. Si hubo devolución de efectivo, regístrala también en Caja.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Revertir abono'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _runAndReload(
      () => SaleRepository(ref.read(isarProvider)).reversePayment(payment.id),
    );
  }

  Future<void> _runAndReload(Future<void> Function() action) async {
    try {
      await action();
      if (!mounted) return;
      setState(() => _entriesFuture = _loadEntries());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Movimiento actualizado')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
        ),
      );
    }
  }

  String _amountLabel(_MovementEntry entry) {
    if (entry.type == _MovementType.inventory) {
      final quantity = entry.amountMinor;
      final unit = _unitLabel(entry.product?.measureUnit ?? 2);
      final formatted = entry.product?.measureUnit == 2
          ? quantity.abs().toString()
          : _formatQuantity(quantity.abs());
      final sign = quantity > 0 ? '+' : '';
      return '$sign$formatted $unit';
    }
    if (entry.type == _MovementType.account) {
      final delta = entry.accountDeltaMinor ?? 0;
      return '${delta > 0
          ? '+'
          : delta < 0
          ? '-'
          : ''}${_formatMoney(delta.abs())} CUP';
    }

    final sign = switch (entry.type) {
      _MovementType.expense => '-',
      _MovementType.payment => '-',
      _ => '+',
    };
    return '$sign${_formatMoney(entry.amountMinor)} CUP';
  }

  String _filterLabel(_MovementType? type) => switch (type) {
    null => 'Todos',
    _MovementType.sale => 'Ventas',
    _MovementType.payment => 'Abonos',
    _MovementType.expense => 'Gastos',
    _MovementType.inventory => 'Inventario',
    _MovementType.account => 'Cuentas',
  };

  IconData _iconFor(_MovementType type) => switch (type) {
    _MovementType.sale => Icons.shopping_bag_outlined,
    _MovementType.payment => Icons.payments_outlined,
    _MovementType.expense => Icons.receipt_long_outlined,
    _MovementType.inventory => Icons.inventory_2_outlined,
    _MovementType.account => Icons.account_balance_wallet_outlined,
  };

  String _adjustmentTypeLabel(int kind) => switch (kind) {
    1 => 'Entrada',
    4 => 'Merma',
    6 => 'Corrección',
    _ => 'Ajuste',
  };

  String _accountMovementLabel(int kind) => switch (kind) {
    0 => 'Cargo de cuenta',
    1 => 'Abono de cuenta',
    3 => 'Anulación de deuda',
    4 => 'Reversión de abono',
    _ => 'Ajuste de cuenta',
  };

  String _unitLabel(int unit) => switch (unit) {
    0 => 'g',
    1 => 'kg',
    3 => 'lb',
    _ => 'unidad',
  };

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  String _formatMoney(int minor) =>
      '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')}';

  String _formatMoneyInput(int minor) => _formatMoney(minor);

  String _formatQuantity(int minor) {
    final absolute = minor.abs();
    final whole = absolute ~/ 100;
    final fraction = absolute % 100;
    final sign = minor < 0 ? '-' : '';
    if (fraction == 0) return '$sign$whole';
    return '$sign$whole.${fraction.toString().padLeft(2, '0')}'.replaceFirst(
      RegExp(r'0+$'),
      '',
    );
  }

  int _parseMoney(String value) => _parseDecimalMinor(value);

  int _parseQuantity(String value) => _parseDecimalMinor(value);

  int _parseDecimalMinor(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 0;
    final negative = normalized.startsWith('-');
    final unsigned = negative ? normalized.substring(1) : normalized;
    final parts = unsigned.split('.');
    final whole = int.tryParse(parts.first) ?? 0;
    final fraction = parts.length > 1
        ? int.tryParse(parts[1].padRight(2, '0').substring(0, 2)) ?? 0
        : 0;
    final result = whole * 100 + fraction;
    return negative ? -result : result;
  }
}
