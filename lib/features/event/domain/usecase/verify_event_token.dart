import 'package:dartz/dartz.dart';
import '../entities/event.dart';
import '../repositories/event_repository.dart';

class VerifyEventToken {
  final EventRepository repository;

  VerifyEventToken(this.repository);

  Future<Either<Exception, Event?>> call(String token) async {
    return await repository.getEventByToken(token);
  }
}
