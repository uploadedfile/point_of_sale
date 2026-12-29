import 'package:isar_community/isar.dart';

part 'customer.g.dart';

@collection
class Customer {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String name;

  String? nickname;
  String? phone;
  String? address;
  int? creditLimitMinor;
  late bool active;
  late DateTime createdAt;
  late DateTime updatedAt;
}
