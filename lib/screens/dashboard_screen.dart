import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../providers/subject_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/schedule_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final progress = ref.watch(progressProvider.notifier);
    final topics = ref.watch(progressProvider);
    final sessions = ref.watch(scheduleProvider.notifier).getTodaysSessions();

    final totalSubjects = subjects.length;
    final completedTopics = progress.completedTopics;
    final pendingTopics = progress.pendingTopics;
    final totalTopics = topics.length;

    final overallProgress = totalTopics == 0 ? 0.0 : (completedTopics / totalTopics);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100), // padding for bottom nav
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroSection(overallProgress, totalSubjects, completedTopics, pendingTopics, sessions.length),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAnimatedEntrance(
                    delay: 50,
                    child: _buildPriorityCard(),
                  ),
                  const SizedBox(height: 16),
                  _buildAnimatedEntrance(
                    delay: 100,
                    child: _buildNextTopicCard(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Today\'s Sessions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _buildAnimatedEntrance(
                    delay: 150,
                    child: _buildSessionList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(double overallProgress, int totalSubjects, int completedTopics, int pendingTopics, int todaysSessions) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 280,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppTheme.heroGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Good Morning,',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.white70,
                                ),
                          ),
                          Text(
                            'Alex Carter',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: overallProgress),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return CustomPaint(
                              painter: ArcProgressPainter(
                                progress: value,
                                gradient: const LinearGradient(
                                  colors: [AppTheme.emerald, AppTheme.cyan],
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '\${(value * 100).toInt()}%',
                                  style: AppTheme.numberStyle.copyWith(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Overall Progress',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Keep going! You are doing great.',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -30,
          left: 20,
          right: 20,
          child: Row(
            children: [
              Expanded(child: _buildGlassStatCard('Subjects', totalSubjects.toString(), Icons.book)),
              const SizedBox(width: 8),
              Expanded(child: _buildGlassStatCard('Done', completedTopics.toString(), Icons.check_circle)),
              const SizedBox(width: 8),
              Expanded(child: _buildGlassStatCard('Pending', pendingTopics.toString(), Icons.pending)),
              const SizedBox(width: 8),
              Expanded(child: _buildGlassStatCard('Sessions', todaysSessions.toString(), Icons.timer)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGlassStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadows,
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.violet, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTheme.numberStyle.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityCard() {
    final progressNotifier = ref.watch(progressProvider.notifier);
    final subjectNotifier = ref.watch(subjectProvider.notifier);
    final subjects = ref.watch(subjectProvider);
    
    final priorityIds = progressNotifier.getPrioritySubjects();
    final top3 = priorityIds.take(3).toList();
    
    if (top3.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.rose.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: const Border(
          left: BorderSide(color: AppTheme.rose, width: 4),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.rose.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_amber_rounded, color: AppTheme.rose),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'High Priority Focus',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppTheme.rose,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Subjects needing attention',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...top3.map((id) {
            final subject = subjects.firstWhere((s) => s.id == id, orElse: () => subjects.first);
            final p = subjectNotifier.getCompletionPercentage(id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(subject.name, style: Theme.of(context).textTheme.bodySmall),
                  ),
                  Expanded(
                    flex: 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: p,
                        minHeight: 4,
                        backgroundColor: AppTheme.rose.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.rose),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNextTopicCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.softShadows,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.cyan.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Up Next',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppTheme.cyan,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Check your schedule for the next session',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.access_time, color: Colors.white70, size: 16),
              const SizedBox(width: 4),
              Text(
                'Stay Prepared',
                style: AppTheme.numberStyle.copyWith(color: Colors.white70),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.cyan,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Start'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSessionList() {
    final scheduleNotifier = ref.watch(scheduleProvider.notifier);
    final sessions = scheduleNotifier.getTodaysSessions();
    final subjects = ref.watch(subjectProvider);
    final topics = ref.watch(progressProvider);

    if (sessions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text('No sessions for today!', style: Theme.of(context).textTheme.bodyLarge),
        ),
      );
    }

    return Column(
      children: sessions.map((s) {
        final isDone = s.isCompleted;
        final subject = subjects.firstWhere((sub) => sub.id == s.subjectId, orElse: () => subjects.first);
        final topic = topics.firstWhere((t) => t.id == s.topicId, orElse: () => topics.first);

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  '\${s.scheduledDate.hour.toString().padLeft(2, '0')}:\${s.scheduledDate.minute.toString().padLeft(2, '0')}',
                  style: AppTheme.numberStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDone ? Colors.grey : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    scheduleNotifier.markComplete(s.id, !s.isCompleted);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: AppTheme.softShadows,
                      border: Border.all(
                        color: isDone ? Colors.transparent : AppTheme.primary.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject.name,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                topic.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  decoration: isDone ? TextDecoration.lineThrough : null,
                                  color: isDone ? Colors.grey : null,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\${s.durationMinutes}m',
                                style: AppTheme.numberStyle.copyWith(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isDone)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppTheme.emerald,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.check, color: Colors.white, size: 16),
                          )
                        else
                          const Icon(Icons.circle_outlined, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAnimatedEntrance({required int delay, required Widget child}) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class ArcProgressPainter extends CustomPainter {
  final double progress;
  final Gradient gradient;

  ArcProgressPainter({required this.progress, required this.gradient});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final paintBg = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final paintFg = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    const startAngle = 3 * pi / 4;
    const sweepAngle = 3 * pi / 2;

    canvas.drawArc(rect, startAngle, sweepAngle, false, paintBg);
    canvas.drawArc(rect, startAngle, sweepAngle * progress, false, paintFg);
  }

  @override
  bool shouldRepaint(covariant ArcProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
