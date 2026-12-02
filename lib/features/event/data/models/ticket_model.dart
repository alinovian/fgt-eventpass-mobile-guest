import '../../domain/entities/ticket.dart';

/// Data model for Ticket entity
/// Handles JSON serialization for ticket data
class TicketModel extends Ticket {
  const TicketModel({
    required super.id,
    required super.qrcode,
    required super.status,
    required super.categoryName,
    required super.guestName,
    required super.email,
    required super.phone,
    required super.affiliation,
    super.attendedAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: int.parse(json['id'].toString()),
      qrcode: json['qrcode'] ?? '',
      status: json['status'] ?? 'pending',
      categoryName: json['categoryName'] ?? 'Reguler',
      guestName: json['guestName'] ?? '',
      email: json['email'] ?? '-',
      phone: json['phone'] ?? '-',
      affiliation: json['affiliation'] ?? '-',
      attendedAt: json['attendedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'qrcode': qrcode,
      'status': status,
      'categoryName': categoryName,
      'guestName': guestName,
      'email': email,
      'phone': phone,
      'affiliation': affiliation,
      'attendedAt': attendedAt,
    };
  }
}
