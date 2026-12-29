import 'package:isar_community/isar.dart';

import 'exchange_rate.dart';

class ExchangeRateRepository {
  ExchangeRateRepository(this.isar);

  final Isar isar;

  Future<ExchangeRate?> activeRate() async {
    final rates = await isar.exchangeRates
        .filter()
        .activeEqualTo(true)
        .findAll();
    if (rates.isEmpty) return null;
    rates.sort((a, b) => b.effectiveAt.compareTo(a.effectiveAt));
    return rates.first;
  }

  Future<Id> save(int cupPerUsdMinor, {String source = 'Manual'}) async {
    if (cupPerUsdMinor <= 0) {
      throw ArgumentError('La tasa debe ser mayor que cero');
    }

    return isar.writeTxn(() async {
      final existing = await isar.exchangeRates
          .filter()
          .activeEqualTo(true)
          .findAll();
      for (final rate in existing) {
        rate.active = false;
        await isar.exchangeRates.put(rate);
      }

      final now = DateTime.now();
      return isar.exchangeRates.put(
        ExchangeRate()
          ..cupPerUsdMinor = cupPerUsdMinor
          ..effectiveAt = now
          ..source = source
          ..createdAt = now
          ..active = true,
      );
    });
  }

  int convertUsdMinorToCupMinor(int usdMinor, int rateMinor) {
    return usdMinor * rateMinor ~/ 100;
  }
}
