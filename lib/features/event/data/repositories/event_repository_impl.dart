import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../domain/entities/event.dart';
import '../../domain/repositories/event_repository.dart';
import '../data_source/event_remote_data_source.dart';
import '../models/event_model.dart';

/// Implementation of EventRepository with online/offline sync strategy
/// Prioritizes remote data when online, falls back to cache when offline
class EventRepositoryImpl implements EventRepository {
  final EventRemoteDataSource remoteDataSource;
  final ConnectivityService connectivityService;

  EventRepositoryImpl({
    required this.remoteDataSource,
    required this.connectivityService,
  });

  Future<bool> get isConnected async => await connectivityService.isConnected();

  @override
  Future<Either<Exception, List<Event>>> getEvents() async {
    try {
      if (await isConnected) {
        try {
          final List<EventModel> events = await remoteDataSource.getEvents();
          return Right(events);
        } catch (e) {
          return Left(Exception(e.toString()));
        }
      } else {
        // Offline: Return empty list or error (Token-First app doesn't cache)
        return const Right([]);
      }
    } on Exception catch (e) {
      return Left(e);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, Event>> getEventById(int id) async {
    try {
      if (await isConnected) {
        final EventModel event = await remoteDataSource.getEventById(id);
        return Right(event);
      } else {
        return Left(Exception("Fitur ini tidak tersedia dalam mode offline"));
      }
    } on Exception catch (e) {
      return Left(e);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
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
  }) async {
    if (!await isConnected) {
      return Left(Exception("Fitur ini tidak tersedia dalam mode offline"));
    }
    try {
      await remoteDataSource.joinEvent(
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
      return const Right(null);
    } on Exception catch (e) {
      return Left(e);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }

  @override
  Future<Either<Exception, Event?>> getEventByToken(String token) async {
    if (!await isConnected) {
      return Left(Exception("Fitur ini tidak tersedia dalam mode offline"));
    }
    try {
      final event = await remoteDataSource.getEventByToken(token);
      return Right(event);
    } on Exception catch (e) {
      return Left(e);
    } catch (e) {
      return Left(Exception(e.toString()));
    }
  }
}
