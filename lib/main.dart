import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// ==============================================================================
// Core Services & Connectivity
// ==============================================================================
import 'core/services/connectivity_service.dart';
import 'core/connectivity/presentation/bloc/connectivity_bloc.dart';
import 'core/connectivity/presentation/bloc/connectivity_event.dart';

// ==============================================================================
// Auth Feature - Data, Domain, Presentation
// ==============================================================================
import 'core/theme/app_theme.dart';
import 'core/navigation/main_navigation_wrapper.dart';
import 'features/auth/data/data_source/auth_local_data_source.dart';
import 'features/auth/data/data_source/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecase/check_auth_status.dart';
import 'features/auth/domain/usecase/get_cached_user.dart';
import 'features/auth/domain/usecase/login_user.dart';
import 'features/auth/domain/usecase/logout_user.dart';
import 'features/auth/domain/usecase/register_user.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/login_page.dart';

// ==============================================================================
// Event Feature - Data, Domain, Presentation
// ==============================================================================
import 'features/event/data/data_source/event_remote_data_source.dart';
import 'features/event/data/repositories/event_repository_impl.dart';
import 'features/event/domain/usecase/get_events.dart';
import 'features/event/domain/usecase/get_event_by_id.dart';

import 'features/event/domain/usecase/join_event.dart';
import 'features/event/domain/usecase/verify_event_token.dart';
import 'features/event/presentation/bloc/event_bloc.dart';
import 'features/event/presentation/bloc/event_event.dart';

import 'core/services/face_recognition_service.dart';
import 'core/services/qr_code_service.dart';

// ==============================================================================
// Account Feature - Data, Domain, Presentation
// ==============================================================================
import 'features/account/data/data_source/account_remote_data_source.dart';
import 'features/account/data/repositories/account_repository_impl.dart';
import 'features/account/domain/usecase/get_user_profile.dart';
import 'features/account/domain/usecase/update_user_profile.dart';
import 'features/account/domain/usecase/change_password.dart';
import 'features/account/presentation/bloc/account_bloc.dart';

// ==============================================================================
// Local Data Sources (Removed)
// ==============================================================================
// import 'core/database/database_helper.dart';
// import 'features/event/data/data_source/event_local_data_source.dart';
// import 'features/guest/data/data_source/guest_local_data_source.dart';
// import 'features/checkin/data/data_source/checkin_local_data_source.dart';

// ==============================================================================
// Repository Interfaces
// ==============================================================================
import 'features/event/domain/repositories/event_repository.dart';

// ==============================================================================
// Sync Feature - Background Data Synchronization
// ==============================================================================
// import 'core/sync/presentation/bloc/sync_bloc.dart';
// import 'core/sync/presentation/bloc/sync_event.dart';

