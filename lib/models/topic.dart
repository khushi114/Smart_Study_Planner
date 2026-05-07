import 'package:hive/hive.dart';

part 'topic.g.dart';

@HiveType(typeId: 1)
class Topic extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String subjectId;

  @HiveField(2)
  final String name;

  @HiveField(3)
  final double estimatedHours;

  @HiveField(4)
  final String status;

  @HiveField(5)
  final DateTime createdAt;

  Topic({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.estimatedHours,
    this.status = 'not_started',
    required this.createdAt,
  });
}
