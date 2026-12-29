import 'package:isar_community/isar.dart';

part 'account_movement.g.dart';

@collection
class AccountMovement {
  Id id = Isar.autoIncrement;

  @Index()
  late int customerId;

  int? saleId;
  int? paymentId;
  late DateTime createdAt;
  late int kind;
  late int amountMinor;
  late int currencyCode;
  late int balanceAfterMinor;
  late String description;
}
