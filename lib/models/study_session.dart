import 'package:hive/hive.dart';

part 'study_session.g.dart';

@HiveType(typeId: 2)
class StudySession extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String subjectId;

  @HiveField(2)
  final String topicId;

  @HiveField(3)
  final DateTime scheduledDate;

  @HiveField(4)
  final int durationMinutes;

  @HiveField(5)
  final bool isCompleted;

  @HiveField(6)
  final DateTime createdAt;

  StudySession({
    required this.id,
    required this.subjectId,
    required this.topicId,
    required this.scheduledDate,
    required this.durationMinutes,
    this.isCompleted = false,
    required this.createdAt,
  });
}
