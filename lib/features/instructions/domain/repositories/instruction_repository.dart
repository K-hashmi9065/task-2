import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/instruction_entity.dart';

abstract class InstructionRepository {
  Stream<List<InstructionEntity>> watchInstructions({
    String role = 'all',
    String? uid,
  });
  Future<Either<Failure, Unit>> addInstruction(InstructionEntity instruction);
  Future<Either<Failure, Unit>> deleteInstruction(String id);
}
