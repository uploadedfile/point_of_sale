import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

late Isar appIsar;

final isarProvider = Provider<Isar>((ref) => appIsar);
