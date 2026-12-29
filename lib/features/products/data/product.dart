import 'package:isar_community/isar.dart';

part 'product.g.dart';

@collection
class Product {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String name;

  String? sku;
  late int measureUnit;
  late int costAmountMinor;
  late int salePriceMinor;
  late int stockMinor;
  late bool active;
  late DateTime createdAt;
  late DateTime updatedAt;
}
