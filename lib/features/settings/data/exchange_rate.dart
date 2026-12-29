import 'package:isar_community/isar.dart';

part 'exchange_rate.g.dart';

@collection
class ExchangeRate {
  Id id = Isar.autoIncrement;

  late int cupPerUsdMinor;
  late DateTime effectiveAt;
  late String source;
  late DateTime createdAt;
  late bool active;
}
