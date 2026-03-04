import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../../domain/entities/task_entity.dart';

/// Screen for creating or editing a task (Admin only)
class CreateEditTaskScreen extends ConsumerStatefulWidget {
  /// Pass an existing task to enter edit mode
  final TaskEntity? task;

  const CreateEditTaskScreen({super.key, this.task});

  @override
  ConsumerState<CreateEditTaskScreen> createState() =>
      _CreateEditTaskScreenState();
}

class _CreateEditTaskScreenState extends ConsumerState<CreateEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  TaskStatus _status = TaskStatus.pending;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 1));
  String? _assignedToUid;
  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.task?.title ?? '');
    _descCtrl = TextEditingController(text: widget.task?.description ?? '');
    _status = widget.task?.status ?? TaskStatus.pending;
    _dueDate =
        widget.task?.dueDate ?? DateTime.now().add(const Duration(days: 1));
    _assignedToUid = widget.task?.assignedTo;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  void _submit(String currentUserUid) {
    if (!_formKey.currentState!.validate()) return;
    if (_assignedToUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a staff member')),
      );
      return;
    }

    final task = TaskEntity(
      id: widget.task?.id ?? '',
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      assignedTo: _assignedToUid!,
      status: _status,
      dueDate: _dueDate,
      createdBy: widget.task?.createdBy ?? currentUserUid,
      createdAt: widget.task?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      ref.read(taskNotifierProvider.notifier).updateTask(task);
    } else {
      ref.read(taskNotifierProvider.notifier).createTask(task);
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final staffAsync = ref.watch(staffListProvider);
    final currentUser = ref.watch(authStateProvider).value;
    final taskState = ref.watch(taskNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Task' : 'Create Task')),
      body: staffAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading staff: $e')),
        data: (staffList) {
          return SingleChildScrollView(
            padding: EdgeInsets.all(20.r),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Task Title',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Title is required' : null,
                  ),
                  SizedBox(height: 16.h),
                  // Description
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      prefixIcon: Icon(Icons.description_outlined),
                      alignLabelWithHint: true,
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Description is required'
                        : null,
                  ),
                  SizedBox(height: 16.h),
                  // Assign To
                  DropdownButtonFormField<String>(
                    initialValue: _assignedToUid,
                    decoration: const InputDecoration(
                      labelText: 'Assign To',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: staffList
                        .map(
                          (s) => DropdownMenuItem(
                            value: s['uid'],
                            child: Text(s['name'] ?? s['uid']!),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _assignedToUid = v),
                  ),
                  SizedBox(height: 16.h),
                  // Status
                  DropdownButtonFormField<TaskStatus>(
                    initialValue: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      prefixIcon: Icon(Icons.flag_outlined),
                    ),
                    items: TaskStatus.values
                        .map(
                          (s) =>
                              DropdownMenuItem(value: s, child: Text(s.name)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                  SizedBox(height: 16.h),
                  // Due Date
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey[400]!),
                    ),
                    leading: const Icon(Icons.calendar_today),
                    title: Text('Due Date'),
                    subtitle: Text(
                      '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                    ),
                    onTap: _pickDueDate,
                  ),
                  SizedBox(height: 28.h),
                  // Submit
                  SizedBox(
                    height: 52.h,
                    child: ElevatedButton(
                      onPressed: taskState.isLoading || currentUser == null
                          ? null
                          : () => _submit(currentUser.uid),
                      child: taskState.isLoading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _isEdit ? 'Update Task' : 'Create Task',
                              style: TextStyle(fontSize: 16.sp),
                            ),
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
}
