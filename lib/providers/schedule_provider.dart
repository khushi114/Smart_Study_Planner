import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/study_session.dart';
import '../services/hive_service.dart';

final scheduleProvider = StateNotifierProvider<ScheduleNotifier, List<StudySession>>((ref) {
  return ScheduleNotifier();
});

class ScheduleNotifier extends StateNotifier<List<StudySession>> {
  ScheduleNotifier() : super([]) {
    loadSessions();
  }

  void loadSessions() {
    state = HiveService.getSessions();
  }

  bool addSession(StudySession session) {
    if (session.subjectId.isEmpty || session.topicId.isEmpty || session.durationMinutes <= 0) {
      return false; // Validation failed
    }
    HiveService.addSession(session);
    loadSessions();
    return true;
  }

  void markComplete(String sessionId, bool isCompleted) {
    final session = state.firstWhere((s) => s.id == sessionId);
    final updated = StudySession(
      id: session.id,
      subjectId: session.subjectId,
      topicId: session.topicId,
      scheduledDate: session.scheduledDate,
      durationMinutes: session.durationMinutes,
      isCompleted: isCompleted,
      createdAt: session.createdAt,
    );
    HiveService.updateSession(updated);
    loadSessions();
  }

  void deleteSession(String id) {
    HiveService.deleteSession(id);
    loadSessions();
  }

  List<StudySession> getTodaysSessions() {
    final now = DateTime.now();
    return state.where((s) => 
      s.scheduledDate.year == now.year &&
      s.scheduledDate.month == now.month &&
      s.scheduledDate.day == now.day
    ).toList();
  }
}
