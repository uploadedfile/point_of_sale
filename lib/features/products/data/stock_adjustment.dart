import 'package:isar_community/isar.dart';

part 'stock_adjustment.g.dart';

@collection
class StockAdjustment {
  Id id = Isar.autoIncrement;

  late int productId;
  int? lotId;
  late DateTime createdAt;
  late int quantityMinor;
  late int kind;
  late String reason;
  String? note;
}
