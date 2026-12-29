import 'dart:convert';
import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../customers/data/account_movement.dart';
import '../../customers/data/customer.dart';
import '../../expenses/data/expense.dart';
import '../../payments/data/payment.dart';
import '../../products/data/product.dart';
import '../../products/data/stock_lot.dart';
import '../../products/data/stock_adjustment.dart';
import 'exchange_rate.dart';
import '../../sales/data/sale.dart';
import '../../sales/data/sale_item.dart';
import 'app_setting.dart';

class BackupRepository {
  BackupRepository(this.isar);

  final Isar isar;
  static const schemaVersion = 2;

  Future<String> exportJson() async {
    final backup = <String, dynamic>{
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'appSettings': (await isar.appSettings.where().findAll())
          .map(_settingMap)
          .toList(),
      'products': (await isar.products.where().findAll())
          .map(_productMap)
          .toList(),
      'stockLots': (await isar.stockLots.where().findAll())
          .map(_lotMap)
          .toList(),
      'customers': (await isar.customers.where().findAll())
          .map(_customerMap)
          .toList(),
      'sales': (await isar.sales.where().findAll()).map(_saleMap).toList(),
      'saleItems': (await isar.saleItems.where().findAll())
          .map(_saleItemMap)
          .toList(),
      'payments': (await isar.payments.where().findAll())
          .map(_paymentMap)
          .toList(),
      'accountMovements': (await isar.accountMovements.where().findAll())
          .map(_movementMap)
          .toList(),
      'expenses': (await isar.expenses.where().findAll())
          .map(_expenseMap)
          .toList(),
      'exchangeRates': (await isar.exchangeRates.where().findAll())
          .map(_exchangeRateMap)
          .toList(),
      'stockAdjustments': (await isar.stockAdjustments.where().findAll())
          .map(_stockAdjustmentMap)
          .toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(backup);
  }

  Future<Map<String, dynamic>> validate(String json) async {
    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('El respaldo debe ser un objeto JSON');
    }
    if (decoded['schemaVersion'] != schemaVersion) {
      throw FormatException('Versión de respaldo no compatible');
    }

    const collections = <String>[
      'appSettings',
      'products',
      'stockLots',
      'customers',
      'sales',
      'saleItems',
      'payments',
      'accountMovements',
      'expenses',
    ];
    for (final collection in collections) {
      if (decoded[collection] is! List) {
        throw FormatException('Falta la colección $collection');
      }
    }

    await _validateReferences(decoded);
    return decoded;
  }

  Future<void> restore(String json) async {
    final backup = await validate(json);

    final directory = await getApplicationSupportDirectory();
    final backupDirectory = Directory('${directory.path}/backups');
    await backupDirectory.create(recursive: true);
    final safetyFile = File(
      '${backupDirectory.path}/pre_restore_${DateTime.now().microsecondsSinceEpoch}.json',
    );
    await safetyFile.writeAsString(await exportJson());

    await isar.writeTxn(() async {
      await isar.appSettings.clear();
      await isar.products.clear();
      await isar.stockLots.clear();
      await isar.customers.clear();
      await isar.sales.clear();
      await isar.saleItems.clear();
      await isar.payments.clear();
      await isar.accountMovements.clear();
      await isar.expenses.clear();
      await isar.exchangeRates.clear();
      await isar.stockAdjustments.clear();

      await isar.appSettings.putAll(
        (backup['appSettings'] as List).map(_settingFromMap).toList(),
      );
      await isar.products.putAll(
        (backup['products'] as List).map(_productFromMap).toList(),
      );
      await isar.stockLots.putAll(
        (backup['stockLots'] as List).map(_lotFromMap).toList(),
      );
      await isar.customers.putAll(
        (backup['customers'] as List).map(_customerFromMap).toList(),
      );
      await isar.sales.putAll(
        (backup['sales'] as List).map(_saleFromMap).toList(),
      );
      await isar.saleItems.putAll(
        (backup['saleItems'] as List).map(_saleItemFromMap).toList(),
      );
      await isar.payments.putAll(
        (backup['payments'] as List).map(_paymentFromMap).toList(),
      );
      await isar.accountMovements.putAll(
        (backup['accountMovements'] as List).map(_movementFromMap).toList(),
      );
      await isar.expenses.putAll(
        (backup['expenses'] as List).map(_expenseFromMap).toList(),
      );
      if (backup['exchangeRates'] is List) {
        await isar.exchangeRates.putAll(
          (backup['exchangeRates'] as List).map(_exchangeRateFromMap).toList(),
        );
      }
      if (backup['stockAdjustments'] is List) {
        await isar.stockAdjustments.putAll(
          (backup['stockAdjustments'] as List)
              .map(_stockAdjustmentFromMap)
              .toList(),
        );
      }
    });
  }

