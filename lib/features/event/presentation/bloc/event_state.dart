import 'package:equatable/equatable.dart';
import '../../domain/entities/event.dart';

abstract class EventState extends Equatable {
  const EventState();

  @override
  List<Object> get props => [];
}

class EventInitial extends EventState {}

/// State when events are being loaded
class EventLoading extends EventState {}

/// State when events have been successfully loaded
class EventLoaded extends EventState {
  final List<Event> events;

  const EventLoaded({required this.events});

  @override
  List<Object> get props => [events];
}

/// State when an error occurs during event operations
class EventError extends EventState {
  final String message;

  const EventError({required this.message});

  @override
  List<Object> get props => [message];
}

/// State when a single event detail is being loaded
class EventDetailLoading extends EventState {}

/// State when a single event detail has been successfully loaded
class EventDetailLoaded extends EventState {
  final Event event;

  const EventDetailLoaded({required this.event});

  @override
  List<Object> get props => [event];
}

/// State when a user is joining an event
class EventJoining extends EventState {}

/// State when a user has successfully joined an event
class EventJoined extends EventState {
  const EventJoined();
}

class FaceProcessing extends EventState {}

class FaceProcessed extends EventState {
  final String faceEmbedding;
  final bool isValidFace;

  const FaceProcessed({required this.faceEmbedding, required this.isValidFace});

  @override
  List<Object> get props => [faceEmbedding, isValidFace];
}

class FaceProcessingError extends EventState {
  final String message;
  const FaceProcessingError({required this.message});
  @override
  List<Object> get props => [message];
}

class TokenVerificationLoading extends EventState {}

class TokenVerified extends EventState {
  final Event event;

  const TokenVerified({required this.event});

  @override
  List<Object> get props => [event];
}

class TokenVerificationFailed extends EventState {
  final String message;

  const TokenVerificationFailed({required this.message});

  @override
  List<Object> get props => [message];
}
