import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/topic.dart';
import 'progress_provider.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final filterSubjectProvider = StateProvider<String?>((ref) => null);
final filterStatusProvider = StateProvider<String?>((ref) => null);

final searchNotifierProvider = Provider<List<Topic>>((ref) {
  final topics = ref.watch(progressProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final subjectFilter = ref.watch(filterSubjectProvider);
  final statusFilter = ref.watch(filterStatusProvider);

  return topics.where((topic) {
    final matchesQuery = query.isEmpty || topic.name.toLowerCase().contains(query);
    final matchesSubject = subjectFilter == null || topic.subjectId == subjectFilter;
    final matchesStatus = statusFilter == null || topic.status == statusFilter;
    return matchesQuery && matchesSubject && matchesStatus;
  }).toList();
});
