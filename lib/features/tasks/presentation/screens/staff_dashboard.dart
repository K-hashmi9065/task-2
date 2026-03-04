import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../../domain/entities/task_entity.dart';
import '../../../../features/activity/presentation/screens/activity_screen.dart';
import '../../../../features/instructions/presentation/screens/instructions_screen.dart';

class StaffDashboard extends ConsumerStatefulWidget {
  const StaffDashboard({super.key});

  @override
  ConsumerState<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends ConsumerState<StaffDashboard> {
  int _currentIndex = 0;

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = const [
      _StaffTasksTab(),
      InstructionsScreen(isAdmin: false),
      ActivityScreen(),
      _StaffProfileTab(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF3D5AFE),
          unselectedItemColor: Colors.grey[400],
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11.sp,
          ),
          unselectedLabelStyle: TextStyle(fontSize: 11.sp),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.task_alt),
              activeIcon: Icon(Icons.task_alt, color: Color(0xFF3D5AFE)),
              label: 'Tasks',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.announcement_outlined),
              activeIcon: Icon(Icons.announcement),
              label: 'Instructions',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.timeline),
              activeIcon: Icon(Icons.timeline_rounded),
              label: 'Activity',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Staff Tasks Tab ─────────────────────────────────────────────────────────
class _StaffTasksTab extends ConsumerWidget {
  const _StaffTasksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksStreamProvider);
    final fmt = DateFormat('MMM d, yyyy');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text('My Work'),
        elevation: 0,
        backgroundColor: const Color(0xFF3D5AFE),
        surfaceTintColor: Colors.transparent,
      ),
      body: tasksAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(message: e.toString()),
        data: (tasks) {
          if (tasks.isEmpty) return const _EmptyState();

          final pending = tasks
              .where((t) => t.status == TaskStatus.pending)
              .length;
          final active = tasks
              .where((t) => t.status == TaskStatus.inProgress)
              .length;

          return ListView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
            children: [
              // ── Summary Row ───────────────────────────────────────────────
              Row(
                children: [
                  _SummaryMiniCard(
                    title: 'Upcoming',
                    count: '$pending',
                    color: const Color(0xFFEF5350),
                    icon: Icons.pending_actions,
                  ),
                  SizedBox(width: 12.w),
                  _SummaryMiniCard(
                    title: 'In Progress',
                    count: '$active',
                    color: const Color(0xFFFF9800),
                    icon: Icons.play_circle_outline,
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // ── Section Header ──────────────────────────────────────────
              Row(
                children: [
                  Text(
                    'YOUR ASSIGNMENTS',
                    style: TextStyle(
                      fontSize: 11.sp,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[600],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      '${tasks.length}',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tasks.length,
                separatorBuilder: (_, _) => SizedBox(height: 12.h),
                itemBuilder: (_, i) => _TaskCard(
                  task: tasks[i],
                  dateFormatter: fmt,
                  onStatusChanged: (status) => ref
                      .read(taskNotifierProvider.notifier)
                      .updateStatus(
                        tasks[i].id,
                        status,
                        taskTitle: tasks[i].title,
                      ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── UI Components ─────────────────────────────────────────────────────────────

class _SummaryMiniCard extends StatelessWidget {
  final String title;
  final String count;
  final Color color;
  final IconData icon;

  const _SummaryMiniCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(14.r),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.r),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, color: color, size: 18.r),
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey[500]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskEntity task;
  final DateFormat dateFormatter;
  final ValueChanged<TaskStatus> onStatusChanged;

  const _TaskCard({
    required this.task,
    required this.dateFormatter,
    required this.onStatusChanged,
  });

  Color get _statusColor => switch (task.status) {
    TaskStatus.pending => const Color(0xFFEF5350),
    TaskStatus.inProgress => const Color(0xFFFF9800),
    TaskStatus.completed => const Color(0xFF00C896),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: _statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  task.status.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9.sp,
                    fontWeight: FontWeight.w800,
                    color: _statusColor,
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.calendar_month_outlined,
                size: 11.sp,
                color: Colors.grey,
              ),
              SizedBox(width: 4.w),
              Text(
                dateFormatter.format(task.dueDate),
                style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            task.title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1A1A2E),
            ),
          ),
          if (task.description.isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey[600],
                height: 1.4,
              ),
            ),
          ],
          SizedBox(height: 16.h),
          const Divider(height: 1),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                'UPDATE STATUS',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[400],
                ),
              ),
              const Spacer(),
              _StatusButton(
                icon: Icons.play_arrow_rounded,
                active: task.status == TaskStatus.inProgress,
                color: const Color(0xFFFF9800),
                onTap: () => onStatusChanged(TaskStatus.inProgress),
              ),
              SizedBox(width: 8.w),
              _StatusButton(
                icon: Icons.check_rounded,
                active: task.status == TaskStatus.completed,
                color: const Color(0xFF00C896),
                onTap: () => onStatusChanged(TaskStatus.completed),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _StatusButton({
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: active ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(8.r),
        decoration: BoxDecoration(
          color: active ? color : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(color: active ? color : Colors.grey[300]!),
        ),
        child: Icon(
          icon,
          size: 16.r,
          color: active ? Colors.white : Colors.grey[600],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.task_alt, size: 64.r, color: Colors.grey[300]),
          SizedBox(height: 16.h),
          Text(
            'No tasks assigned to you',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          Text(
            'Check back later for new assignments.',
            style: TextStyle(fontSize: 13.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Text(
          'Error: $message',
          style: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }
}

// ─── Staff Profile ────────────────────────────────────────────────────────────
class _StaffProfileTab extends ConsumerWidget {
  const _StaffProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (user) {
          if (user == null) return const SizedBox();
          return Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF3D5AFE).withValues(alpha: 0.2),
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 48.r,
                    backgroundColor: const Color(0xFF3D5AFE),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        fontSize: 36.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  user.name,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A2E),
                  ),
                ),
                Text(
                  user.email,
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
                ),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: Colors.teal.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    'STAFF MEMBER',
                    style: TextStyle(
                      color: Colors.teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 10.sp,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 20.h),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Logout'),
                          content: const Text(
                            'Are you sure you want to sign out?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Logout'),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        ref.read(authNotifierProvider.notifier).logout();
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('LOGOUT'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
