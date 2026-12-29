import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database.dart';
import '../../../core/decimal_input_formatter.dart';
import '../data/account_movement.dart';
import '../data/customer.dart';
import '../data/customer_repository.dart';
import '../../payments/data/payment.dart';
import '../../sales/data/sale_repository.dart';
import '../../sales/data/sale.dart';
import '../../sales/presentation/receipt_service.dart';
import '../../reports/data/report_repository.dart';
import '../../settings/data/exchange_rate_repository.dart';

class CustomerScreen extends ConsumerStatefulWidget {
  const CustomerScreen({super.key});

  @override
  ConsumerState<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends ConsumerState<CustomerScreen> {
  final _searchController = TextEditingController();
  int _loadVersion = 0;
  bool _showOnlyDebtors = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<CustomerDebt>> _loadCustomerView(
    CustomerRepository repository,
  ) async {
    if (_showOnlyDebtors) {
      final debts = await ReportRepository(ref.read(isarProvider)).debts();
      final query = _searchController.text.trim().toLowerCase();
      if (query.isEmpty) return debts;
      return debts.where((debt) {
        final nickname = debt.customer.nickname?.toLowerCase() ?? '';
        return debt.customer.name.toLowerCase().contains(query) ||
            nickname.contains(query);
      }).toList();
    }

    final customers = await repository.search(_searchController.text);
    return customers
        .map(
          (customer) => CustomerDebt(
            customer: customer,
            balanceMinor: 0,
            lastMovement: null,
          ),
        )
        .toList();
  }

  String _formatMinor(int minor) =>
      '${minor ~/ 100}.${(minor % 100).toString().padLeft(2, '0')} CUP';

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    final repository = CustomerRepository(ref.watch(isarProvider));

    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCustomerDialog(repository),
        icon: const Icon(Icons.person_add),
        label: const Text('Cliente'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() => _loadVersion++),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por nombre o apodo',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Card(
              child: ListTile(
                leading: Icon(
                  _showOnlyDebtors
                      ? Icons.people_alt_outlined
                      : Icons.account_balance_wallet_outlined,
                ),
                title: Text(
                  _showOnlyDebtors ? 'Todos los clientes' : 'Lista de deudores',
                ),
                subtitle: Text(
                  _showOnlyDebtors
                      ? 'Volver a la lista completa de clientes'
                      : 'Mostrar clientes con saldo pendiente',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => setState(() {
                  _showOnlyDebtors = !_showOnlyDebtors;
                  _loadVersion++;
                }),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<CustomerDebt>>(
              key: ValueKey(_loadVersion),
              future: _loadCustomerView(repository),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final debts = snapshot.data ?? [];
                if (debts.isEmpty) {
                  return const Center(child: Text('No hay resultados'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: debts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final debt = debts[index];
                    final customer = debt.customer;
                    final nickname = customer.nickname == null
                        ? customer.phone ?? 'Sin teléfono'
                        : '"${customer.nickname}" · ${customer.phone ?? 'Sin teléfono'}';
                    final debtLabel = _showOnlyDebtors
                        ? '${_formatMinor(debt.balanceMinor)} · Último movimiento: ${debt.lastMovement == null ? 'sin registro' : _formatDate(debt.lastMovement!)}'
                        : nickname;
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(customer.name),
                        subtitle: Text(debtLabel),
                        onTap: () => _showCustomerActions(repository, customer),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCustomerActions(
    CustomerRepository repository,
    Customer customer,
  ) async {
    final saleRepository = SaleRepository(ref.read(isarProvider));
    final balance = await saleRepository.balanceForCustomer(customer.id);

    if (!mounted) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  customer.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Saldo: ${balance ~/ 100}.${(balance % 100).toString().padLeft(2, '0')} CUP',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, 'payment'),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Registrar abono'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'whatsapp'),
                  icon: const Icon(Icons.message_outlined),
                  label: const Text('Recordatorio'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'history'),
                  icon: const Icon(Icons.history),
                  label: const Text('Estado de cuenta'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, 'edit'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar cliente'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () => Navigator.pop(context, 'delete'),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar cliente'),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == 'whatsapp') {
      await _sendReminder(customer, balance);
    } else if (action == 'edit') {
      await _showCustomerDialog(repository, customer: customer);
    } else if (action == 'delete') {
      await _confirmDeleteCustomer(repository, customer);
    } else if (action == 'history') {
      await _showAccountHistory(customer);
    } else if (action == 'payment') {
      await _showPaymentDialog(saleRepository, customer.id);
      if (mounted) setState(() => _loadVersion++);
    }
  }

  Future<void> _confirmDeleteCustomer(
    CustomerRepository repository,
    Customer customer,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar cliente'),
        content: Text(
          'Se quitará a ${customer.name} de la lista de clientes. '
          'Sus ventas y movimientos anteriores se conservarán. '
          'Para eliminarlo, primero debe estar al día.',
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
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await repository.deactivate(customer.id);
      if (!mounted) return;
      setState(() => _loadVersion++);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cliente eliminado de la lista')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
        ),
      );
    }
  }

  Future<void> _sendReminder(Customer customer, int balanceMinor) async {
    final phone = customer.phone?.replaceAll(RegExp(r'[^0-9+]'), '') ?? '';
    final message =
        'Hola ${customer.name}, recordatorio: su saldo pendiente es '
        '${balanceMinor ~/ 100}.${(balanceMinor % 100).toString().padLeft(2, '0')} CUP.';

    if (phone.isEmpty) {
      await SharePlus.instance.share(ShareParams(text: message));
      return;
    }

    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir WhatsApp')),
        );
      }
    }
  }

