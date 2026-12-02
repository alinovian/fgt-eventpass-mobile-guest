import 'dart:io';
import 'package:equatable/equatable.dart';

abstract class EventEvent extends Equatable {
  const EventEvent();

  @override
  List<Object?> get props => [];
}

class LoadEvents extends EventEvent {}

/// Event to load a specific event by ID
class LoadEventById extends EventEvent {
  final int id;

  const LoadEventById({required this.id});

  @override
  List<Object> get props => [id];
}

/// Event to refresh the event list
class RefreshEvents extends EventEvent {}

/// Event to clear all event data from state
class ClearEvents extends EventEvent {}

/// Event to process face image
class ProcessFaceImage extends EventEvent {
  final File imageFile;

  const ProcessFaceImage({required this.imageFile});

  @override
  List<Object> get props => [imageFile];
}

class JoinEventRequested extends EventEvent {
  final String token;
  final String fullName;
  final String email;
  final String phone;
  final String affiliation;
  final File photo;
  final int userID;
  final String? faceEmbedding;
  final int? categoryId;

  const JoinEventRequested({
    required this.token,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.affiliation,
    required this.photo,
    required this.userID,
    this.faceEmbedding,
    this.categoryId,
  });

  @override
  List<Object?> get props => [
    token,
    fullName,
    email,
    phone,
    affiliation,
    photo,
    userID,
    faceEmbedding,
    categoryId,
  ];
}

class VerifyToken extends EventEvent {
  final String token;

  const VerifyToken({required this.token});

  @override
  List<Object> get props => [token];
}
