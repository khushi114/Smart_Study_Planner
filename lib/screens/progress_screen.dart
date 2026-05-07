import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../providers/subject_provider.dart';
import '../providers/progress_provider.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  final List<Color> _colors = [
    AppTheme.primary, AppTheme.violet, AppTheme.cyan, AppTheme.emerald,
    AppTheme.amber, AppTheme.rose, Colors.teal, Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final progressNotifier = ref.watch(progressProvider.notifier);
    final topics = ref.watch(progressProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            _buildHeader(progressNotifier.totalTopics, progressNotifier.completedTopics, progressNotifier.pendingTopics),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildSuggestionsCard(subjects, topics),
                  const SizedBox(height: 24),
                  ...subjects.map((sub) {
                    final subTopics = topics.where((t) => t.subjectId == sub.id).toList();
                    final color = _colors[sub.colorIndex % _colors.length];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _buildSubjectProgressCard(sub, subTopics, color),
                    );
                  }),
                  if (subjects.isEmpty)
                    const Center(child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text('No subjects to show progress for.'),
                    ))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(int total, int completed, int pending) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Overall Progress',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatPill(total.toString(), 'Total Topics'),
              _buildStatPill(completed.toString(), 'Completed'),
              _buildStatPill(pending.toString(), 'Pending'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTheme.numberStyle.copyWith(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestionsCard(List<Subject> subjects, List<Topic> allTopics) {
    final progressNotifier = ref.watch(progressProvider.notifier);
    final priorityIds = progressNotifier.getPrioritySubjects();
    
    // Find the first subject that has not_started topics
    Subject? lowestSub;
    List<Topic> suggestedTopics = [];
    
    for (var id in priorityIds) {
      final subTopics = allTopics.where((t) => t.subjectId == id && t.status == 'not_started').toList();
      if (subTopics.isNotEmpty) {
        lowestSub = subjects.firstWhere((s) => s.id == id);
        suggestedTopics = subTopics.take(3).toList();
        break;
      }
    }

    if (suggestedTopics.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.heroGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb, color: Colors.amber, size: 28),
              const SizedBox(width: 12),
              Text(
                'Jump back in',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Recommended topics for \${lowestSub!.name}',
            style: TextStyle(color: Colors.white.withOpacity(0.8)),
          ),
          const SizedBox(height: 16),
          ...suggestedTopics.map((t) => GestureDetector(
            onTap: () {
              ref.read(progressProvider.notifier).updateStatus(t.id, 'in_progress');
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Started \${t.name}')));
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(t.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const Icon(Icons.play_circle_fill, color: Colors.white),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildSubjectProgressCard(Subject subject, List<Topic> topics, Color color) {
    final completed = topics.where((t) => t.status == 'completed').length;
    final total = topics.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Row(
            children: [
              SizedBox(
                width: 52,
                height: 52,
                child: ShaderMask(
                  shaderCallback: (rect) {
                    return LinearGradient(
                      colors: [color, color.withOpacity(0.5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ).createShader(rect);
                  },
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return CircularProgressIndicator(
                        value: value,
                        strokeWidth: 6,
                        backgroundColor: Colors.grey.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white), // Colored by ShaderMask
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$completed of \$total complete',
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          children: topics.map((t) => _buildExpandedTopicRow(t)).toList(),
        ),
      ),
    );
  }

  Widget _buildExpandedTopicRow(Topic topic) {
    Color bg;
    Color fg;
    String value;
    switch (topic.status) {
      case 'completed':
        bg = AppTheme.emerald.withOpacity(0.1);
        fg = AppTheme.emerald;
        value = 'completed';
        break;
      case 'in_progress':
        bg = AppTheme.amber.withOpacity(0.1);
        fg = AppTheme.amber;
        value = 'in_progress';
        break;
      default:
        bg = AppTheme.rose.withOpacity(0.1);
        fg = AppTheme.rose;
        value = 'not_started';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(topic.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('\${topic.estimatedHours}h', style: AppTheme.numberStyle.copyWith(fontSize: 12, color: Colors.grey)),
                ),
              ],
            ),
          ),
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                icon: Icon(Icons.arrow_drop_down, color: fg),
                style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 12),
                dropdownColor: Theme.of(context).cardColor,
                items: [
                  DropdownMenuItem(value: 'not_started', child: Text('Pending', style: TextStyle(color: AppTheme.rose))),
                  DropdownMenuItem(value: 'in_progress', child: Text('Doing', style: TextStyle(color: AppTheme.amber))),
                  DropdownMenuItem(value: 'completed', child: Text('Done', style: TextStyle(color: AppTheme.emerald))),
                ],
                onChanged: (newVal) {
                  if (newVal != null) {
                    ref.read(progressProvider.notifier).updateStatus(topic.id, newVal);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
