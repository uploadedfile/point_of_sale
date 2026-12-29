import 'package:isar_community/isar.dart';

part 'payment.g.dart';

@collection
class Payment {
  Id id = Isar.autoIncrement;

  late DateTime createdAt;
  late int customerId;
  int? saleId;
  late int amountMinor;
  late int currencyCode;
  late int methodCode;
  int? exchangeRateId;
  String? note;
}