  Future<void> _validateReferences(Map<String, dynamic> backup) async {
    final productIds = (backup['products'] as List)
        .map((item) => item['id'] as int)
        .toSet();
    final customerIds = (backup['customers'] as List)
        .map((item) => item['id'] as int)
        .toSet();
    final saleIds = (backup['sales'] as List)
        .map((item) => item['id'] as int)
        .toSet();

    for (final item in backup['stockLots'] as List) {
      if (!productIds.contains(item['productId'])) {
        throw FormatException('StockLot apunta a producto inexistente');
      }
    }
    for (final item in backup['saleItems'] as List) {
      if (!saleIds.contains(item['saleId']) ||
          !productIds.contains(item['productId'])) {
        throw FormatException('SaleItem contiene una referencia inexistente');
      }
    }
    for (final item in backup['payments'] as List) {
      if (!customerIds.contains(item['customerId']) ||
          (item['saleId'] != null && !saleIds.contains(item['saleId']))) {
        throw FormatException('Payment contiene una referencia inexistente');
      }
    }
  }

  Map<String, dynamic> _settingMap(AppSetting item) => {
    'id': item.id,
    'key': item.key,
    'value': item.value,
    'updatedAt': item.updatedAt.toIso8601String(),
  };

  Map<String, dynamic> _productMap(Product item) => {
    'id': item.id,
    'name': item.name,
    'sku': item.sku,
    'measureUnit': item.measureUnit,
    'costAmountMinor': item.costAmountMinor,
    'salePriceMinor': item.salePriceMinor,
    'stockMinor': item.stockMinor,
    'active': item.active,
    'createdAt': item.createdAt.toIso8601String(),
    'updatedAt': item.updatedAt.toIso8601String(),
  };

  Map<String, dynamic> _lotMap(StockLot item) => {
    'id': item.id,
    'productId': item.productId,
    'receivedAt': item.receivedAt.toIso8601String(),
    'initialQuantityMinor': item.initialQuantityMinor,
    'remainingQuantityMinor': item.remainingQuantityMinor,
    'costAmountMinor': item.costAmountMinor,
    'currencyCode': item.currencyCode,
    'active': item.active,
  };

  Map<String, dynamic> _customerMap(Customer item) => {
    'id': item.id,
    'name': item.name,
    'nickname': item.nickname,
    'phone': item.phone,
    'address': item.address,
    'creditLimitMinor': item.creditLimitMinor,
    'active': item.active,
    'createdAt': item.createdAt.toIso8601String(),
    'updatedAt': item.updatedAt.toIso8601String(),
  };

  Map<String, dynamic> _saleMap(Sale item) => {
    'id': item.id,
    'number': item.number,
    'createdAt': item.createdAt.toIso8601String(),
    'customerId': item.customerId,
    'status': item.status,
    'currencyCode': item.currencyCode,
    'subtotalMinor': item.subtotalMinor,
    'discountMinor': item.discountMinor,
    'totalMinor': item.totalMinor,
    'paidMinor': item.paidMinor,
    'paymentStatus': item.paymentStatus,
    'exchangeRateId': item.exchangeRateId,
    'notes': item.notes,
    'cancelledAt': item.cancelledAt?.toIso8601String(),
  };

