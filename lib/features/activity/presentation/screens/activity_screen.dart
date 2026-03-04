import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../tasks/domain/entities/task_entity.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../providers/activity_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Constants
// ─────────────────────────────────────────────────────────────────────────────
const _kPrimary = Color(0xFF3D5AFE);
const _kCompleted = Color(0xFF00C896);
const _kInProgress = Color(0xFFFF9800);
const _kPending = Color(0xFFEF5350);

class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authStateProvider);

    return authAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, st) => Scaffold(body: _ErrorView(message: e.toString())),
      data: (user) {
        if (user == null) {
          return const Scaffold(
            body: Center(child: Text('Please log in to view activity.')),
          );
        }

        if (user.role == UserRole.admin) {
          return const _AdminActivityView();
        } else {
          return const _StaffActivityView();
        }
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ADMIN VIEW — Pie chart + task lists by status
// ─────────────────────────────────────────────────────────────────────────────
class _AdminActivityView extends ConsumerStatefulWidget {
  const _AdminActivityView();

  @override
  ConsumerState<_AdminActivityView> createState() => _AdminActivityViewState();
}

class _AdminActivityViewState extends ConsumerState<_AdminActivityView> {
  int _touchedIndex = -1;
  // Which status tab is expanded in the list section
  TaskStatus _selectedTab = TaskStatus.inProgress;

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksStreamProvider);
    final fmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Overview'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: Chip(
              avatar: Icon(
                Icons.admin_panel_settings_outlined,
                size: 14.r,
                color: Colors.white,
              ),
              label: Text(
                'Admin',
                style: TextStyle(fontSize: 11.sp, color: Colors.white),
              ),
              backgroundColor: _kPrimary,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorView(message: e.toString()),
        data: (tasks) {
          final completed = tasks
              .where((t) => t.status == TaskStatus.completed)
              .toList();
          final inProgress = tasks
              .where((t) => t.status == TaskStatus.inProgress)
              .toList();
          final pending = tasks
              .where((t) => t.status == TaskStatus.pending)
              .toList();
          final total = tasks.length;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Stat cards row ────────────────────────────────────
                Row(
                  children: [
                    _StatCard(
                      label: 'Total',
                      count: total,
                      color: _kPrimary,
                      icon: Icons.checklist_rounded,
                    ),
                    SizedBox(width: 10.w),
                    _StatCard(
                      label: 'Done',
                      count: completed.length,
                      color: _kCompleted,
                      icon: Icons.check_circle_outline,
                    ),
                    SizedBox(width: 10.w),
                    _StatCard(
                      label: 'Active',
                      count: inProgress.length,
                      color: _kInProgress,
                      icon: Icons.autorenew,
                    ),
                    SizedBox(width: 10.w),
                    _StatCard(
                      label: 'Pending',
                      count: pending.length,
                      color: _kPending,
                      icon: Icons.radio_button_unchecked,
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                // ── Pie chart card ────────────────────────────────────
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16.r),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Task Distribution',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1A1A2E),
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          total == 0
                              ? 'No tasks yet'
                              : '$total task${total == 1 ? '' : 's'} total',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey[500],
                          ),
                        ),
                        SizedBox(height: 16.h),
                        if (total == 0)
                          SizedBox(
                            height: 140.h,
                            child: const Center(
                              child: Text(
                                'No data yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          Column(
                            children: [
                              // ── Pie chart centered ──────────────────
                              SizedBox(
                                height: 160.h,
                                width: 160.h,
                                child: PieChart(
                                  PieChartData(
                                    pieTouchData: PieTouchData(
                                      touchCallback: (event, pieTouchResponse) {
                                        setState(() {
                                          if (!event
                                                  .isInterestedForInteractions ||
                                              pieTouchResponse == null ||
                                              pieTouchResponse.touchedSection ==
                                                  null) {
                                            _touchedIndex = -1;
                                            return;
                                          }
                                          _touchedIndex = pieTouchResponse
                                              .touchedSection!
                                              .touchedSectionIndex;
                                        });
                                      },
                                    ),
                                    sectionsSpace: 3,
                                    centerSpaceRadius: 38.r,
                                    sections: _buildSections(
                                      completed: completed.length,
                                      inProgress: inProgress.length,
                                      pending: pending.length,
                                      total: total,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              // ── Legend chips row ─────────────────────
                              Row(
                                children: [
                                  _LegendItem(
                                    color: _kCompleted,
                                    label: 'Completed',
                                    count: completed.length,
                                    total: total,
                                  ),
                                  SizedBox(width: 8.w),
                                  _LegendItem(
                                    color: _kInProgress,
                                    label: 'In Progress',
                                    count: inProgress.length,
                                    total: total,
                                  ),
                                  SizedBox(width: 8.w),
                                  _LegendItem(
                                    color: _kPending,
                                    label: 'Pending',
                                    count: pending.length,
                                    total: total,
                                  ),
                                ],
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // ── Status tab selector ───────────────────────────────
                Row(
                  children: [
                    _TabButton(
                      label: 'In Progress',
                      count: inProgress.length,
                      color: _kInProgress,
                      selected: _selectedTab == TaskStatus.inProgress,
                      onTap: () =>
                          setState(() => _selectedTab = TaskStatus.inProgress),
                    ),
                    SizedBox(width: 8.w),
                    _TabButton(
                      label: 'Pending',
                      count: pending.length,
                      color: _kPending,
                      selected: _selectedTab == TaskStatus.pending,
                      onTap: () =>
                          setState(() => _selectedTab = TaskStatus.pending),
                    ),
                    SizedBox(width: 8.w),
                    _TabButton(
                      label: 'Completed',
                      count: completed.length,
                      color: _kCompleted,
                      selected: _selectedTab == TaskStatus.completed,
                      onTap: () =>
                          setState(() => _selectedTab = TaskStatus.completed),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                // ── Task list for selected status ─────────────────────
                Builder(
                  builder: (_) {
                    final list = switch (_selectedTab) {
                      TaskStatus.completed => completed,
                      TaskStatus.inProgress => inProgress,
                      TaskStatus.pending => pending,
                    };
                    final color = switch (_selectedTab) {
                      TaskStatus.completed => _kCompleted,
                      TaskStatus.inProgress => _kInProgress,
                      TaskStatus.pending => _kPending,
                    };

                    if (list.isEmpty) {
                      return Container(
                        height: 120.h,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: color.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'No ${_selectedTab.name} tasks',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => SizedBox(height: 8.h),
                      itemBuilder: (_, i) => _TaskCard(
                        task: list[i],
                        statusColor: color,
                        dateFormatter: fmt,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _buildSections({
    required int completed,
    required int inProgress,
    required int pending,
    required int total,
  }) {
    double pct(int n) => n / total * 100;

    return [
      PieChartSectionData(
        value: completed.toDouble(),
        color: _kCompleted,
        title: completed > 0 ? '${pct(completed).round()}%' : '',
        radius: _touchedIndex == 0 ? 56.r : 48.r,
        titleStyle: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: inProgress.toDouble(),
        color: _kInProgress,
        title: inProgress > 0 ? '${pct(inProgress).round()}%' : '',
        radius: _touchedIndex == 1 ? 56.r : 48.r,
        titleStyle: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        value: pending.toDouble(),
        color: _kPending,
        title: pending > 0 ? '${pct(pending).round()}%' : '',
        radius: _touchedIndex == 2 ? 56.r : 48.r,
        titleStyle: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STAFF VIEW — their own activity log (unchanged)
// ─────────────────────────────────────────────────────────────────────────────
class _StaffActivityView extends ConsumerWidget {
  const _StaffActivityView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activitiesAsync = ref.watch(activitiesStreamProvider);
    final fmt = DateFormat('MMM d, yyyy');
    final timeFmt = DateFormat('h:mm a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Activity'),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: Chip(
              avatar: Icon(
                Icons.person_outline,
                size: 14.r,
                color: Colors.white,
              ),
              label: Text(
                'Staff View',
                style: TextStyle(fontSize: 11.sp, color: Colors.white),
              ),
              backgroundColor: Colors.teal,
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
      body: activitiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorView(message: e.toString()),
        data: (activities) {
          if (activities.isEmpty) {
            return const _StaffEmptyView();
          }

          // Group by date
          final groups = <String, List<_ActivityItem>>{};
          for (final act in activities) {
            final key = fmt.format(act.timestamp);
            groups.putIfAbsent(key, () => []);
            groups[key]!.add(
              _ActivityItem(
                action: act.action,
                taskTitle: act.taskTitle,
                taskId: act.taskId,
                time: timeFmt.format(act.timestamp),
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            itemCount: groups.length,
            itemBuilder: (_, gi) {
              final dateKey = groups.keys.elementAt(gi);
              final items = groups[dateKey]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: gi == 0 ? 0 : 16.h,
                      bottom: 8.h,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: _kPrimary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            _friendlyDate(dateKey, fmt),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: _kPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Divider(color: Colors.grey[200], height: 1),
                        ),
                      ],
                    ),
                  ),
                  ...items.asMap().entries.map((e) {
                    final i = e.key;
                    final item = e.value;
                    final isLast =
                        i == items.length - 1 && gi == groups.length - 1;
                    return _StaffActivityTile(item: item, isLast: isLast);
                  }),
                ],
              );
            },
          );
        },
      ),
    );
  }

  String _friendlyDate(String key, DateFormat fmt) {
    final date = fmt.parse(key);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    if (d == today) return 'Today';
    if (d == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return key;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Reusable small widgets
// ─────────────────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20.r),
            SizedBox(height: 4.h),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical legend chip — never overflows regardless of width.
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;
  final int total;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total > 0 ? (count / total * 100).round() : 0;
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Dot + label
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 5.w),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            // Count
            Text(
              '$count',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: color,
                height: 1,
              ),
            ),
            // Percentage
            Text(
              '$pct%',
              style: TextStyle(
                fontSize: 10.sp,
                color: color.withValues(alpha: 0.75),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: selected ? color : Colors.grey[300]!),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: selected ? Colors.white : color,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: selected
                      ? Colors.white.withValues(alpha: 0.85)
                      : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskEntity task;
  final Color statusColor;
  final DateFormat dateFormatter;

  const _TaskCard({
    required this.task,
    required this.statusColor,
    required this.dateFormatter,
  });

  @override
  Widget build(BuildContext context) {
    final overdue =
        task.status != TaskStatus.completed &&
        task.dueDate.isBefore(DateTime.now());

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: overdue ? _kPending.withValues(alpha: 0.5) : Colors.grey[200]!,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Status dot
          Container(
            width: 10.r,
            height: 10.r,
            margin: EdgeInsets.only(right: 12.w, top: 4.h),
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A2E),
                    decoration: task.status == TaskStatus.completed
                        ? TextDecoration.lineThrough
                        : null,
                    decorationColor: Colors.grey,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    task.description,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 11.r,
                      color: overdue ? _kPending : Colors.grey[400],
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Due: ${dateFormatter.format(task.dueDate)}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: overdue ? _kPending : Colors.grey[500],
                        fontWeight: overdue ? FontWeight.w600 : null,
                      ),
                    ),
                    if (overdue) ...[
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 1.h,
                        ),
                        decoration: BoxDecoration(
                          color: _kPending.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          'OVERDUE',
                          style: TextStyle(
                            fontSize: 9.sp,
                            color: _kPending,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Staff timeline tile
// ─────────────────────────────────────────────────────────────────────────────
class _StaffActivityTile extends StatelessWidget {
  final _ActivityItem item;
  final bool isLast;

  const _StaffActivityTile({required this.item, required this.isLast});

  Color get _dotColor {
    final a = item.action.toLowerCase();
    if (a.contains('completed')) return _kCompleted;
    if (a.contains('inprogress')) return _kInProgress;
    return _kPending;
  }

  IconData get _dotIcon {
    final a = item.action.toLowerCase();
    if (a.contains('completed')) return Icons.check_circle_outline;
    if (a.contains('inprogress')) return Icons.autorenew;
    return Icons.radio_button_unchecked;
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36.w,
            child: Column(
              children: [
                Container(
                  width: 32.r,
                  height: 32.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _dotColor.withValues(alpha: 0.12),
                    border: Border.all(color: _dotColor, width: 1.5),
                  ),
                  child: Icon(_dotIcon, size: 16.r, color: _dotColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey[200],
                      margin: EdgeInsets.symmetric(vertical: 4.h),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey[200]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.action,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      Text(
                        item.time,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Icon(Icons.task_alt, size: 12.r, color: Colors.grey[400]),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          item.taskTitle ?? item.taskId,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty / Error states
// ─────────────────────────────────────────────────────────────────────────────
class _StaffEmptyView extends StatelessWidget {
  const _StaffEmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.timeline_outlined,
              size: 52,
              color: Colors.teal.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No activity yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Update a task status and it will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            const Text(
              'Could not load data',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Internal data model for staff timeline
// ─────────────────────────────────────────────────────────────────────────────
class _ActivityItem {
  final String action;
  final String? taskTitle;
  final String taskId;
  final String time;

  const _ActivityItem({
    required this.action,
    required this.taskTitle,
    required this.taskId,
    required this.time,
  });
}