/// Application entry point
/// Initializes dependencies and starts the Flutter app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Configure system UI overlay (status bar)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // ============================================================================
  // External Dependencies Initialization
  // ============================================================================
  final sharedPreferences = await SharedPreferences.getInstance();
  final httpClient = http.Client();
  final connectivityService = ConnectivityServiceImpl();
  // final databaseHelper = DatabaseHelper.instance; // REMOVED

  // Debug: Print database contents for inspection
  // debugPrintTable();

  // ============================================================================
  // Auth Data Layer Initialization
  // ============================================================================
  final authRemoteDataSource = AuthRemoteDataSourceImpl(client: httpClient);
  final authLocalDataSource = AuthLocalDataSourceImpl(
    sharedPreferences: sharedPreferences,
  );

  // Auth repository implementation
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    localDataSource: authLocalDataSource,
  );

  // ============================================================================
  // Event Data Layer Initialization
  // ============================================================================
  final eventRemoteDataSource = EventRemoteDataSourceImpl(
    client: httpClient,
    sharedPreferences: sharedPreferences,
  );
  // final eventLocalDataSource = EventLocalDataSourceImpl(...) // REMOVED

  final eventRepository = EventRepositoryImpl(
    remoteDataSource: eventRemoteDataSource,
    // localDataSource: eventLocalDataSource, // REMOVED
    connectivityService: connectivityService,
  );

  // Face Recognition Service
  final faceRecognitionService = FaceRecognitionService();

  // QR Code Service
  final qrCodeService = QrCodeService(
    client: httpClient,
    sharedPreferences: sharedPreferences,
    connectivityService: connectivityService,
  );

  // ============================================================================
  // Account Data Layer Initialization
  // ============================================================================
  final accountRemoteDataSource = AccountRemoteDataSourceImpl(
    client: httpClient,
    sharedPreferences: sharedPreferences,
  );

  final accountRepository = AccountRepositoryImpl(
    remoteDataSource: accountRemoteDataSource,
  );

  // ============================================================================
  // Domain Layer - Use Cases Initialization
  // ============================================================================
  // Auth UseCases
  final loginUser = LoginUser(authRepository);
  final registerUser = RegisterUser(authRepository);
  final checkAuthStatus = CheckAuthStatus(authRepository);
  final getCachedUser = GetCachedUser(authRepository);
  final logoutUser = LogoutUser(authRepository);

  // Event UseCases
  final getEvents = GetEvents(eventRepository);
  final getEventById = GetEventById(eventRepository);

  final joinEvent = JoinEvent(eventRepository);
  final verifyEventToken = VerifyEventToken(eventRepository);

  // Checkin UseCases
  // final scanQRCodeUseCase = ScanQRCodeUseCase(repository: checkinRepository);
  // final manualCheckinUseCase = ManualCheckinUseCase(
  //   repository: checkinRepository,
  // );
  // final faceRecognitionCheckinUseCase = FaceRecognitionCheckinUseCase(
  //   repository: checkinRepository,
  // );
  // final searchParticipantsUseCase = SearchParticipantsUseCase(
  //   repository: checkinRepository,
  // );
  // final getAttendanceStreamUseCase = GetAttendanceStreamUseCase(
  //   checkinRepository,
  // );

  // Account UseCases
  final getUserProfile = GetUserProfile(accountRepository);
  final updateUserProfile = UpdateUserProfile(repository: accountRepository);
  final changePassword = ChangePassword(repository: accountRepository);

  runApp(
    MultiRepositoryProvider(
      providers: [
        // RepositoryProvider<GetAttendanceStreamUseCase>(
        //   create: (context) => getAttendanceStreamUseCase,
        // ),
        RepositoryProvider<ConnectivityService>(
          create: (context) => connectivityService,
        ),
        RepositoryProvider<QrCodeService>(create: (context) => qrCodeService),
      ],
      child: MyApp(
        loginUser: loginUser,
        registerUser: registerUser,
        checkAuthStatus: checkAuthStatus,
        getCachedUser: getCachedUser,
        logoutUser: logoutUser,
        getEvents: getEvents,
        getEventById: getEventById,
        joinEvent: joinEvent,
        verifyEventToken: verifyEventToken,
        faceRecognitionService: faceRecognitionService,
        getUserProfile: getUserProfile,
        updateUserProfile: updateUserProfile,
        changePassword: changePassword,
        connectivityService: connectivityService,
        eventRepository: eventRepository,
      ),
    ),
  );
}

/// Main application widget with dependency injection
/// Provides all use cases and repositories to the widget tree
class MyApp extends StatelessWidget {
  // Auth use cases
  final LoginUser loginUser;
  final RegisterUser registerUser;
  final CheckAuthStatus checkAuthStatus;
  final GetCachedUser getCachedUser;
  final LogoutUser logoutUser;
  // Event use cases
  final GetEvents getEvents;
  final GetEventById getEventById;
  final JoinEvent joinEvent;
  final VerifyEventToken verifyEventToken;
  final FaceRecognitionService faceRecognitionService;
  // Account use cases
  final GetUserProfile getUserProfile;
  final UpdateUserProfile updateUserProfile;
  final ChangePassword changePassword;
  // Core services and repositories
  final ConnectivityService connectivityService;
  final EventRepository eventRepository;

  const MyApp({
    super.key,
    required this.loginUser,
    required this.registerUser,
    required this.checkAuthStatus,
    required this.getCachedUser,
    required this.logoutUser,
    required this.getEvents,
    required this.getEventById,
    required this.joinEvent,
    required this.verifyEventToken,
    required this.faceRecognitionService,
    required this.getUserProfile,
    required this.updateUserProfile,
    required this.changePassword,
    required this.connectivityService,
    required this.eventRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(
            loginUser: loginUser,
            registerUser: registerUser,
            checkAuthStatus: checkAuthStatus,
            getCachedUser: getCachedUser,
            logoutUser: logoutUser,
          )..add(AppStarted()),
        ),
        BlocProvider<EventBloc>(
          create: (context) => EventBloc(
            getEvents: getEvents,
            getEventById: getEventById,
            joinEvent: joinEvent,
            verifyEventToken: verifyEventToken,
            faceRecognitionService: faceRecognitionService,
          ),
        ),

        BlocProvider<AccountBloc>(
          create: (context) => AccountBloc(
            getUserProfile: getUserProfile,
            updateUserProfile: updateUserProfile,
            changePassword: changePassword,
          ),
        ),
        BlocProvider<ConnectivityBloc>(
          create: (context) =>
              ConnectivityBloc(connectivityService: connectivityService)
                ..add(ConnectivityStarted()),
        ),
      ],
      child: MaterialApp(
        title: 'EventPass Mobile',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

/// Authentication wrapper that handles routing based on auth state
/// Navigates to login or main app based on authentication status
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Clear cached data on logout
        if (state is AuthUnauthenticated) {
          context.read<EventBloc>().add(ClearEvents());
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            return MainNavigationWrapper();
          } else {
            return const LoginPage();
          }
        },
      ),
    );
  }
}
