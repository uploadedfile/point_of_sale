import 'package:isar_community/isar.dart';

import 'account_movement.dart';
import 'customer.dart';

class CustomerRepository {
  CustomerRepository(this.isar);

  final Isar isar;

  Future<List<Customer>> list({bool includeInactive = false}) async {
    final customers = await isar.customers.where().findAll();
    if (includeInactive) return customers;
    return customers.where((customer) => customer.active).toList();
  }

  Future<List<Customer>> search(String query) async {
    final normalized = query.trim().toLowerCase();
    final customers = await list();
    if (normalized.isEmpty) return customers;

    return customers.where((customer) {
      final nickname = customer.nickname?.toLowerCase() ?? '';
      return customer.name.toLowerCase().contains(normalized) ||
          nickname.contains(normalized);
    }).toList();
  }

  Future<Id> save(Customer customer) async {
    if (customer.name.trim().isEmpty) {
      throw ArgumentError('El nombre del cliente es obligatorio');
    }
    if (customer.phone != null && customer.phone!.trim().isEmpty) {
      customer.phone = null;
    }
    if (customer.creditLimitMinor != null && customer.creditLimitMinor! < 0) {
      throw ArgumentError('El límite de crédito no puede ser negativo');
    }

    final now = DateTime.now();
    customer.name = customer.name.trim();
    customer.updatedAt = now;

    return isar.writeTxn(() => isar.customers.put(customer));
  }

  Future<void> deactivate(int customerId) async {
    await isar.writeTxn(() async {
      final customer = await isar.customers.get(customerId);
      if (customer == null || !customer.active) {
        throw ArgumentError('El cliente no está disponible');
      }

      final movements = await isar.accountMovements
          .filter()
          .customerIdEqualTo(customerId)
          .findAll();
      movements.sort((a, b) {
        final dateOrder = a.createdAt.compareTo(b.createdAt);
        return dateOrder != 0 ? dateOrder : a.id.compareTo(b.id);
      });
      final balanceMinor = movements.isEmpty
          ? 0
          : movements.last.balanceAfterMinor;
      if (balanceMinor > 0) {
        throw ArgumentError(
          'No se puede eliminar: el cliente todavía debe '
          '${balanceMinor ~/ 100}.${(balanceMinor % 100).toString().padLeft(2, '0')} CUP',
        );
      }

      customer
        ..active = false
        ..updatedAt = DateTime.now();
      await isar.customers.put(customer);
    });
  }
}
