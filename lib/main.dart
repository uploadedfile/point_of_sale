import 'package:flutter/material.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'app/app.dart';
import 'app/theme.dart';
import 'core/database.dart';
import 'features/expenses/data/expense.dart';
import 'features/products/data/stock_adjustment.dart';
import 'features/settings/data/exchange_rate.dart';
import 'features/customers/data/account_movement.dart';
import 'features/customers/data/customer.dart';
import 'features/payments/data/payment.dart';
import 'features/products/data/product.dart';
import 'features/products/data/stock_lot.dart';
import 'features/sales/data/sale.dart';
import 'features/sales/data/sale_item.dart';
import 'features/settings/data/app_setting.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final directory = await getApplicationSupportDirectory();
  appIsar = await Isar.open([
    AppSettingSchema,
    ProductSchema,
    StockLotSchema,
    CustomerSchema,
    SaleSchema,
    SaleItemSchema,
    PaymentSchema,
    AccountMovementSchema,
    ExpenseSchema,
    ExchangeRateSchema,
    StockAdjustmentSchema,
  ], directory: directory.path);

  await appIsar.writeTxn(() async {
    final existing = await appIsar.appSettings
        .filter()
        .keyEqualTo('schemaVersion')
        .findFirst();
    if (existing == null) {
      await appIsar.appSettings.put(
        AppSetting()
          ..key = 'schemaVersion'
          ..value = '2'
          ..updatedAt = DateTime.now(),
      );
    } else {
      existing
        ..value = '2'
        ..updatedAt = DateTime.now();
      await appIsar.appSettings.put(existing);
    }
  });

  final savedTheme = await appIsar.appSettings
      .filter()
      .keyEqualTo('themeMode')
      .findFirst();
  themeModeNotifier.value = switch (savedTheme?.value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  runApp(const PointOfSaleApp());
}
