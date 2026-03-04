import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/instruction_entity.dart';
import '../providers/instruction_provider.dart';

// ── Fetches all users for the "Specific User" picker ─────────────────────────
final _allUsersProvider = FutureProvider<List<Map<String, String>>>((
  ref,
) async {
  final snap = await FirebaseFirestore.instance.collection('users').get();
  return snap.docs
      .map(
        (d) => {
          'uid': d.id,
          'name': (d.data()['name'] as String?) ?? d.id,
          'role': (d.data()['role'] as String?) ?? 'staff',
        },
      )
      .toList()
    ..sort((a, b) => a['name']!.compareTo(b['name']!));
});

class AddInstructionScreen extends ConsumerStatefulWidget {
  const AddInstructionScreen({super.key});

  @override
  ConsumerState<AddInstructionScreen> createState() =>
      _AddInstructionScreenState();
}

class _AddInstructionScreenState extends ConsumerState<AddInstructionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();

  // Audience mode: 'role' | 'user'
  String _mode = 'role';

  // Role options
  static const _roleOptions = {
    'Everyone  (Admin + Staff)': 'all',
    'Admin only': 'admin',
    'Staff only': 'staff',
  };
  String _selectedRole = 'all';

  // Specific user
  String? _selectedUserUid;
  String? _selectedUserName;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_mode == 'user' && _selectedUserUid == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a user')));
      return;
    }

    ref
        .read(instructionNotifierProvider.notifier)
        .add(
          InstructionEntity(
            id: '',
            title: _titleCtrl.text.trim(),
            message: _msgCtrl.text.trim(),
            createdAt: DateTime.now(),
            targetRole: _mode == 'role' ? _selectedRole : 'all',
            targetUserId: _mode == 'user' ? _selectedUserUid : null,
          ),
        );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final usersAsync = ref.watch(_allUsersProvider);
    final notifierState = ref.watch(instructionNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Instruction'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 12.w),
            child: TextButton(
              onPressed: notifierState.isLoading ? null : _submit,
              child: Text(
                'Post',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ),
        ],
      ),
      body: notifierState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(20.r),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Title ───────────────────────────────────────────
                    TextFormField(
                      controller: _titleCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        prefixIcon: Icon(Icons.title),
                        hintText: 'e.g. Meeting Rescheduled',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Title is required'
                          : null,
                    ),
                    SizedBox(height: 16.h),

                    // ── Message ──────────────────────────────────────────
                    TextFormField(
                      controller: _msgCtrl,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Message',
                        prefixIcon: Icon(Icons.message_outlined),
                        alignLabelWithHint: true,
                        hintText: 'Type the full instruction here...',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Message is required'
                          : null,
                    ),
                    SizedBox(height: 24.h),

                    // ── Audience header ──────────────────────────────────
                    Text(
                      'Send To',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1A1A2E),
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 10.h),

                    // ── Mode toggle ──────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _AudienceToggle(
                            label: 'By Role',
                            icon: Icons.group_outlined,
                            selected: _mode == 'role',
                            onTap: () => setState(() => _mode = 'role'),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _AudienceToggle(
                            label: 'Specific User',
                            icon: Icons.person_search_outlined,
                            selected: _mode == 'user',
                            onTap: () => setState(() => _mode = 'user'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // ── Role options ─────────────────────────────────────
                    if (_mode == 'role') ...[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: Column(
                          children: _roleOptions.entries.map((entry) {
                            final isLast = entry.key == _roleOptions.keys.last;
                            return Column(
                              children: [
                                RadioListTile<String>(
                                  title: Row(
                                    children: [
                                      Icon(
                                        _roleIcon(entry.value),
                                        size: 18.r,
                                        color: _roleColor(entry.value),
                                      ),
                                      SizedBox(width: 10.w),
                                      Text(
                                        entry.key,
                                        style: TextStyle(fontSize: 14.sp),
                                      ),
                                    ],
                                  ),
                                  value: entry.value,
                                  groupValue: _selectedRole,
                                  activeColor: const Color(0xFF3D5AFE),
                                  onChanged: (v) =>
                                      setState(() => _selectedRole = v!),
                                ),
                                if (!isLast)
                                  Divider(height: 1, color: Colors.grey[200]),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ],

                    // ── User picker ──────────────────────────────────────
                    if (_mode == 'user') ...[
                      usersAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Text('Error: $e'),
                        data: (users) => Column(
                          children: [
                            // Selected user chip
                            if (_selectedUserUid != null) ...[
                              Container(
                                padding: EdgeInsets.all(12.r),
                                decoration: BoxDecoration(
                                  color: Colors.purple[50],
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: Colors.purple[200]!,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20.r,
                                      backgroundColor: Colors.purple,
                                      child: Text(
                                        (_selectedUserName ?? '?')[0]
                                            .toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16.sp,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _selectedUserName ?? '',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                          Text(
                                            'Personal instruction',
                                            style: TextStyle(
                                              fontSize: 11.sp,
                                              color: Colors.purple[400],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: Colors.purple,
                                      ),
                                      onPressed: () => setState(() {
                                        _selectedUserUid = null;
                                        _selectedUserName = null;
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 12.h),
                            ],

                            // User list
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: Column(
                                children: users.asMap().entries.map((entry) {
                                  final i = entry.key;
                                  final u = entry.value;
                                  final selected = _selectedUserUid == u['uid'];
                                  return Column(
                                    children: [
                                      ListTile(
                                        onTap: () => setState(() {
                                          _selectedUserUid = u['uid'];
                                          _selectedUserName = u['name'];
                                        }),
                                        leading: CircleAvatar(
                                          radius: 20.r,
                                          backgroundColor: u['role'] == 'admin'
                                              ? const Color(0xFF3D5AFE)
                                              : Colors.teal,
                                          child: Text(
                                            (u['name']!.isNotEmpty
                                                    ? u['name']![0]
                                                    : '?')
                                                .toUpperCase(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          u['name']!,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontWeight: selected
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                        subtitle: Text(
                                          u['role']!.toUpperCase(),
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            color: u['role'] == 'admin'
                                                ? const Color(0xFF3D5AFE)
                                                : Colors.teal,
                                          ),
                                        ),
                                        trailing: selected
                                            ? const Icon(
                                                Icons.check_circle,
                                                color: Color(0xFF3D5AFE),
                                              )
                                            : const Icon(
                                                Icons.radio_button_unchecked,
                                                color: Colors.grey,
                                              ),
                                        tileColor: selected
                                            ? const Color(
                                                0xFF3D5AFE,
                                              ).withValues(alpha: 0.06)
                                            : null,
                                      ),
                                      if (i < users.length - 1)
                                        Divider(
                                          height: 1,
                                          color: Colors.grey[200],
                                        ),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    SizedBox(height: 32.h),

                    // ── Submit button ────────────────────────────────────
                    SizedBox(
                      height: 52.h,
                      child: ElevatedButton.icon(
                        onPressed: notifierState.isLoading ? null : _submit,
                        icon: const Icon(Icons.send_outlined),
                        label: Text(
                          'Post Instruction',
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
    );
  }

  IconData _roleIcon(String role) => switch (role) {
    'admin' => Icons.admin_panel_settings_outlined,
    'staff' => Icons.badge_outlined,
    _ => Icons.groups_outlined,
  };

  Color _roleColor(String role) => switch (role) {
    'admin' => const Color(0xFF3D5AFE),
    'staff' => Colors.teal,
    _ => Colors.grey[700]!,
  };
}

// ── Audience mode toggle card ─────────────────────────────────────────────────
class _AudienceToggle extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _AudienceToggle({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 14.h),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF3D5AFE) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selected ? const Color(0xFF3D5AFE) : Colors.grey[300]!,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF3D5AFE).withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24.r,
              color: selected ? Colors.white : Colors.grey[500],
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
