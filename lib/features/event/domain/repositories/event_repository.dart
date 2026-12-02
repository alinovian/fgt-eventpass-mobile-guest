import 'dart:io';
import 'package:dartz/dartz.dart';
import '../entities/event.dart';

/// Repository interface for event operations
/// Defines contract for data access with error handling via Either
abstract class EventRepository {
  Future<Either<Exception, List<Event>>> getEvents();
  Future<Either<Exception, Event>> getEventById(int id);

  Future<Either<Exception, void>> joinEvent({
    required String token,
    required String fullName,
    required String email,
    required String phone,
    required String affiliation,
    required File photo,
    required int userID,
    String? faceEmbedding,
    int? categoryId,
  });
  Future<Either<Exception, Event?>> getEventByToken(String token);
}
