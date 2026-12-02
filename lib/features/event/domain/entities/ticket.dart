import 'package:equatable/equatable.dart';

/// Ticket entity representing a participant's ticket for an event
/// Contains ticket information including QR code and attendance status
class Ticket extends Equatable {
  final int id;
  final String qrcode;
  final String status;
  final String categoryName;
  final String guestName;
  final String email;
  final String phone;
  final String affiliation;
  final String? attendedAt;

  const Ticket({
    required this.id,
    required this.qrcode,
    required this.status,
    required this.categoryName,
    required this.guestName,
    required this.email,
    required this.phone,
    required this.affiliation,
    this.attendedAt,
  });

  bool get isPending => status == 'pending';
  bool get isValidated => status != 'pending';
  bool get hasAttended => attendedAt != null;

  @override
  List<Object?> get props => [
    id,
    qrcode,
    status,
    categoryName,
    guestName,
    email,
    phone,
    affiliation,
    attendedAt,
  ];
}