  Map<String, dynamic> _saleItemMap(SaleItem item) => {
    'id': item.id,
    'saleId': item.saleId,
    'productId': item.productId,
    'productNameSnapshot': item.productNameSnapshot,
    'measureUnit': item.measureUnit,
    'quantityMinor': item.quantityMinor,
    'unitPriceMinor': item.unitPriceMinor,
    'subtotalMinor': item.subtotalMinor,
    'costAmountMinor': item.costAmountMinor,
    'lotId': item.lotId,
  };

  Map<String, dynamic> _paymentMap(Payment item) => {
    'id': item.id,
    'createdAt': item.createdAt.toIso8601String(),
    'customerId': item.customerId,
    'saleId': item.saleId,
    'amountMinor': item.amountMinor,
    'currencyCode': item.currencyCode,
    'methodCode': item.methodCode,
    'exchangeRateId': item.exchangeRateId,
    'note': item.note,
  };

  Map<String, dynamic> _movementMap(AccountMovement item) => {
    'id': item.id,
    'customerId': item.customerId,
    'saleId': item.saleId,
    'paymentId': item.paymentId,
    'createdAt': item.createdAt.toIso8601String(),
    'kind': item.kind,
    'amountMinor': item.amountMinor,
    'currencyCode': item.currencyCode,
    'balanceAfterMinor': item.balanceAfterMinor,
    'description': item.description,
  };

  Map<String, dynamic> _exchangeRateMap(ExchangeRate item) => {
    'id': item.id,
    'cupPerUsdMinor': item.cupPerUsdMinor,
    'effectiveAt': item.effectiveAt.toIso8601String(),
    'source': item.source,
    'createdAt': item.createdAt.toIso8601String(),
    'active': item.active,
  };

  Map<String, dynamic> _stockAdjustmentMap(StockAdjustment item) => {
    'id': item.id,
    'productId': item.productId,
    'lotId': item.lotId,
    'createdAt': item.createdAt.toIso8601String(),
    'quantityMinor': item.quantityMinor,
    'kind': item.kind,
    'reason': item.reason,
    'note': item.note,
  };

  Map<String, dynamic> _expenseMap(Expense item) => {
    'id': item.id,
    'createdAt': item.createdAt.toIso8601String(),
    'category': item.category,
    'concept': item.concept,
    'amountMinor': item.amountMinor,
    'currencyCode': item.currencyCode,
    'notes': item.notes,
  };

  ExchangeRate _exchangeRateFromMap(dynamic value) {
    final map = value as Map;
    return ExchangeRate()
      ..id = map['id'] as int
      ..cupPerUsdMinor = map['cupPerUsdMinor'] as int
      ..effectiveAt = DateTime.parse(map['effectiveAt'] as String)
      ..source = map['source'] as String
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..active = map['active'] as bool;
  }

  StockAdjustment _stockAdjustmentFromMap(dynamic value) {
    final map = value as Map;
    return StockAdjustment()
      ..id = map['id'] as int
      ..productId = map['productId'] as int
      ..lotId = map['lotId'] as int?
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..quantityMinor = map['quantityMinor'] as int
      ..kind = map['kind'] as int
      ..reason = map['reason'] as String
      ..note = map['note'] as String?;
  }

  AppSetting _settingFromMap(dynamic value) {
    final map = value as Map;
    return AppSetting()
      ..id = map['id'] as int
      ..key = map['key'] as String
      ..value = map['value'] as String
      ..updatedAt = DateTime.parse(map['updatedAt'] as String);
  }

  Product _productFromMap(dynamic value) {
    final map = value as Map;
    return Product()
      ..id = map['id'] as int
      ..name = map['name'] as String
      ..sku = map['sku'] as String?
      ..measureUnit = map['measureUnit'] as int
      ..costAmountMinor = map['costAmountMinor'] as int
      ..salePriceMinor = map['salePriceMinor'] as int
      ..stockMinor = map['stockMinor'] as int
      ..active = map['active'] as bool
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..updatedAt = DateTime.parse(map['updatedAt'] as String);
  }

