import 'package:hive/hive.dart';

part 'batch.g.dart';

@HiveType(typeId: 0)
class Batch extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String className;

  @HiveField(3)
  String? subject;

  @HiveField(4)
  String timeSchedule;

  @HiveField(5)
  DateTime createdAt;

  Batch({
    required this.id,
    required this.name,
    required this.className,
    this.subject,
    required this.timeSchedule,
    required this.createdAt,
  });
}
