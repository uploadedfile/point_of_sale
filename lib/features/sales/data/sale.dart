import 'package:isar_community/isar.dart';

part 'sale.g.dart';

@collection
class Sale {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: false)
  late String number;

  late DateTime createdAt;
  int? customerId;
  late int status;
  late int currencyCode;
  late int subtotalMinor;
  late int discountMinor;
  late int totalMinor;
  late int paidMinor;
  late int paymentStatus;
  int? exchangeRateId;
  String? notes;
  DateTime? cancelledAt;
}
