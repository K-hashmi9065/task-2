import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/instruction_entity.dart';
import '../providers/instruction_provider.dart';

// ── User list provider (admin only) ──────────────────────────────────────────
// Staff cannot execute a collection query on 'users': Firestore rules only
// permit reading one's own document. Staff return an empty list; they never
// need name-resolution (they only see instructions for their role/uid).
final allUsersForBadgeProvider = FutureProvider<List<Map<String, String>>>((
  ref,
) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null || user.role.name != 'admin') return [];

  final snap = await FirebaseFirestore.instance.collection('users').get();
  return snap.docs
      .map((d) => {'uid': d.id, 'name': (d.data()['name'] as String?) ?? d.id})
      .toList();
});

class InstructionsScreen extends ConsumerWidget {
  final bool isAdmin;
  const InstructionsScreen({super.key, required this.isAdmin});

  // ── Badge helpers ───────────────────────────────────────────────────────────
  Color _badgeColor(InstructionEntity ins) {
    if (ins.targetUserId != null && ins.targetUserId!.isNotEmpty) {
      return Colors.purple;
    }
    return switch (ins.targetRole) {
      'admin' => const Color(0xFF3D5AFE),
      'staff' => Colors.teal,
      _ => Colors.grey,
    };
  }

  String _badgeLabel(InstructionEntity ins, List<Map<String, String>> users) {
    if (ins.targetUserId != null && ins.targetUserId!.isNotEmpty) {
      final name = users
          .where((u) => u['uid'] == ins.targetUserId)
          .map((u) => u['name']!)
          .firstOrNull;
      return '👤 ${name ?? ins.targetUserId}';
    }
    return switch (ins.targetRole) {
      'admin' => 'Admin only',
      'staff' => 'Staff only',
      _ => 'Everyone',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final instructionsAsync = ref.watch(instructionsStreamProvider);
    final usersAsync = ref.watch(allUsersForBadgeProvider);
    final fmt = DateFormat('MMM d, yyyy – h:mm a');

    return Scaffold(
      appBar: AppBar(title: const Text('Instructions')),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_instructions',
              onPressed: () => context.push('/admin/instructions/add'),
              icon: const Icon(Icons.add),
              label: const Text('Post'),
            )
          : null,
      body: instructionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (instructions) {
          if (instructions.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.announcement_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No instructions posted yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final users = usersAsync.value ?? [];

          return ListView.builder(
            padding: EdgeInsets.all(12.r),
            itemCount: instructions.length,
            itemBuilder: (_, i) {
              final ins = instructions[i];
              final badgeLabel = _badgeLabel(ins, users);
              final badgeColor = _badgeColor(ins);
              final isPersonal =
                  ins.targetUserId != null && ins.targetUserId!.isNotEmpty;

              return Card(
                margin: EdgeInsets.only(bottom: 10.h),
                child: ListTile(
                  contentPadding: EdgeInsets.all(14.r),
                  leading: CircleAvatar(
                    backgroundColor: const Color(
                      0xFF3D5AFE,
                    ).withValues(alpha: 0.1),
                    child: const Icon(
                      Icons.announcement_outlined,
                      color: Color(0xFF3D5AFE),
                    ),
                  ),
                  title: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          ins.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      // Show badge to admin always, or to staff if personal
                      if (isAdmin || isPersonal) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(color: badgeColor),
                          ),
                          child: Text(
                            badgeLabel,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: badgeColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4.h),
                      Text(
                        ins.message,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        fmt.format(ins.createdAt),
                        style: TextStyle(fontSize: 11.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                  trailing: isAdmin
                      ? IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => ref
                              .read(instructionNotifierProvider.notifier)
                              .delete(ins.id),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
