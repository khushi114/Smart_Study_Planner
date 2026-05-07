import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subject.dart';
import '../services/hive_service.dart';
import 'progress_provider.dart';

final subjectProvider = StateNotifierProvider<SubjectNotifier, List<Subject>>((ref) {
  return SubjectNotifier(ref);
});

class SubjectNotifier extends StateNotifier<List<Subject>> {
  final Ref ref;
  SubjectNotifier(this.ref) : super([]) {
    loadSubjects();
  }

  void loadSubjects() {
    state = HiveService.getSubjects();
  }

  void addSubject(Subject subject) {
    HiveService.addSubject(subject);
    loadSubjects();
  }

  void deleteSubject(String id) {
    HiveService.deleteSubject(id);
    loadSubjects();
  }

  double getCompletionPercentage(String subjectId) {
    final topics = ref.read(progressProvider).where((t) => t.subjectId == subjectId).toList();
    if (topics.isEmpty) return 0.0;
    final completed = topics.where((t) => t.status == 'completed').length;
    return completed / topics.length;
  }
}