  StockLot _lotFromMap(dynamic value) {
    final map = value as Map;
    return StockLot()
      ..id = map['id'] as int
      ..productId = map['productId'] as int
      ..receivedAt = DateTime.parse(map['receivedAt'] as String)
      ..initialQuantityMinor = map['initialQuantityMinor'] as int
      ..remainingQuantityMinor = map['remainingQuantityMinor'] as int
      ..costAmountMinor = map['costAmountMinor'] as int
      ..currencyCode = map['currencyCode'] as int
      ..active = map['active'] as bool;
  }

  Customer _customerFromMap(dynamic value) {
    final map = value as Map;
    return Customer()
      ..id = map['id'] as int
      ..name = map['name'] as String
      ..nickname = map['nickname'] as String?
      ..phone = map['phone'] as String?
      ..address = map['address'] as String?
      ..creditLimitMinor = map['creditLimitMinor'] as int?
      ..active = map['active'] as bool
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..updatedAt = DateTime.parse(map['updatedAt'] as String);
  }

  Sale _saleFromMap(dynamic value) {
    final map = value as Map;
    return Sale()
      ..id = map['id'] as int
      ..number = map['number'] as String
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..customerId = map['customerId'] as int?
      ..status = map['status'] as int
      ..currencyCode = map['currencyCode'] as int
      ..subtotalMinor = map['subtotalMinor'] as int
      ..discountMinor = map['discountMinor'] as int
      ..totalMinor = map['totalMinor'] as int
      ..paidMinor = map['paidMinor'] as int
      ..paymentStatus = map['paymentStatus'] as int
      ..exchangeRateId = map['exchangeRateId'] as int?
      ..notes = map['notes'] as String?
      ..cancelledAt = map['cancelledAt'] == null
          ? null
          : DateTime.parse(map['cancelledAt'] as String);
  }

  SaleItem _saleItemFromMap(dynamic value) {
    final map = value as Map;
    return SaleItem()
      ..id = map['id'] as int
      ..saleId = map['saleId'] as int
      ..productId = map['productId'] as int
      ..productNameSnapshot = map['productNameSnapshot'] as String
      ..measureUnit = map['measureUnit'] as int?
      ..quantityMinor = map['quantityMinor'] as int
      ..unitPriceMinor = map['unitPriceMinor'] as int
      ..subtotalMinor = map['subtotalMinor'] as int
      ..costAmountMinor = map['costAmountMinor'] as int
      ..lotId = map['lotId'] as int?;
  }

  Payment _paymentFromMap(dynamic value) {
    final map = value as Map;
    return Payment()
      ..id = map['id'] as int
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..customerId = map['customerId'] as int
      ..saleId = map['saleId'] as int?
      ..amountMinor = map['amountMinor'] as int
      ..currencyCode = map['currencyCode'] as int
      ..methodCode = map['methodCode'] as int
      ..exchangeRateId = map['exchangeRateId'] as int?
      ..note = map['note'] as String?;
  }

  AccountMovement _movementFromMap(dynamic value) {
    final map = value as Map;
    return AccountMovement()
      ..id = map['id'] as int
      ..customerId = map['customerId'] as int
      ..saleId = map['saleId'] as int?
      ..paymentId = map['paymentId'] as int?
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..kind = map['kind'] as int
      ..amountMinor = map['amountMinor'] as int
      ..currencyCode = map['currencyCode'] as int
      ..balanceAfterMinor = map['balanceAfterMinor'] as int
      ..description = map['description'] as String;
  }

  Expense _expenseFromMap(dynamic value) {
    final map = value as Map;
    return Expense()
      ..id = map['id'] as int
      ..createdAt = DateTime.parse(map['createdAt'] as String)
      ..category = map['category'] as String
      ..concept = map['concept'] as String
      ..amountMinor = map['amountMinor'] as int
      ..currencyCode = map['currencyCode'] as int
      ..notes = map['notes'] as String?;
  }
}
