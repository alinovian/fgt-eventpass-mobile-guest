import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/event_bloc.dart';
import '../bloc/event_event.dart';
import '../bloc/event_state.dart';

import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/event.dart';
import '../../../../core/widgets/animated_popup_dialog.dart';

import 'event_detail_page.dart';
import 'event_registration_page.dart';

class JoinEventPage extends StatefulWidget {
  final String eventToken;

  const JoinEventPage({super.key, required this.eventToken});

  @override
  State<JoinEventPage> createState() => _JoinEventPageState();
}

class _JoinEventPageState extends State<JoinEventPage> {
  // State
  Event? _verifiedEvent;
  bool _isRegistrationMode = false;

  // User Info from Auth
  int _userID = 0;
  String _initialName = '';
  String _initialEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _startVerification();
  }

  void _loadUserData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _initialName = authState.user.fullName;
      _initialEmail = authState.user.email;
      _userID = int.tryParse(authState.user.id ?? '0') ?? 0;
    }
  }

  void _startVerification() {
    context.read<EventBloc>().add(VerifyToken(token: widget.eventToken));
  }

  void _handleRegistration(RegistrationData data) {
    context.read<EventBloc>().add(
      JoinEventRequested(
        token: widget.eventToken,
        fullName: data.fullName,
        email: data.email,
        phone: data.phone,
        affiliation: data.affiliation,
        photo: data.photo,
        userID: data.userID,
        faceEmbedding: data.faceEmbedding,
        categoryId: 2, // Default to Reguler
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    Navigator.of(context)
        .push(
          HeroDialogRoute(
            barrierDismissible: false,
            builder: (context) {
              return AnimatedSuccessDialog(
                heroTag: 'error_popup',
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: const EdgeInsets.symmetric(
                        horizontal: 40.0,
                        vertical: 24.0,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Hero(
                                tag: 'error_popup',
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 30,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Gagal',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border(
                                    left: BorderSide(
                                      color: AppColors.error,
                                      width: 4,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[600],
                                    height: 1.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: const Text(
                                    'Kembali',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        )
        .then((_) {
          if (mounted) {
            Navigator.of(context).pop();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EventBloc, EventState>(
      listener: (context, state) {
        if (state is EventJoined) {
          // Pop back to dashboard (first route) and let it handle the reload
          Navigator.of(context).popUntil((route) => route.isFirst);

          // Show success message on dashboard after navigation completes
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Berhasil bergabung ke acara!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else if (state is TokenVerificationFailed) {
          _showErrorDialog(context, state.message);
        } else if (state is EventError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        if (state is TokenVerificationLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is TokenVerified) {
          _verifiedEvent = state.event;
        }

        // Keep showing content if we have verified event
        if (_verifiedEvent != null) {
          if (_isRegistrationMode) {
            return EventRegistrationView(
              event: _verifiedEvent,
              eventToken: widget.eventToken,
              isJoining: state is EventJoining,
              userID: _userID,
              initialName: _initialName,
              initialEmail: _initialEmail,
              onCancel: () {
                setState(() {
                  _isRegistrationMode = false;
                });
              },
              onRegister: _handleRegistration,
            );
          } else {
            return EventDetailView(
              event: _verifiedEvent!,
              onRegister: () {
                setState(() {
                  _isRegistrationMode = true;
                });
              },
              onCancel: () {
                Navigator.pop(context);
              },
            );
          }
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
