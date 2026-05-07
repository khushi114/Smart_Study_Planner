import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/topic.dart';
import '../services/hive_service.dart';

final progressProvider = StateNotifierProvider<ProgressNotifier, List<Topic>>((ref) {
  return ProgressNotifier();
});

class ProgressNotifier extends StateNotifier<List<Topic>> {
  ProgressNotifier() : super([]) {
    loadAllTopics();
  }

  void loadAllTopics() {
    state = HiveService.getTopics();
  }

  void addTopic(Topic topic) {
    HiveService.addTopic(topic);
    loadAllTopics();
  }

  void updateStatus(String topicId, String status) {
    final topic = state.firstWhere((t) => t.id == topicId);
    final updated = Topic(
      id: topic.id,
      subjectId: topic.subjectId,
      name: topic.name,
      estimatedHours: topic.estimatedHours,
      status: status,
      createdAt: topic.createdAt,
    );
    HiveService.updateTopic(updated);
    loadAllTopics();
  }

  int get totalTopics => state.length;
  int get completedTopics => state.where((t) => t.status == 'completed').length;
  int get pendingTopics => state.where((t) => t.status != 'completed').length;

  double getSubjectProgress(String subjectId) {
    final topics = state.where((t) => t.subjectId == subjectId).toList();
    if (topics.isEmpty) return 0.0;
    final completed = topics.where((t) => t.status == 'completed').length;
    return completed / topics.length;
  }

  List<String> getPrioritySubjects() {
    final Map<String, double> subjectProgress = {};
    for (var topic in state) {
      if (!subjectProgress.containsKey(topic.subjectId)) {
        subjectProgress[topic.subjectId] = getSubjectProgress(topic.subjectId);
      }
    }
    
    final sorted = subjectProgress.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
      
    return sorted.map((e) => e.key).toList();
  }
}