  Future<void> _showAccountHistory(Customer customer) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AccountStatementScreen(
          customer: customer,
          isar: ref.read(isarProvider),
        ),
      ),
    );
    if (mounted) setState(() => _loadVersion++);
  }

  Future<void> _showPaymentDialog(
    SaleRepository repository,
    int customerId,
  ) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Registrar abono'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: const [PositiveDecimalInputFormatter()],
                decoration: const InputDecoration(labelText: 'Monto CUP'),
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
        );
      },
    );

    if (saved != true) return;

    try {
      final isar = ref.read(isarProvider);
      final activeRate = await ExchangeRateRepository(isar).activeRate();
      final paymentId = await repository.addPayment(
        customerId: customerId,
        amountMinor: _parseMinor(amountController.text),
        note: _emptyAsNull(noteController.text),
        exchangeRateId: activeRate?.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Abono registrado'),
            action: SnackBarAction(
              label: 'Recibo',
              onPressed: () async {
                final payment = await ref
                    .read(isarProvider)
                    .payments
                    .get(paymentId);
                if (payment == null) return;
                final service = ReceiptService(ref.read(isarProvider));
                await service.shareText(
                  await service.buildPaymentReceipt(payment),
                );
              },
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
          ),
        );
      }
    }
  }

  Future<void> _showCustomerDialog(
    CustomerRepository repository, {
    Customer? customer,
  }) async {
    final nameController = TextEditingController(text: customer?.name);
    final nicknameController = TextEditingController(text: customer?.nickname);
    final phoneController = TextEditingController(text: customer?.phone);
    final addressController = TextEditingController(text: customer?.address);
    final creditController = TextEditingController(
      text: customer?.creditLimitMinor == null
          ? ''
          : '${customer!.creditLimitMinor! ~/ 100}.${(customer.creditLimitMinor! % 100).toString().padLeft(2, '0')}',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(customer == null ? 'Nuevo cliente' : 'Editar cliente'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nicknameController,
                  decoration: const InputDecoration(labelText: 'Apodo'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Dirección'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: creditController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [PositiveDecimalInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Límite de crédito CUP',
                  ),
                ),
              ],
            ),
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
        );
      },
    );

    if (saved != true) return;

    final now = DateTime.now();
    final next =
        customer ??
        (Customer()
          ..createdAt = now
          ..active = true);
    next
      ..name = nameController.text
      ..nickname = _emptyAsNull(nicknameController.text)
      ..phone = _emptyAsNull(phoneController.text)
      ..address = _emptyAsNull(addressController.text)
      ..creditLimitMinor = creditController.text.trim().isEmpty
          ? null
          : _parseMinor(creditController.text)
      ..active = true
      ..updatedAt = now;

    try {
      await repository.save(next);
      if (mounted) setState(() => _loadVersion++);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
          ),
        );
      }
    }
  }

  String? _emptyAsNull(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  int _parseMinor(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 0;
    final parts = normalized.split('.');
    final major = int.tryParse(parts.first) ?? 0;
    final minor = parts.length > 1
        ? int.tryParse(parts[1].padRight(2, '0').substring(0, 2)) ?? 0
        : 0;
    return major * 100 + minor;
  }
}

class _AccountStatementScreen extends StatefulWidget {
  const _AccountStatementScreen({required this.customer, required this.isar});

  final Customer customer;
  final Isar isar;

  @override
  State<_AccountStatementScreen> createState() =>
      _AccountStatementScreenState();
}

class _AccountStatementScreenState extends State<_AccountStatementScreen> {
  late final Future<_StatementData> _statementFuture = _loadStatement();

