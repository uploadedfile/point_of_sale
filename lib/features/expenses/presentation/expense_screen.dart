import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database.dart';
import '../../../core/decimal_input_formatter.dart';
import '../data/expense.dart';
import '../data/expense_repository.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key});

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  int _loadVersion = 0;

  @override
  Widget build(BuildContext context) {
    final repository = ExpenseRepository(ref.watch(isarProvider));

    return Scaffold(
      appBar: AppBar(title: const Text('Gastos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showExpenseDialog(repository),
        icon: const Icon(Icons.add),
        label: const Text('Gasto'),
      ),
      body: FutureBuilder<List<Expense>>(
        key: ValueKey(_loadVersion),
        future: repository.list(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final expenses = snapshot.data ?? [];
          if (expenses.isEmpty) {
            return const Center(child: Text('No hay gastos registrados'));
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: expenses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final expense = expenses[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
                  title: Text(expense.concept),
                  subtitle: Text(expense.category),
                  trailing: Text(
                    '${expense.amountMinor ~/ 100}.${(expense.amountMinor % 100).toString().padLeft(2, '0')} CUP',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showExpenseDialog(ExpenseRepository repository) async {
    final conceptController = TextEditingController();
    final amountController = TextEditingController();
    var category = 'Operativo';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nuevo gasto'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    items: const [
                      DropdownMenuItem(value: 'Operativo', child: Text('Operativo')),
                      DropdownMenuItem(value: 'Transporte', child: Text('Transporte')),
                      DropdownMenuItem(value: 'Suministros', child: Text('Suministros')),
                      DropdownMenuItem(value: 'Otros', child: Text('Otros')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => category = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: conceptController,
                    decoration: const InputDecoration(labelText: 'Concepto'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
            );
          },
        );
      },
    );

    if (saved != true) return;

    try {
      await repository.save(
        category: category,
        concept: conceptController.text,
        amountMinor: _parseMinor(amountController.text),
      );
      if (mounted) setState(() => _loadVersion++);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString().replaceFirst('ArgumentError: ', ''))),
        );
      }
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
}
