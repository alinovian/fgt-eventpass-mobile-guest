import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_status_bar.dart';
import '../../domain/entities/event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/face_capture_widget.dart';
import '../bloc/event_bloc.dart';
import '../bloc/event_event.dart';
import '../bloc/event_state.dart';

class RegistrationData {
  final String fullName;
  final String email;
  final String phone;
  final String affiliation;
  final File photo;
  final int userID;
  final String? faceEmbedding;

  RegistrationData({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.affiliation,
    required this.photo,
    required this.userID,
    this.faceEmbedding,
  });
}

class EventRegistrationView extends StatefulWidget {
  final Event? event;
  final String eventToken;
  final bool isJoining;
  final int userID;
  final String initialName;
  final String initialEmail;
  final VoidCallback onCancel;
  final Function(RegistrationData) onRegister;

  const EventRegistrationView({
    super.key,
    required this.event,
    required this.eventToken,
    required this.isJoining,
    required this.userID,
    required this.initialName,
    required this.initialEmail,
    required this.onCancel,
    required this.onRegister,
  });

  @override
  State<EventRegistrationView> createState() => _EventRegistrationViewState();
}

class _EventRegistrationViewState extends State<EventRegistrationView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _affiliationController;

  File? _selectedPhoto;
  String? _faceEmbedding;
  bool _isFaceProcessing = false;
  String? _photoError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _emailController = TextEditingController(text: widget.initialEmail);
    // User might want to edit these if they are pre-filled, so we just set initial text
    _phoneController = TextEditingController();
    _affiliationController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _affiliationController.dispose();
    super.dispose();
  }

  void _onImageSelected(File? image) {
    setState(() {
      _selectedPhoto = image;
      _faceEmbedding = null; // Reset embedding when image changes
      if (image != null) {
        _photoError = null;
        // Trigger face processing
        context.read<EventBloc>().add(ProcessFaceImage(imageFile: image));
      } else {
        context.read<EventBloc>().add(
          ClearEvents(),
        ); // Optional: clear state if needed, or just do nothing
      }
    });
  }

  void _submit() {
    bool isFormValid = _formKey.currentState!.validate();

    if (_selectedPhoto == null) {
      setState(() {
        _photoError = 'Foto wajib diupload';
      });
      isFormValid = false;
    } else if (_isFaceProcessing) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sedang memproses wajah, mohon tunggu...'),
        ),
      );
      return;
    } else {
      setState(() {
        _photoError = null;
      });
    }

    if (isFormValid) {
      widget.onRegister(
        RegistrationData(
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          affiliation: _affiliationController.text,
          photo: _selectedPhoto!,
          userID: widget.userID,
          faceEmbedding: _faceEmbedding,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppStatusBar(
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: BlocListener<EventBloc, EventState>(
          listener: (context, state) {
            if (state is FaceProcessing) {
              setState(() {
                _isFaceProcessing = true;
                _photoError = null;
              });
            } else if (state is FaceProcessed) {
              setState(() {
                _isFaceProcessing = false;
                _faceEmbedding = state.faceEmbedding;
                _photoError = null;
              });
            } else if (state is FaceProcessingError) {
              setState(() {
                _isFaceProcessing = false;
                _faceEmbedding = null;
                _photoError = state.message;
              });
            }
          },
          child: SafeArea(
            child: Column(
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  height: 56,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 2, right: 20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: widget.onCancel,
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.textPrimary,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Registrasi Peserta',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Content Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Event Info Card
                          if (widget.event != null)
                            Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey[200]!),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(
                                            0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.event,
                                          color: AppColors.primary,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.event!.name,
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .confirmation_number_outlined,
                                                  size: 14,
                                                  color: Colors.grey,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  widget.eventToken,
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.grey,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                          // Face Capture Widget (Top)
                          FaceCaptureWidget(
                            onImageSelected: _onImageSelected,
                            selectedImage: _selectedPhoto,
                            errorMessage: _photoError,
                            isLoading: _isFaceProcessing,
                          ),
                          const SizedBox(height: 24),

                          // Form Fields
                          const LabelField('NAMA LENGKAP'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _nameController,
                            enabled: !widget.isJoining,
                            decoration: _buildInputDecoration(
                              hint: 'Nama Lengkap',
                              icon: Icons.person_outline,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Nama wajib diisi' : null,
                          ),
                          const SizedBox(height: 20),

                          const LabelField('INSTANSI / JABATAN'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _affiliationController,
                            enabled: !widget.isJoining,
                            decoration: _buildInputDecoration(
                              hint: 'Contoh: Universitas A / Dosen',
                              icon: Icons.business,
                            ),
                            validator: (value) =>
                                value!.isEmpty ? 'Afiliasi wajib diisi' : null,
                          ),
                          const SizedBox(height: 20),

                          const LabelField('EMAIL'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _emailController,
                            enabled: !widget.isJoining,
                            decoration: _buildInputDecoration(
                              hint: 'contoh@email.com',
                              icon: Icons.email_outlined,
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) =>
                                value!.isEmpty ? 'Email wajib diisi' : null,
                          ),
                          const SizedBox(height: 20),

                          const LabelField('NO. HP'),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _phoneController,
                            enabled: !widget.isJoining,
                            decoration: _buildInputDecoration(
                              hint: '08xxxxxxxxxx',
                              icon: Icons.phone_android,
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (value) => value!.isEmpty
                                ? 'Nomor telepon wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 32),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: widget.isJoining ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor: Colors.grey[300],
                                disabledForegroundColor: Colors.grey[600],
                                minimumSize: const Size(double.infinity, 48),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: widget.isJoining
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : const Text(
                                      'Gabung Acara',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 16),
      prefixIcon: Icon(icon, color: Colors.grey[500], size: 20),
      filled: true,
      fillColor: widget.isJoining ? Colors.grey[100] : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}

class LabelField extends StatelessWidget {
  final String text;
  final bool optional;
  const LabelField(this.text, {super.key, this.optional = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      optional ? '$text (OPSIONAL)' : text,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.bold,
        color: Colors.grey[600],
        letterSpacing: 0.5,
      ),
    );
  }
}
