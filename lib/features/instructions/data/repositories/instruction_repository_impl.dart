import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/instruction_entity.dart';
import '../../domain/repositories/instruction_repository.dart';

class InstructionRepositoryImpl implements InstructionRepository {
  final FirebaseFirestore _firestore;

  InstructionRepositoryImpl(this._firestore);

  Map<String, dynamic> _prepare(String id, Map<String, dynamic> data) {
    final result = data.map((k, v) {
      if (v is Timestamp) return MapEntry(k, v.toDate().toIso8601String());
      return MapEntry(k, v);
    });
    result['id'] = id;

    // Handle null or pending server timestamps
    if (result['createdAt'] == null || result['createdAt'] is! String) {
      result['createdAt'] = DateTime.now().toIso8601String();
    }

    return result;
  }

  /// Streams instructions visible to the given [role] and [uid].
  ///
  /// Visibility logic (client-side filter, collection is small):
  ///   1. Admin sees everything
  ///   2. Targeted to a specific user → only that user sees it
  ///   3. No specific user → show if targetRole is "all" or matches the user's role
  @override
  Stream<List<InstructionEntity>> watchInstructions({
    String role = 'all',
    String? uid,
  }) {
    return _firestore
        .collection('instructions')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .handleError((e) => logger.e('watchInstructions: $e'))
        .map((snap) {
          return snap.docs
              .map((d) => InstructionEntity.fromJson(_prepare(d.id, d.data())))
              .where((ins) {
                // Admin sees all
                if (role == 'admin') return true;

                // Case 1: instruction targets a specific user
                if (ins.targetUserId != null && ins.targetUserId!.isNotEmpty) {
                  return ins.targetUserId == uid;
                }
                // Case 2: role-based visibility
                return ins.targetRole == 'all' || ins.targetRole == role;
              })
              .toList();
        });
  }

  @override
  Future<Either<Failure, Unit>> addInstruction(
    InstructionEntity instruction,
  ) async {
    try {
      final data = instruction.toJson()
        ..remove('id')
        ..['createdAt'] = FieldValue.serverTimestamp();
      // Don't store null targetUserId in Firestore; omit the field instead
      if (data['targetUserId'] == null) data.remove('targetUserId');
      await _firestore.collection('instructions').add(data);
      return const Right(unit);
    } catch (e) {
      logger.e('addInstruction: $e');
      return Left(ServerFailure('Failed to add instruction'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteInstruction(String id) async {
    try {
      await _firestore.collection('instructions').doc(id).delete();
      return const Right(unit);
    } catch (e) {
      logger.e('deleteInstruction: $e');
      return Left(ServerFailure('Failed to delete instruction'));
    }
  }
}
