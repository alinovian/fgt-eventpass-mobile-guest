import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecase/get_events.dart';
import '../../domain/usecase/get_event_by_id.dart';

import '../../domain/usecase/join_event.dart';
import '../../domain/usecase/verify_event_token.dart';
import '../../../../core/services/face_recognition_service.dart';
import 'event_event.dart';
import 'event_state.dart';

/// BLoC for managing event state and operations
/// Handles CRUD operations and state transitions for events
class EventBloc extends Bloc<EventEvent, EventState> {
  final GetEvents getEvents;
  final GetEventById getEventById;

  final JoinEvent joinEvent;
  final VerifyEventToken verifyEventToken;
  final FaceRecognitionService faceRecognitionService;

  EventBloc({
    required this.getEvents,
    required this.getEventById,

    required this.joinEvent,
    required this.verifyEventToken,
    required this.faceRecognitionService,
  }) : super(EventInitial()) {
    on<LoadEvents>(_onLoadEvents);
    on<LoadEventById>(_onLoadEventById);

    on<RefreshEvents>(_onRefreshEvents);
    on<ClearEvents>(_onClearEvents);
    on<JoinEventRequested>(_onJoinEventRequested);
    on<VerifyToken>(_onVerifyToken);
    on<ProcessFaceImage>(_onProcessFaceImage);
  }

  Future<void> _onLoadEvents(LoadEvents event, Emitter<EventState> emit) async {
    emit(EventLoading());

    final result = await getEvents();
    result.fold(
      (exception) {
        if (exception.toString().contains('Authentication failed')) {
          emit(
            const EventError(message: 'Session expired. Please login again.'),
          );
        } else {
          emit(EventError(message: exception.toString()));
        }
      },
      (events) {
        emit(EventLoaded(events: events));
      },
    );
  }

  Future<void> _onLoadEventById(
    LoadEventById event,
    Emitter<EventState> emit,
  ) async {
    emit(EventDetailLoading());

    final result = await getEventById(event.id);
    result.fold(
      (exception) => emit(EventError(message: exception.toString())),
      (eventDetail) => emit(EventDetailLoaded(event: eventDetail)),
    );
  }

  Future<void> _onRefreshEvents(
    RefreshEvents event,
    Emitter<EventState> emit,
  ) async {
    // Don't emit loading state for refresh to avoid UI flicker
    final result = await getEvents();
    result.fold(
      (exception) => emit(EventError(message: exception.toString())),
      (events) => emit(EventLoaded(events: events)),
    );
  }

  void _onClearEvents(ClearEvents event, Emitter<EventState> emit) {
    emit(EventInitial());
  }

  Future<void> _onJoinEventRequested(
    JoinEventRequested event,
    Emitter<EventState> emit,
  ) async {
    emit(EventJoining());

    final result = await joinEvent(
      token: event.token,
      fullName: event.fullName,
      email: event.email,
      phone: event.phone,
      affiliation: event.affiliation,
      photo: event.photo,
      userID: event.userID,
      faceEmbedding: event.faceEmbedding,
      categoryId: event.categoryId,
    );

    result.fold(
      (exception) => emit(EventError(message: exception.toString())),
      (_) {
        emit(EventJoined());
        add(LoadEvents());
      },
    );
  }

  Future<void> _onVerifyToken(
    VerifyToken event,
    Emitter<EventState> emit,
  ) async {
    emit(TokenVerificationLoading());

    final result = await verifyEventToken(event.token);
    result.fold(
      (exception) =>
          emit(TokenVerificationFailed(message: exception.toString())),
      (eventResult) {
        if (eventResult != null) {
          emit(TokenVerified(event: eventResult));
        } else {
          emit(
            const TokenVerificationFailed(
              message: 'Token acara tidak valid / Acara tidak ditemukan',
            ),
          );
        }
      },
    );
  }

  Future<void> _onProcessFaceImage(
    ProcessFaceImage event,
    Emitter<EventState> emit,
  ) async {
    emit(FaceProcessing());

    try {
      // Validate face first
      final isValidFace = await faceRecognitionService
          .validateFaceForRegistration(event.imageFile);

      if (!isValidFace) {
        emit(
          const FaceProcessingError(
            message: 'Foto wajah tidak terdeteksi dengan baik.',
          ),
        );
        return;
      }

      // Extract face embedding
      final faceEmbedding = await faceRecognitionService
          .processFaceAndGenerateEmbedding(event.imageFile);

      emit(FaceProcessed(faceEmbedding: faceEmbedding, isValidFace: true));
    } catch (e) {
      emit(FaceProcessingError(message: 'Pemrosesan wajah gagal: $e'));
    }
  }
}
