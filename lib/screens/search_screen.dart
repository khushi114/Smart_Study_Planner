import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../providers/search_provider.dart';
import '../providers/subject_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  bool _isGrid = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  final List<Color> _colors = [
    AppTheme.primary, AppTheme.violet, AppTheme.cyan, AppTheme.emerald,
    AppTheme.amber, AppTheme.rose, Colors.teal, Colors.indigo,
  ];

  final Map<String, String> _statusMap = {
    'All': '',
    'Pending': 'not_started',
    'Doing': 'in_progress',
    'Done': 'completed',
  };

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectProvider);
    final results = ref.watch(searchNotifierProvider);
    final selectedSubject = ref.watch(filterSubjectProvider);
    final selectedStatus = ref.watch(filterStatusProvider) ?? '';

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: _buildSearchBar(),
            ),
            const SizedBox(height: 20),
            _buildSubjectFilter(subjects, selectedSubject),
            const SizedBox(height: 12),
            _buildStatusFilter(selectedStatus),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildResultsHeader(results.length),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: results.isEmpty
                  ? _buildEmptyState()
                  : (_isGrid ? _buildGridView(results, subjects) : _buildListView(results, subjects)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: _isFocused ? AppTheme.primary : Colors.transparent,
          width: 2,
        ),
        boxShadow: _isFocused ? AppTheme.softShadows : [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
        decoration: InputDecoration(
          hintText: 'Search topics...',
          prefixIcon: const Icon(Icons.search, color: AppTheme.primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildSubjectFilter(subjects, String? selectedSubject) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: subjects.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selectedSubject == null;
            return _buildChip(
              label: 'All Subjects',
              isSelected: isSelected,
              onTap: () => ref.read(filterSubjectProvider.notifier).state = null,
            );
          }
          final subject = subjects[index - 1];
          final isSelected = subject.id == selectedSubject;
          final color = _colors[subject.colorIndex % _colors.length];
          return _buildChip(
            label: subject.name,
            isSelected: isSelected,
            color: color,
            onTap: () => ref.read(filterSubjectProvider.notifier).state = subject.id,
          );
        },
      ),
    );
  }

  Widget _buildStatusFilter(String selectedStatus) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _statusMap.length,
        itemBuilder: (context, index) {
          final label = _statusMap.keys.elementAt(index);
          final value = _statusMap[label]!;
          final isSelected = selectedStatus == value;
          return _buildGradientChip(
            label: label,
            isSelected: isSelected,
            onTap: () => ref.read(filterStatusProvider.notifier).state = value.isEmpty ? null : value,
          );
        },
      ),
    );
  }

  Widget _buildChip({required String label, required bool isSelected, Color? color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? (color ?? AppTheme.primary) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.3),
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          children: [
            if (color != null && !isSelected) ...[
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientChip({required String label, required bool isSelected, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.heroGradient : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.withOpacity(0.3),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyLarge?.color,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: count),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, child) {
                return Text(
                  value.toString(),
                  style: AppTheme.numberStyle.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
                );
              },
            ),
            const SizedBox(width: 8),
            Text(
              'Topics found',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey),
            ),
          ],
        ),
        IconButton(
          icon: Icon(_isGrid ? Icons.list : Icons.grid_view, color: AppTheme.primary),
          onPressed: () => setState(() => _isGrid = !_isGrid),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 20),
          Text(
            'No topics found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary.withOpacity(0.1),
              foregroundColor: AppTheme.primary,
              elevation: 0,
            ),
            onPressed: () {
              _searchController.clear();
              ref.read(searchQueryProvider.notifier).state = '';
              ref.read(filterSubjectProvider.notifier).state = null;
              ref.read(filterStatusProvider.notifier).state = null;
            },
            child: const Text('Clear filters'),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildListView(results, subjects) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 100),
      physics: const BouncingScrollPhysics(),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final topic = results[index];
        final subject = subjects.firstWhere((s) => s.id == topic.subjectId, orElse: () => null);
        if (subject == null) return const SizedBox();
        final color = _colors[subject.colorIndex % _colors.length];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.softShadows,
            border: Border(left: BorderSide(color: color, width: 4)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Text(topic.name, style: Theme.of(context).textTheme.titleMedium),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Row(
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(subject.name),
                ],
              ),
            ),
            trailing: _buildStatusPill(topic.status),
          ),
        );
      },
    );
  }

  Widget _buildGridView(results, subjects) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 100),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final topic = results[index];
        final subject = subjects.firstWhere((s) => s.id == topic.subjectId, orElse: () => null);
        if (subject == null) return const SizedBox();
        final color = _colors[subject.colorIndex % _colors.length];

        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppTheme.softShadows,
            border: Border(top: BorderSide(color: color, width: 4)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(subject.name, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              Text(topic.name, style: Theme.of(context).textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              _buildStatusPill(topic.status),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusPill(String status) {
    Color bg;
    Color fg;
    String label;
    switch (status) {
      case 'completed':
        bg = AppTheme.emerald.withOpacity(0.1);
        fg = AppTheme.emerald;
        label = 'Done';
        break;
      case 'in_progress':
        bg = AppTheme.amber.withOpacity(0.1);
        fg = AppTheme.amber;
        label = 'Doing';
        break;
      default:
        bg = AppTheme.rose.withOpacity(0.1);
        fg = AppTheme.rose;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }
}
