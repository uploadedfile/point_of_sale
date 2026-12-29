import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../../core/database.dart';
import '../../../core/decimal_input_formatter.dart';
import '../data/product.dart';
import '../data/product_repository.dart';
import '../data/stock_adjustment_repository.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  int _loadVersion = 0;

  @override
  Widget build(BuildContext context) {
    final repository = ProductRepository(ref.watch(isarProvider));

    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductDialog(repository),
        icon: const Icon(Icons.add),
        label: const Text('Producto'),
      ),
      body: FutureBuilder<List<Product>>(
        key: ValueKey(_loadVersion),
        future: repository.list(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('No hay productos registrados'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = products[index];
              final unit = switch (product.measureUnit) {
                0 => 'g',
                1 => 'kg',
                3 => 'lb',
                _ => 'unidad',
              };
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(product.name.characters.first.toUpperCase()),
                  ),
                  title: Text(product.name),
                  subtitle: Text('Stock: ${formatProductStock(product)} $unit'),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Acciones',
                    onSelected: (value) {
                      if (value == 'delete') {
                        _confirmDeleteProduct(repository, product);
                      } else {
                        _showAdjustmentDialog(product, value);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'entry', child: Text('Entrada')),
                      PopupMenuItem(value: 'damage', child: Text('Merma')),
                      PopupMenuItem(
                        value: 'correction',
                        child: Text('Corrección'),
                      ),
                      PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.delete_outline),
                          title: Text('Eliminar'),
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _showProductDialog(repository, product: product),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteProduct(
    ProductRepository repository,
    Product product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          'Se quitará "${product.name}" del inventario y ya no aparecerá '
          'en las ventas. Las ventas y los movimientos anteriores se conservarán.',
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
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await repository.deactivate(product.id);
      if (!mounted) return;
      setState(() => _loadVersion++);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto eliminado del inventario')),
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

  Future<void> _showAdjustmentDialog(Product product, String action) async {
    final quantityController = TextEditingController();
    final noteController = TextEditingController();

    final title = switch (action) {
      'entry' => 'Entrada de stock',
      'damage' => 'Registrar merma',
      _ => 'Corrección de stock',
    };

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: quantityController,
                keyboardType: action == 'correction'
                    ? const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      )
                    : (product.measureUnit == 2
                          ? TextInputType.number
                          : const TextInputType.numberWithOptions(
                              decimal: true,
                            )),
                inputFormatters: action == 'correction'
                    ? [
                        SignedDecimalInputFormatter(
                          allowDecimal: product.measureUnit != 2,
                        ),
                      ]
                    : (product.measureUnit == 2
                          ? [FilteringTextInputFormatter.digitsOnly]
                          : const [PositiveDecimalInputFormatter()]),
                decoration: const InputDecoration(labelText: 'Cantidad'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Motivo o nota'),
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

    final quantity = product.measureUnit == 2
        ? int.tryParse(quantityController.text.trim()) ?? 0
        : (action == 'correction'
              ? _parseSignedQuantityMinor(quantityController.text)
              : _parseQuantityMinor(quantityController.text));
    final kind = switch (action) {
      'entry' => 1,
      'damage' => 4,
      _ => 6,
    };

    try {
      await StockAdjustmentRepository(ref.read(isarProvider)).adjust(
        productId: product.id,
        quantityMinor: quantity,
        kind: kind,
        reason: title,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      );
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

  Future<void> _showProductDialog(
    ProductRepository repository, {
    Product? product,
  }) async {
    final nameController = TextEditingController(text: product?.name);
    final costController = TextEditingController(
      text: product == null
          ? ''
          : '${product.costAmountMinor ~/ 100}.${(product.costAmountMinor % 100).toString().padLeft(2, '0')}',
    );
    final priceController = TextEditingController(
      text: product == null
          ? ''
          : '${product.salePriceMinor ~/ 100}.${(product.salePriceMinor % 100).toString().padLeft(2, '0')}',
    );
    final stockController = TextEditingController(
      text: product == null ? '' : formatProductStock(product),
    );
    var measureUnit = product?.measureUnit ?? 2;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                product == null ? 'Nuevo producto' : 'Editar producto',
              ),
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
                    DropdownButtonFormField<int>(
                      initialValue: measureUnit,
                      decoration: const InputDecoration(labelText: 'Unidad'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Gramos')),
                        DropdownMenuItem(value: 1, child: Text('Kilogramos')),
                        DropdownMenuItem(value: 2, child: Text('Unidad')),
                        DropdownMenuItem(value: 3, child: Text('Libras (lb)')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => measureUnit = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: costController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: const [PositiveDecimalInputFormatter()],
                      decoration: const InputDecoration(labelText: 'Costo CUP'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: const [PositiveDecimalInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Precio CUP',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: stockController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: const [PositiveDecimalInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Stock inicial',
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
      },
    );

    if (saved != true) return;

    final now = DateTime.now();
    final enteredStock = measureUnit == 2
        ? int.tryParse(stockController.text.trim()) ?? 0
        : _parseQuantityMinor(stockController.text);
    final next =
        product ??
        (Product()
          ..createdAt = now
          ..active = true
          ..stockMinor = 0);
    next
      ..name = nameController.text
      ..measureUnit = measureUnit
      ..costAmountMinor = _parseMinor(costController.text)
      ..salePriceMinor = _parseMinor(priceController.text)
      ..stockMinor = product == null ? enteredStock : next.stockMinor
      ..active = true
      ..updatedAt = now;

    try {
      await repository.save(
        next,
        quantityEnteredMinor: product == null ? enteredStock : 0,
      );
      if (product != null) {
        await repository.setStock(product.id, enteredStock);
      }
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

  int _parseSignedQuantityMinor(String value) {
    final normalized = value.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return 0;
    final negative = normalized.startsWith('-');
    final unsigned = negative ? normalized.substring(1) : normalized;
    final parsed = _parseQuantityMinor(unsigned);
    return negative ? -parsed : parsed;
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

String formatProductStock(Product product) {
  return product.measureUnit == 2
      ? product.stockMinor.toString()
      : _formatFractionalQuantity(product.stockMinor);
}

String _formatFractionalQuantity(int minor) {
  final whole = minor ~/ 100;
  final fraction = minor % 100;
  return fraction == 0
      ? whole.toString()
      : '$whole.${fraction.toString().padLeft(2, '0')}'.replaceFirst(
          RegExp(r'0+$'),
          '',
        );
}
