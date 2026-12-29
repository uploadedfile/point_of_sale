import 'package:isar_community/isar.dart';

part 'expense.g.dart';

@collection
class Expense {
  Id id = Isar.autoIncrement;

  late DateTime createdAt;
  late String category;
  late String concept;
  late int amountMinor;
  late int currencyCode;
  String? notes;
}
