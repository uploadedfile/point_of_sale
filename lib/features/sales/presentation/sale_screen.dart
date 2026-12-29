import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database.dart';
import '../../../core/decimal_input_formatter.dart';
import '../../customers/data/customer.dart';
import '../../customers/data/customer_repository.dart';
import '../../products/data/product.dart';
import '../../settings/data/exchange_rate.dart';
import '../../settings/data/exchange_rate_repository.dart';
import '../data/sale.dart';
import '../data/sale_repository.dart';
import 'receipt_service.dart';
import '../domain/sale_line.dart';

class SaleScreen extends ConsumerStatefulWidget {
  const SaleScreen({super.key});

  @override
  ConsumerState<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends ConsumerState<SaleScreen> {
  final _paidController = TextEditingController();
  final _paidUsdController = TextEditingController();
  int _methodCode = 0;
  final Map<int, int> _quantities = {};
  final Map<int, TextEditingController> _quantityControllers = {};
  int? _customerId;
  final _customerSearchController = TextEditingController();
  late Future<_SaleOptions> _optionsFuture;
  late final StreamSubscription<void> _productChanges;

  @override
  void initState() {
    super.initState();
    _optionsFuture = _loadOptions(appIsar);
    _productChanges = appIsar.products.watchLazy().listen((_) {
      if (!mounted) return;
      setState(() {
        _optionsFuture = _loadOptions(appIsar);
      });
    });
  }

  @override
  void dispose() {
    _productChanges.cancel();
    _paidController.dispose();
    _paidUsdController.dispose();
    _customerSearchController.dispose();
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isar = ref.watch(isarProvider);
    final repository = SaleRepository(isar);

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva venta')),
      body: FutureBuilder<_SaleOptions>(
        future: _optionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final options = snapshot.data!;
          final total = _calculateTotal(options.products);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customerSearchController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Buscar o crear cliente',
                        hintText: 'Nombre del cliente',
                        prefixIcon: Icon(Icons.person_search_outlined),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Crear cliente',
                    onPressed: () => _createCustomerQuick(repository, isar),
                    icon: const Icon(Icons.person_add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _CustomerQuickResults(
                customers: _filteredCustomers(options.customers),
                selectedCustomerId: _customerId,
                selectedCustomer: _selectedCustomer(options.customers),
                onCash: _selectCashCustomer,
                onSelect: (customer) {
                  setState(() {
                    _customerId = customer.id;
                    _customerSearchController.text = customer.name;
                  });
                },
              ),
              const SizedBox(height: 16),
              Text('Productos', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (options.products.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Primero registra productos en Inventario.'),
                  ),
                )
              else
                ...options.products.map((product) {
                  return Card(
                    child: ListTile(
                      title: Text(product.name),
                      subtitle: Text(
                        '${product.salePriceMinor ~/ 100}.${(product.salePriceMinor % 100).toString().padLeft(2, '0')} CUP · Stock ${product.measureUnit == 2 ? product.stockMinor.toString() : _formatQuantityMinor(product.stockMinor)} ${_unitLabel(product.measureUnit)}',
                      ),
                      trailing: SizedBox(
                        width: 96,
                        child: TextField(
                          key: ValueKey('quantity-${product.id}'),
                          controller: _quantityController(product),
                          textAlign: TextAlign.center,
                          keyboardType: product.measureUnit == 2
                              ? TextInputType.number
                              : const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                          inputFormatters: product.measureUnit == 2
                              ? [FilteringTextInputFormatter.digitsOnly]
                              : const [PositiveDecimalInputFormatter()],
                          decoration: InputDecoration(
                            hintText: '0',
                            suffixText: _unitLabel(product.measureUnit),
                            isDense: true,
                          ),
                          onChanged: (value) {
                            final minor = product.measureUnit == 2
                                ? int.tryParse(value) ?? 0
                                : _parseQuantityMinor(value);
                            setState(() {
                              _quantities[product.id] =
                                  minor > product.stockMinor
                                  ? product.stockMinor
                                  : minor;
                            });
                          },
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _methodCode,
                isExpanded: true,
                isDense: true,
                decoration: const InputDecoration(labelText: 'Método de pago'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Efectivo CUP')),
                  DropdownMenuItem(value: 1, child: Text('Efectivo USD')),
                  DropdownMenuItem(value: 2, child: Text('Pago mixto')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _methodCode = value);
                },
              ),
              const SizedBox(height: 12),
              if (_methodCode == 0 || _methodCode == 2)
                TextField(
                  controller: _paidController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [PositiveDecimalInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Monto pagado CUP',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
              if (_methodCode == 1 || _methodCode == 2) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _paidUsdController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: const [PositiveDecimalInputFormatter()],
                  decoration: const InputDecoration(
                    labelText: 'Monto pagado USD',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Total')),
                      Text(
                        '${total ~/ 100}.${(total % 100).toString().padLeft(2, '0')} CUP',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _confirmSale(repository),
            icon: const Icon(Icons.check),
            label: const Text('Confirmar venta'),
          ),
        ),
      ),
    );
  }

  Future<_SaleOptions> _loadOptions(Isar isar) async {
    final products = await isar.products.where().findAll();
    final customers = await isar.customers.where().findAll();
    final rateRepository = ExchangeRateRepository(isar);
    final rate = await rateRepository.activeRate();
    return _SaleOptions(
      products: products.where((Product item) => item.active).toList(),
      customers: customers.where((Customer item) => item.active).toList(),
      exchangeRate: rate,
    );
  }

  List<Customer> _filteredCustomers(List<Customer> customers) {
    final query = _customerSearchController.text.trim().toLowerCase();
    if (query.isEmpty) return customers.take(5).toList();
    return customers
        .where((customer) => customer.name.toLowerCase().contains(query))
        .take(5)
        .toList();
  }

  Customer? _selectedCustomer(List<Customer> customers) {
    for (final customer in customers) {
      if (customer.id == _customerId) return customer;
    }
    return null;
  }

  Future<void> _createCustomerQuick(
    SaleRepository saleRepository,
    Isar isar,
  ) async {
    final nameController = TextEditingController(
      text: _customerSearchController.text.trim(),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cliente rápido'),
          content: TextField(
            controller: nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Crear'),
            ),
          ],
        );
      },
    );

    if (saved != true) return;

    try {
      final now = DateTime.now();
      final customer = Customer()
        ..name = nameController.text
        ..active = true
        ..createdAt = now
        ..updatedAt = now;
      final customerId = await CustomerRepository(isar).save(customer);
      final savedCustomer = await isar.customers.get(customerId);
      if (savedCustomer == null) {
        throw StateError('No se pudo cargar el cliente recién creado');
      }

      if (!mounted) return;
      setState(() {
        _optionsFuture = _loadOptions(isar);
        _customerId = customerId;
        _customerSearchController.text = savedCustomer.name;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
        ),
      );
    }
  }

  TextEditingController _quantityController(Product product) {
    final controller = _quantityControllers.putIfAbsent(
      product.id,
      () => TextEditingController(),
    );
    return controller;
  }

  List<SaleLine> _buildLines(List<Product> products) {
    return products
        .where((product) => (_quantities[product.id] ?? 0) > 0)
        .map(
          (product) => SaleLine(
            productId: product.id,
            quantityMinor: _quantities[product.id]!,
          ),
        )
        .toList();
  }

  String _unitLabel(int measureUnit) {
    return switch (measureUnit) {
      0 => 'g',
      1 => 'kg',
      3 => 'lb',
      _ => 'unidad',
    };
  }

  String _formatQuantityMinor(int minor) {
    final whole = minor ~/ 100;
    final fraction = minor % 100;
    if (fraction == 0) return whole.toString();
    return '$whole.${fraction.toString().padLeft(2, '0')}'.replaceFirst(
      RegExp(r'0+$'),
      '',
    );
  }

  int _parseQuantityMinor(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 0;
    final parts = normalized.split('.');
    final whole = int.tryParse(parts.first) ?? 0;
    final fraction = parts.length > 1
        ? int.tryParse(parts[1].padRight(2, '0').substring(0, 2)) ?? 0
        : 0;
    return whole * 100 + fraction;
  }

  int _calculateTotal(List<Product> products) {
    var total = 0;
    for (final product in products) {
      final quantityMinor = _quantities[product.id] ?? 0;
      total += product.measureUnit == 2
          ? product.salePriceMinor * quantityMinor
          : product.salePriceMinor * quantityMinor ~/ 100;
    }
    return total;
  }

  Future<void> _confirmSale(SaleRepository repository) async {
    try {
      final isar = ref.read(isarProvider);
      final products = await isar.products.where().findAll();
      final activeProducts = products
          .where((Product item) => item.active)
          .toList();
      final lines = _buildLines(activeProducts);

      final rateRepository = ExchangeRateRepository(isar);
      final rate = await rateRepository.activeRate();
      var paidMinor = _parseMinor(_paidController.text);

      if (_methodCode == 1 || _methodCode == 2) {
        if (rate == null) {
          throw ArgumentError(
            'Configura una tasa CUP/USD antes de cobrar en USD',
          );
        }
        final usdMinor = _parseMinor(_paidUsdController.text);
        paidMinor += rateRepository.convertUsdMinorToCupMinor(
          usdMinor,
          rate.cupPerUsdMinor,
        );
      }

      final saleId = await repository.createSale(
        customerId: _customerId,
        lines: lines,
        paidMinor: paidMinor,
        methodCode: _methodCode,
        currencyCode: _methodCode == 1 || _methodCode == 2 ? 1 : 0,
        exchangeRateId: rate?.id,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Venta registrada'),
          action: SnackBarAction(
            label: 'Recibo',
            onPressed: () async {
              final sale = await isar.sales.get(saleId);
              if (sale == null || !mounted) return;
              await ReceiptService(isar)
                  .shareText(await ReceiptService(isar).buildSaleReceipt(sale));
            },
          ),
        ),
      );
      setState(() {
        _quantities.clear();
        for (final controller in _quantityControllers.values) {
          controller.clear();
        }
        _paidController.clear();
        _paidUsdController.clear();
        _methodCode = 0;
        _customerId = null;
        _customerSearchController.clear();
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('ArgumentError: ', '')),
        ),
      );
    }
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

  void _selectCashCustomer() {
    setState(() {
      _customerId = null;
      _customerSearchController.clear();
    });
  }
}

class _CustomerQuickResults extends StatelessWidget {
  const _CustomerQuickResults({
    required this.customers,
    required this.selectedCustomerId,
    required this.selectedCustomer,
    required this.onCash,
    required this.onSelect,
  });

  final List<Customer> customers;
  final int? selectedCustomerId;
  final Customer? selectedCustomer;
  final VoidCallback onCash;
  final ValueChanged<Customer> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedCustomer != null)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              dense: true,
              leading: const Icon(Icons.person_outline),
              title: Text('Cliente: ${selectedCustomer!.name}'),
              trailing: IconButton(
                tooltip: 'Quitar cliente',
                onPressed: onCash,
                icon: const Icon(Icons.close),
              ),
            ),
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: const Icon(Icons.money_outlined, size: 18),
              label: const Text('Venta al contado'),
              onPressed: onCash,
            ),
          ),
        if (customers.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: customers.map((customer) {
              return ChoiceChip(
                label: Text(customer.name),
                selected: selectedCustomerId == customer.id,
                onSelected: (_) => onSelect(customer),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _SaleOptions {
  const _SaleOptions({
    required this.products,
    required this.customers,
    required this.exchangeRate,
  });

  final List<Product> products;
  final List<Customer> customers;
  final ExchangeRate? exchangeRate;
}
