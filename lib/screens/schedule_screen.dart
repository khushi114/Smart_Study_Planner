import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../core/theme/app_theme.dart';
import '../models/study_session.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../providers/schedule_provider.dart';
import '../providers/subject_provider.dart';
import '../providers/progress_provider.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  DateTime _selectedDate = DateTime.now();
  
  final List<Color> _colors = [
    AppTheme.primary, AppTheme.violet, AppTheme.cyan, AppTheme.emerald,
    AppTheme.amber, AppTheme.rose, Colors.teal, Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    final sessions = ref.watch(scheduleProvider);
    final subjects = ref.watch(subjectProvider);
    final topics = ref.watch(progressProvider);

    final selectedDateSessions = sessions.where((s) => 
      s.scheduledDate.year == _selectedDate.year &&
      s.scheduledDate.month == _selectedDate.month &&
      s.scheduledDate.day == _selectedDate.day
    ).toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));

    return Scaffold(
      appBar: AppBar(
        title: Text('Schedule', style: Theme.of(context).textTheme.headlineMedium),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildDateStrip(sessions),
          const SizedBox(height: 20),
          Expanded(
            child: selectedDateSessions.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20).copyWith(bottom: 100),
                  itemCount: selectedDateSessions.length,
                  itemBuilder: (context, index) {
                    final session = selectedDateSessions[index];
                    final subject = subjects.firstWhere(
                      (sub) => sub.id == session.subjectId, 
                      orElse: () => Subject(id: '', name: 'Unknown', createdAt: DateTime.now(), colorIndex: 0),
                    );
                    final topic = topics.firstWhere(
                      (t) => t.id == session.topicId,
                      orElse: () => Topic(id: '', subjectId: '', name: 'Unknown', estimatedHours: 0, createdAt: DateTime.now()),
                    );
                    final color = _colors[subject.colorIndex % _colors.length];
                    
                    return _buildTimelineItem(session, subject, topic, color);
                  },
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSessionSheet(context),
        backgroundColor: AppTheme.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Session', style: TextStyle(color: Colors.white)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDateStrip(List<StudySession> allSessions) {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
    
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 14, // Show 2 weeks
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final date = startOfWeek.add(Duration(days: index));
          final isSelected = date.year == _selectedDate.year &&
                             date.month == _selectedDate.month &&
                             date.day == _selectedDate.day;
          final isToday = date.year == today.year &&
                          date.month == today.month &&
                          date.day == today.day;
                          
          final hasSessions = allSessions.any((s) => 
            s.scheduledDate.year == date.year &&
            s.scheduledDate.month == date.month &&
            s.scheduledDate.day == date.day
          );

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 60,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : (isToday ? AppTheme.primary.withOpacity(0.1) : Colors.transparent),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : (isToday ? AppTheme.primary : Colors.grey.withOpacity(0.3)),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date),
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : (isToday ? AppTheme.primary : Colors.grey),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: AppTheme.numberStyle.copyWith(
                      color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (hasSessions)
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today, size: 80, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 20),
          Text(
            'No sessions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + to add a session',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(StudySession session, Subject subject, Topic topic, Color color) {
    final timeStr = DateFormat('HH:mm').format(session.scheduledDate);
    
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 60,
            child: Column(
              children: [
                Text(
                  timeStr,
                  style: AppTheme.numberStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    color: session.isCompleted ? Colors.grey : AppTheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Container(
                    width: 2,
                    color: session.isCompleted ? Colors.grey.withOpacity(0.3) : color.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: GestureDetector(
                onTap: () {
                  ref.read(scheduleProvider.notifier).markComplete(session.id, !session.isCompleted);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: session.isCompleted ? Colors.grey.withOpacity(0.05) : color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border(left: BorderSide(color: session.isCompleted ? Colors.grey : color, width: 4)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name, 
                              style: TextStyle(
                                color: session.isCompleted ? Colors.grey : color.withOpacity(0.8),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              )
                            ),
                            const SizedBox(height: 4),
                            Text(
                              topic.name, 
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                decoration: session.isCompleted ? TextDecoration.lineThrough : null,
                                color: session.isCompleted ? Colors.grey : null,
                              )
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: session.isCompleted ? Colors.grey.withOpacity(0.2) : color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.timer_outlined, size: 14, color: session.isCompleted ? Colors.grey : color),
                                  const SizedBox(width: 4),
                                  Text('\${session.durationMinutes} min', style: AppTheme.numberStyle.copyWith(color: session.isCompleted ? Colors.grey : color, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: session.isCompleted ? AppTheme.emerald : Colors.transparent,
                          border: Border.all(color: session.isCompleted ? AppTheme.emerald : Colors.grey),
                          shape: BoxShape.circle,
                        ),
                        child: session.isCompleted ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddSessionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _AddSessionSheet(),
    );
  }
}

class _AddSessionSheet extends ConsumerStatefulWidget {
  const _AddSessionSheet();

  @override
  ConsumerState<_AddSessionSheet> createState() => _AddSessionSheetState();
}

class _AddSessionSheetState extends ConsumerState<_AddSessionSheet> {
  String? _selectedSubjectId;
  String? _selectedTopicId;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  int _duration = 60;
  
  final _durations = [30, 45, 60, 90];
  final List<Color> _colors = [
    AppTheme.primary, AppTheme.violet, AppTheme.cyan, AppTheme.emerald,
    AppTheme.amber, AppTheme.rose, Colors.teal, Colors.indigo,
  ];

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final allTopics = ref.watch(progressProvider);
    final filteredTopics = _selectedSubjectId == null 
        ? <Topic>[] 
        : allTopics.where((t) => t.subjectId == _selectedSubjectId).toList();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New Session', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          
          Text('Subject', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          subjects.isEmpty 
              ? const Text('Please add a subject first.', style: TextStyle(color: Colors.grey))
              : SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: subjects.length,
                    itemBuilder: (context, index) {
                      final sub = subjects[index];
                      final isSelected = sub.id == _selectedSubjectId;
                      final c = _colors[sub.colorIndex % _colors.length];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSubjectId = sub.id;
                            _selectedTopicId = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: isSelected ? c : c.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: isSelected ? c : Colors.transparent),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            sub.name,
                            style: TextStyle(
                              color: isSelected ? Colors.white : c,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
          
          const SizedBox(height: 20),
          Text('Topic', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: _selectedTopicId,
                hint: const Text('Select Topic'),
                items: filteredTopics.map((t) {
                  return DropdownMenuItem(
                    value: t.id,
                    child: Text(t.name),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedTopicId = val),
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (d != null) setState(() => _date = d);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(DateFormat('EEEE, d MMM').format(_date)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Time', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: _time,
                        );
                        if (t != null) setState(() => _time = t);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(_time.format(context)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          Text('Duration', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              ..._durations.map((d) {
                final isSelected = d == _duration;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _duration = d),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? AppTheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? AppTheme.primary : Colors.grey.withOpacity(0.3),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '\${d}m',
                        style: AppTheme.numberStyle.copyWith(
                          color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }),
              // Custom duration could be added here, but leaving as segments for now
            ],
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
                  if (_selectedSubjectId == null || _selectedTopicId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select a subject and topic')),
                    );
                    return;
                  }

                  final scheduledDateTime = DateTime(
                    _date.year, _date.month, _date.day,
                    _time.hour, _time.minute,
                  );

                  if (scheduledDateTime.isBefore(DateTime.now())) {
                    showDialog(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('Past Date'),
                        content: const Text('Are you sure you want to schedule a session in the past?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(c);
                              _saveSession(scheduledDateTime);
                            }, 
                            child: const Text('Confirm')
                          ),
                        ],
                      ),
                    );
                  } else {
                    _saveSession(scheduledDateTime);
                  }
                },
                child: const Text('Add to Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _saveSession(DateTime scheduledDateTime) {
    final session = StudySession(
      id: const Uuid().v4(),
      subjectId: _selectedSubjectId!,
      topicId: _selectedTopicId!,
      scheduledDate: scheduledDateTime,
      durationMinutes: _duration,
      createdAt: DateTime.now(),
    );
    ref.read(scheduleProvider.notifier).addSession(session);
    Navigator.pop(context);
  }
}
