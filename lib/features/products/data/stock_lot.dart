import 'package:isar_community/isar.dart';

part 'stock_lot.g.dart';

@collection
class StockLot {
  Id id = Isar.autoIncrement;

  @Index()
  late int productId;

  late DateTime receivedAt;
  late int initialQuantityMinor;
  late int remainingQuantityMinor;
  late int costAmountMinor;
  late int currencyCode;
  late bool active;
}
