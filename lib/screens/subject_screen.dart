import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/theme/app_theme.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../providers/subject_provider.dart';
import '../providers/progress_provider.dart';

class SubjectScreen extends ConsumerStatefulWidget {
  const SubjectScreen({super.key});

  @override
  ConsumerState<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends ConsumerState<SubjectScreen> {
  final List<Color> _colors = [
    AppTheme.primary, AppTheme.violet, AppTheme.cyan, AppTheme.emerald,
    AppTheme.amber, AppTheme.rose, Colors.teal, Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final topics = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Subjects', style: Theme.of(context).textTheme.headlineMedium),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: subjects.isEmpty 
        ? const Center(child: Text('No subjects added yet.'))
        : ListView.builder(
            padding: const EdgeInsets.all(20).copyWith(bottom: 100),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subject = subjects[index];
              final subjectTopics = topics.where((t) => t.subjectId == subject.id).toList();
              return _buildSubjectCard(subject, subjectTopics);
            },
          ),
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.heroGradient,
          shape: BoxShape.circle,
        ),
        child: FloatingActionButton(
          onPressed: () => _showAddSubjectSheet(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white, size: 32),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(Subject subject, List<Topic> topics) {
    final color = _colors[subject.colorIndex % _colors.length];
    final completed = topics.where((t) => t.status == 'completed').length;
    final total = topics.length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadows,
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 8, color: color),
              Expanded(
                child: ExpansionTile(
                  title: Text(
                    subject.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      _AnimatedProgressBar(progress: progress, color: color),
                      const SizedBox(height: 8),
                      Text(
                        '\${(progress * 100).toInt()}% · \$completed/\$total topics',
                        style: AppTheme.numberStyle.copyWith(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      height: 1,
                      color: Colors.grey.withOpacity(0.2), // Used for dashed effect traditionally, but solid works for now
                    ),
                    ...topics.map((t) => _buildTopicRow(t)).toList(),
                    TextButton.icon(
                      onPressed: () => _showAddTopicSheet(context, subject),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Topic'),
                      style: TextButton.styleFrom(foregroundColor: color),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopicRow(Topic topic) {
    Color statusColor;
    String statusLabel;
    switch (topic.status) {
      case 'completed':
        statusColor = AppTheme.emerald;
        statusLabel = 'Done';
        break;
      case 'in_progress':
        statusColor = AppTheme.amber;
        statusLabel = 'Doing';
        break;
      default:
        statusColor = AppTheme.rose;
        statusLabel = 'Pending';
    }

    return ListTile(
      leading: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
      ),
      title: Text(topic.name, style: Theme.of(context).textTheme.titleMedium),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '\${topic.estimatedHours}h',
              style: AppTheme.numberStyle.copyWith(fontSize: 12, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabel,
              style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSubjectSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddSubjectSheet(),
    );
  }

  void _showAddTopicSheet(BuildContext context, Subject subject) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddTopicSheet(subject: subject),
    );
  }
}

class _AnimatedProgressBar extends StatelessWidget {
  final double progress;
  final Color color;

  const _AnimatedProgressBar({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        );
      },
    );
  }
}

class _AddSubjectSheet extends ConsumerStatefulWidget {
  const _AddSubjectSheet();

  @override
  ConsumerState<_AddSubjectSheet> createState() => _AddSubjectSheetState();
}

class _AddSubjectSheetState extends ConsumerState<_AddSubjectSheet> {
  final List<Color> _colors = [
    AppTheme.primary, AppTheme.violet, AppTheme.cyan, AppTheme.emerald,
    AppTheme.amber, AppTheme.rose, Colors.teal, Colors.indigo,
  ];
  int _selectedIndex = 0;
  String _subjectName = '';

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final selectedColor = _colors[_selectedIndex];

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add Subject', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border(left: BorderSide(color: selectedColor, width: 8)),
              boxShadow: AppTheme.softShadows,
            ),
            child: Row(
              children: [
                Icon(Icons.book, color: selectedColor),
                const SizedBox(width: 16),
                Text(_subjectName.isEmpty ? 'Subject Name' : _subjectName, 
                  style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          TextField(
            decoration: InputDecoration(
              labelText: 'Subject Name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onChanged: (val) => setState(() => _subjectName = val),
          ),
          
          const SizedBox(height: 24),
          Text('Color Label', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: List.generate(_colors.length, (index) {
              final c = _colors[index];
              final isSelected = index == _selectedIndex;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: isSelected ? Border.all(color: Colors.white, width: 3) : null,
                    boxShadow: isSelected ? [BoxShadow(color: c.withOpacity(0.5), blurRadius: 8)] : null,
                  ),
                  child: isSelected ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                ),
              );
            }),
          ),
          
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.heroGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  if (_subjectName.trim().isNotEmpty) {
                    final newSub = Subject(
                      id: const Uuid().v4(),
                      name: _subjectName.trim(),
                      createdAt: DateTime.now(),
                      colorIndex: _selectedIndex,
                    );
                    ref.read(subjectProvider.notifier).addSubject(newSub);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Create Subject', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTopicSheet extends ConsumerStatefulWidget {
  final Subject subject;
  const _AddTopicSheet({required this.subject});

  @override
  ConsumerState<_AddTopicSheet> createState() => _AddTopicSheetState();
}

class _AddTopicSheetState extends ConsumerState<_AddTopicSheet> {
  String _topicName = '';
  double _hours = 1.0;
  String _status = 'not_started';

  final List<Map<String, dynamic>> _statuses = [
    {'id': 'not_started', 'label': 'Pending', 'color': AppTheme.rose},
    {'id': 'in_progress', 'label': 'Doing', 'color': AppTheme.amber},
    {'id': 'completed', 'label': 'Done', 'color': AppTheme.emerald},
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add Topic to \${widget.subject.name}', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          
          TextField(
            decoration: InputDecoration(
              labelText: 'Topic Name',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onChanged: (val) => setState(() => _topicName = val),
          ),
          
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estimated Hours', style: Theme.of(context).textTheme.titleMedium),
              Text('\${_hours.toStringAsFixed(1)}h', style: AppTheme.numberStyle.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: _hours,
            min: 0.5,
            max: 20.0,
            divisions: 39,
            activeColor: AppTheme.primary,
            onChanged: (val) => setState(() => _hours = val),
          ),

          const SizedBox(height: 16),
          Text('Status', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: _statuses.map((s) {
              final isSelected = _status == s['id'];
              final color = s['color'] as Color;
              return GestureDetector(
                onTap: () => setState(() => _status = s['id'] as String),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? color : color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    s['label'] as String,
                    style: TextStyle(
                      color: isSelected ? Colors.white : color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppTheme.heroGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  if (_topicName.trim().isNotEmpty) {
                    final newTopic = Topic(
                      id: const Uuid().v4(),
                      subjectId: widget.subject.id,
                      name: _topicName.trim(),
                      estimatedHours: _hours,
                      status: _status,
                      createdAt: DateTime.now(),
                    );
                    ref.read(progressProvider.notifier).addTopic(newTopic);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add Topic', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