  Future<_StatementData> _loadStatement() async {
    final movements = await widget.isar.accountMovements
        .filter()
        .customerIdEqualTo(widget.customer.id)
        .findAll();
    movements.sort((a, b) {
      final dateOrder = a.createdAt.compareTo(b.createdAt);
      return dateOrder != 0 ? dateOrder : a.id.compareTo(b.id);
    });

    final sales = await widget.isar.sales.where().findAll();
    final saleNumbers = {for (final sale in sales) sale.id: sale.number};

    var previousBalance = 0;
    var purchasesMinor = 0;
    var paymentsMinor = 0;
    var cancellationsMinor = 0;
    DateTime? lastPaymentAt;
    final entries = <_StatementEntry>[];
    final recordedPaymentIds = movements
        .where((movement) => movement.kind == 1 && movement.paymentId != null)
        .map((movement) => movement.paymentId!)
        .toSet();

    for (final movement in movements) {
      final changeMinor = movement.balanceAfterMinor - previousBalance;
      previousBalance = movement.balanceAfterMinor;
      if (movement.kind == 0 && changeMinor > 0) {
        purchasesMinor += changeMinor;
      } else if (movement.kind == 1) {
        paymentsMinor += changeMinor.abs();
        lastPaymentAt = movement.createdAt;
      } else if (movement.kind == 4 &&
          recordedPaymentIds.contains(movement.paymentId)) {
        paymentsMinor -= changeMinor.abs();
      } else if (movement.kind == 3) {
        cancellationsMinor += changeMinor.abs();
      }

      entries.add(
        _StatementEntry(
          movement: movement,
          changeMinor: changeMinor,
          saleNumber: saleNumbers[movement.saleId],
        ),
      );
    }

    return _StatementData(
      balanceMinor: previousBalance,
      purchasesMinor: purchasesMinor,
      paymentsMinor: paymentsMinor,
      cancellationsMinor: cancellationsMinor,
      lastPaymentAt: lastPaymentAt,
      entries: entries.reversed.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Estado de cuenta')),
      body: FutureBuilder<_StatementData>(
        future: _statementFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text('No se pudo cargar la cuenta: ${snapshot.error}'),
            );
          }

          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.customer.name,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.balanceMinor > 0 ? 'DEBE AHORA' : 'ESTÁ AL DÍA',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatMoney(data.balanceMinor),
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      if (data.lastPaymentAt != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Último abono: ${_formatDate(data.lastPaymentAt!)}',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _StatementSummary(
                purchasesMinor: data.purchasesMinor,
                paymentsMinor: data.paymentsMinor,
                cancellationsMinor: data.cancellationsMinor,
              ),
              const SizedBox(height: 20),
              Text(
                'Movimientos',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (data.entries.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Todavía no hay compras a crédito ni abonos.'),
                  ),
                )
              else
                ...data.entries.map(_buildEntry),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEntry(_StatementEntry entry) {
    final movement = entry.movement;
    final isIncrease = entry.changeMinor > 0;
    final kindLabel = switch (movement.kind) {
      0 => 'Compra a crédito',
      1 => 'Abono recibido',
      3 => 'Deuda anulada',
      4 => 'Abono revertido',
      _ => 'Ajuste de cuenta',
    };
    final changeLabel = _formatMoney(entry.changeMinor.abs());
    final description = entry.saleNumber == null
        ? movement.description
        : 'Venta ${entry.saleNumber}';
    final icon = movement.kind == 1
        ? Icons.payments_outlined
        : movement.kind == 3 || movement.kind == 4
        ? Icons.undo_outlined
        : Icons.shopping_bag_outlined;
    final color = movement.kind == 1 || movement.kind == 3
        ? Colors.green
        : Colors.deepOrange;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icon, color: color),
        ),
        title: Text(kindLabel),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${_formatDate(movement.createdAt)}${description.isEmpty ? '' : '\n$description'}\nDespués de esto debía: ${_formatMoney(movement.balanceAfterMinor)}',
          ),
        ),
        isThreeLine: true,
        trailing: SizedBox(
          width: 112,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isIncrease ? '+' : '-'}$changeLabel',
                textAlign: TextAlign.end,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
              Text(
                isIncrease ? 'Aumentó deuda' : 'Redujo deuda',
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatMoney(int minor) =>
      '${minor.abs() ~/ 100}.${(minor.abs() % 100).toString().padLeft(2, '0')} CUP';

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year} a las ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _StatementSummary extends StatelessWidget {
  const _StatementSummary({
    required this.purchasesMinor,
    required this.paymentsMinor,
    required this.cancellationsMinor,
  });

  final int purchasesMinor;
  final int paymentsMinor;
  final int cancellationsMinor;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          _SummaryRow(label: 'Compras fiadas', amountMinor: purchasesMinor),
          const Divider(height: 1),
          _SummaryRow(label: 'Abonos realizados', amountMinor: paymentsMinor),
          if (cancellationsMinor > 0) ...[
            const Divider(height: 1),
            _SummaryRow(
              label: 'Deuda anulada',
              amountMinor: cancellationsMinor,
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.amountMinor});

  final String label;
  final int amountMinor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label),
      trailing: Text(
        '${amountMinor ~/ 100}.${(amountMinor % 100).toString().padLeft(2, '0')} CUP',
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }
}

class _StatementData {
  const _StatementData({
    required this.balanceMinor,
    required this.purchasesMinor,
    required this.paymentsMinor,
    required this.cancellationsMinor,
    required this.lastPaymentAt,
    required this.entries,
  });

  final int balanceMinor;
  final int purchasesMinor;
  final int paymentsMinor;
  final int cancellationsMinor;
  final DateTime? lastPaymentAt;
  final List<_StatementEntry> entries;
}

class _StatementEntry {
  const _StatementEntry({
    required this.movement,
    required this.changeMinor,
    required this.saleNumber,
  });

  final AccountMovement movement;
  final int changeMinor;
  final String? saleNumber;
}
