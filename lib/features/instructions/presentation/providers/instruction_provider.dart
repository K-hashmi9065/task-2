import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/instruction_repository_impl.dart';
import '../../domain/entities/instruction_entity.dart';
import '../../domain/repositories/instruction_repository.dart';

final instructionRepositoryProvider = Provider<InstructionRepository>((ref) {
  return InstructionRepositoryImpl(FirebaseFirestore.instance);
});

/// Streams instructions visible to the current user.
/// Filters by targetUserId (exact match) or targetRole ("all" / role).
final instructionsStreamProvider = StreamProvider<List<InstructionEntity>>((
  ref,
) {
  final user = ref.watch(authStateProvider).value;
  final role = user?.role.name ?? 'staff';
  final uid = user?.uid;
  return ref
      .watch(instructionRepositoryProvider)
      .watchInstructions(role: role, uid: uid);
});

class InstructionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> add(InstructionEntity instruction) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(instructionRepositoryProvider)
        .addInstruction(instruction);
    result.fold(
      (f) => state = AsyncValue.error(f.message, StackTrace.current),
      (_) => state = const AsyncValue.data(null),
    );
  }

  Future<void> delete(String id) async {
    state = const AsyncValue.loading();
    final result = await ref
        .read(instructionRepositoryProvider)
        .deleteInstruction(id);
    result.fold(
      (f) => state = AsyncValue.error(f.message, StackTrace.current),
      (_) => state = const AsyncValue.data(null),
    );
  }
}

final instructionNotifierProvider =
    AsyncNotifierProvider<InstructionNotifier, void>(InstructionNotifier.new);
