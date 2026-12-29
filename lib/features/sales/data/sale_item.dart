import 'package:isar/isar.dart';

part 'sale_item.g.dart';

@collection
class SaleItem {
  Id id = Isar.autoIncrement;

  @Index()
  late int saleId;

  @Index()
  late int productId;

  late String productNameSnapshot;
  int? measureUnit;
  late int quantityMinor;
  late int unitPriceMinor;
  late int subtotalMinor;
  late int costAmountMinor;
  int? lotId;
}
