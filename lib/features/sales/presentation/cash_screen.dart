import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database.dart';
import '../../customers/data/account_movement.dart';
import '../../expenses/presentation/expense_screen.dart';
import '../data/sale.dart';
import '../data/sale_repository.dart';
import 'receipt_service.dart';

class CashScreen extends ConsumerStatefulWidget {
  const CashScreen({super.key});

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  DateTime? _startDate;
  String _statusFilter = 'Todas';

  Future<void> _confirmCancel(
    BuildContext context,
    SaleRepository repository,
    Sale sale,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancelar venta'),
          content: Text(
            'Se revertirá el stock y el saldo pendiente de ${sale.number}. '
            'Si se recibieron abonos que deban devolverse, revierte esos abonos '
            'primero. La anulación no devuelve efectivo automáticamente.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Cancelar venta'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await repository.cancelSale(sale.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Venta cancelada')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _shareReceipt(
    BuildContext context,
    SaleRepository repository,
    Sale sale,
  ) async {
    final service = ReceiptService(repository.isar);
    final receipt = await service.buildSaleReceipt(sale);
    await service.shareText(receipt);
  }

  Future<void> _showSaleActions(
    BuildContext context,
    SaleRepository repository,
    Sale sale,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, 'detail'),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Ver detalle'),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, 'receipt'),
                  icon: const Icon(Icons.share),
                  label: const Text('Compartir recibo'),
                ),
                if (sale.status == 0) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context, 'cancel'),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancelar venta'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );

    if (!context.mounted) return;

    if (action == 'receipt') {
      await _shareReceipt(context, repository, sale);
    } else if (action == 'detail') {
      await _showSaleDetail(context, repository, sale);
    } else if (action == 'cancel') {
      await _confirmCancel(context, repository, sale);
    }
  }

  Future<void> _showSaleDetail(
    BuildContext context,
    SaleRepository repository,
    Sale sale,
  ) async {
    final items = await repository.itemsForSale(sale.id);
    final payments = await repository.paymentsForSale(sale.id);
    final accountMovements = await repository.isar.accountMovements
        .where()
        .findAll();
    final reversedPaymentIds = accountMovements
        .where((movement) => movement.kind == 4 && movement.paymentId != null)
        .map((movement) => movement.paymentId!)
        .toSet();
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Detalle ${sale.number}'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total: ${sale.totalMinor ~/ 100}.${(sale.totalMinor % 100).toString().padLeft(2, '0')} CUP',
                ),
                Text(
                  'Pagado: ${sale.paidMinor ~/ 100}.${(sale.paidMinor % 100).toString().padLeft(2, '0')} CUP',
                ),
                Text(
                  'Pendiente: ${(sale.totalMinor - sale.paidMinor) ~/ 100}.${((sale.totalMinor - sale.paidMinor) % 100).toString().padLeft(2, '0')} CUP',
                ),
                const Divider(),
                ...items.map(
                  (item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item.productNameSnapshot),
                    subtitle: Text('Cantidad: ${item.quantityMinor}'),
                    trailing: Text(
                      '${item.subtotalMinor ~/ 100}.${(item.subtotalMinor % 100).toString().padLeft(2, '0')}',
                    ),
                  ),
                ),
                if (payments.isNotEmpty) ...[
                  const Divider(),
                  const Text('Pagos'),
                  ...payments.map(
                    (payment) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${payment.amountMinor ~/ 100}.${(payment.amountMinor % 100).toString().padLeft(2, '0')} CUP',
                      ),
                      subtitle: Text(
                        '${payment.createdAt.day}/${payment.createdAt.month}/${payment.createdAt.year}'
                        '${reversedPaymentIds.contains(payment.id) ? ' · Revertido' : ''}',
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repository = SaleRepository(ref.watch(isarProvider));

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Caja'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Ventas'),
              Tab(text: 'Gastos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            FutureBuilder<List<Sale>>(
              future: repository.list(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var sales = snapshot.data ?? [];
                if (_startDate != null) {
                  sales = sales.where((sale) {
                    return !sale.createdAt.isBefore(_startDate!);
                  }).toList();
                }
                if (_statusFilter != 'Todas') {
                  sales = sales.where((sale) {
                    final status = sale.status == 1
                        ? 'Cancelada'
                        : sale.paymentStatus == 0
                        ? 'Pagada'
                        : sale.paymentStatus == 1
                        ? 'Pago parcial'
                        : 'Pendiente';
                    return status == _statusFilter;
                  }).toList();
                }
                if (sales.isEmpty) {
                  return const Center(
                    child: Text('No hay ventas con esos filtros'),
                  );
                }
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _statusFilter,
                              decoration: const InputDecoration(
                                labelText: 'Estado',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Todas',
                                  child: Text('Todas'),
                                ),
                                DropdownMenuItem(
                                  value: 'Pagada',
                                  child: Text('Pagadas'),
                                ),
                                DropdownMenuItem(
                                  value: 'Pago parcial',
                                  child: Text('Pago parcial'),
                                ),
                                DropdownMenuItem(
                                  value: 'Pendiente',
                                  child: Text('Pendientes'),
                                ),
                                DropdownMenuItem(
                                  value: 'Cancelada',
                                  child: Text('Canceladas'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _statusFilter = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'Filtrar desde una fecha',
                            onPressed: () async {
                              final date = await showDatePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 365),
                                ),
                                initialDate: _startDate ?? DateTime.now(),
                              );
                              if (date != null) {
                                setState(() => _startDate = date);
                              }
                            },
                            icon: const Icon(Icons.calendar_month),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: sales.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final sale = sales[index];
                          final status = sale.status == 1
                              ? 'Cancelada'
                              : sale.paymentStatus == 0
                              ? 'Pagada'
                              : sale.paymentStatus == 1
                              ? 'Pago parcial'
                              : 'Pendiente';
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.receipt_long_outlined),
                              title: Text(sale.number),
                              subtitle: Text(status),
                              trailing: Text(
                                '${sale.totalMinor ~/ 100}.${(sale.totalMinor % 100).toString().padLeft(2, '0')} CUP',
                              ),
                              onTap: () =>
                                  _showSaleActions(context, repository, sale),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            const ExpenseScreen(),
          ],
        ),
      ),
    );
  }
}
