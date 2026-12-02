import 'dart:io';
import 'package:dartz/dartz.dart';

import '../repositories/event_repository.dart';

class JoinEvent {
  final EventRepository repository;

  JoinEvent(this.repository);

  Future<Either<Exception, void>> call({
    required String token,
    required String fullName,
    required String email,
    required String phone,
    required String affiliation,
    required File photo,
    required int userID,
    String? faceEmbedding,
    int? categoryId,
  }) async {
    return await repository.joinEvent(
      token: token,
      fullName: fullName,
      email: email,
      phone: phone,
      affiliation: affiliation,
      photo: photo,
      userID: userID,
      faceEmbedding: faceEmbedding,
      categoryId: categoryId,
    );
  }
}
