import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/event.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/qr_code_service.dart';
import '../bloc/event_bloc.dart';
import '../bloc/event_event.dart';
import '../../../../core/widgets/app_status_bar.dart';

/// Ticket Detail Page
/// Displays participant's ticket information including QR code
class TicketDetailPage extends StatelessWidget {
  final Event event;

  const TicketDetailPage({super.key, required this.event});

  String _formatDate(String date) {
    try {
      final DateTime parsedDate = DateTime.parse(date);
      final List<String> months = [
        '',
        'Januari',
        'Februari',
        'Maret',
        'April',
        'Mei',
        'Juni',
        'Juli',
        'Agustus',
        'September',
        'Oktober',
        'November',
        'Desember',
      ];
      return '${parsedDate.day} ${months[parsedDate.month]} ${parsedDate.year}';
    } catch (e) {
      return date;
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      final DateTime parsed = DateTime.parse(dateTime);
      return '${parsed.day}/${parsed.month}/${parsed.year} ${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = event.ticket;

    return AppStatusBar(
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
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
                        onPressed: () => Navigator.pop(context),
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
                            'Detail Tiket',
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

              // Content
              Expanded(
                child: ticket == null
                    ? const Center(child: Text('Tiket tidak ditemukan'))
                    : RefreshIndicator(
                        onRefresh: () async {
                          context.read<EventBloc>().add(LoadEvents());
                          // Wait a bit for the refresh animation
                          await Future.delayed(
                            const Duration(milliseconds: 500),
                          );
                        },
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              // QR Code Section
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.07),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    QrImageView(
                                      data: ticket.qrcode,
                                      version: QrVersions.auto,
                                      size: 200.0,
                                      backgroundColor: Colors.white,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      ticket.qrcode,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Download QR Code Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    try {
                                      final qrCodeService = context
                                          .read<QrCodeService>();

                                      // Generate QR code image directly from ticket data
                                      final imageBytes = await qrCodeService
                                          .generateQrWithLabel(
                                            qrData: ticket.qrcode,
                                            guestName: ticket.guestName,
                                            qrCode: ticket.qrcode,
                                          );

                                      // Show share dialog with save and share options
                                      if (context.mounted) {
                                        await showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (bottomSheetContext) => Container(
                                            margin: const EdgeInsets.only(
                                              top: 100,
                                            ),
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(20),
                                                topRight: Radius.circular(20),
                                              ),
                                            ),
                                            padding: const EdgeInsets.all(24),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                // Handle bar
                                                Container(
                                                  width: 40,
                                                  height: 4,
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[300],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2,
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(height: 16),
                                                // Save button
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: ElevatedButton.icon(
                                                    onPressed: () async {
                                                      Navigator.pop(bottomSheetContext);
                                                      try {
                                                        // Use private method via reflection workaround
                                                        // Since we can't access private methods, we'll use downloadIndividualQr
                                                        // but it will handle the save internally
                                                        await qrCodeService
                                                            .downloadIndividualQr(
                                                              context: context,
                                                              guestId:
                                                                  ticket.id,
                                                              guestName: ticket
                                                                  .guestName,
                                                              activeEventId:
                                                                  event.id,
                                                              eventName:
                                                                  event.name,
                                                              showShareDialog:
                                                                  false,
                                                            );
                                                        // Show success snackbar
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            const SnackBar(
                                                              content: Text(
                                                                'QR Code berhasil disimpan ke folder EventPass!',
                                                              ),
                                                              backgroundColor:
                                                                  Colors.green,
                                                            ),
                                                          );
                                                        }
                                                      } catch (e) {
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Error: ${e.toString()}',
                                                              ),
                                                              backgroundColor:
                                                                  Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    },
                                                    icon: const Icon(
                                                      Icons.download,
                                                      size: 20,
                                                    ),
                                                    label: const Text(
                                                      'Simpan ke Perangkat',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    style: ElevatedButton.styleFrom(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 16,
                                                          ),
                                                      backgroundColor:
                                                          AppColors.primary,
                                                      foregroundColor:
                                                          Colors.white,
                                                      elevation: 0,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 12),
                                                // Share button
                                                SizedBox(
                                                  width: double.infinity,
                                                  child: OutlinedButton.icon(
                                                    onPressed: () async {
                                                      Navigator.pop(bottomSheetContext);
                                                      try {
                                                        // Import required for share
                                                        final directory =
                                                            await getTemporaryDirectory();
                                                        final safeGuestName = ticket
                                                            .guestName
                                                            .replaceAll(
                                                              RegExp(
                                                                r'[^a-zA-Z0-9 ]',
                                                              ),
                                                              '',
                                                            )
                                                            .trim()
                                                            .replaceAll(
                                                              RegExp(r'\\s+'),
                                                              '_',
                                                            );
                                                        final safeQrCode = ticket
                                                            .qrcode
                                                            .replaceAll(
                                                              RegExp(
                                                                r'[^a-zA-Z0-9\\-]',
                                                              ),
                                                              '',
                                                            );
                                                        final fileName =
                                                            '${safeGuestName}_-_$safeQrCode.png';

                                                        final file = File(
                                                          '${directory.path}/$fileName',
                                                        );
                                                        await file.writeAsBytes(
                                                          imageBytes,
                                                        );

                                                        await Share.shareXFiles(
                                                          [XFile(file.path)],
                                                          text:
                                                              'QR Code untuk ${ticket.guestName}',
                                                        );
                                                        // Show success snackbar for share
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            const SnackBar(
                                                              content: Text(
                                                                'QR Code berhasil dibagikan!',
                                                              ),
                                                              backgroundColor:
                                                                  Colors.green,
                                                            ),
                                                          );
                                                        }
                                                      } catch (e) {
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(
                                                            context,
                                                          ).showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                'Error: ${e.toString()}',
                                                              ),
                                                              backgroundColor:
                                                                  Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    },
                                                    icon: const Icon(
                                                      Icons.share,
                                                      size: 20,
                                                    ),
                                                    label: const Text(
                                                      'Bagikan',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                    style: OutlinedButton.styleFrom(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            vertical: 16,
                                                          ),
                                                      foregroundColor:
                                                          AppColors.primary,
                                                      side: const BorderSide(
                                                        color:
                                                            AppColors.primary,
                                                        width: 1.5,
                                                      ),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height:
                                                      MediaQuery.of(
                                                        bottomSheetContext,
                                                      ).padding.bottom +
                                                      16,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Error: ${e.toString()}',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(Icons.download, size: 20),
                                  label: const Text(
                                    'Download QR Code',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Ticket Information
                              _buildInfoCard(
                                title: 'Informasi Tiket',
                                items: [
                                  _InfoItem('Nama', ticket.guestName),
                                  _InfoItem('Kategori', ticket.categoryName),
                                  _InfoItem(
                                    'Instansi/Jabatan',
                                    ticket.affiliation.trim().isNotEmpty
                                        ? ticket.affiliation
                                        : '-',
                                  ),
                                  _InfoItem(
                                    'Email',
                                    ticket.email.trim().isNotEmpty
                                        ? ticket.email
                                        : '-',
                                  ),
                                  _InfoItem(
                                    'No. HP',
                                    ticket.phone.trim().isNotEmpty
                                        ? ticket.phone
                                        : '-',
                                  ),
                                  _InfoItem(
                                    'Status',
                                    ticket.hasAttended
                                        ? 'Sudah Hadir'
                                        : 'Belum Hadir',
                                  ),
                                  if (ticket.attendedAt != null)
                                    _InfoItem(
                                      'Waktu Check-in',
                                      _formatDateTime(ticket.attendedAt!),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              // Event Information
                              _buildInfoCard(
                                title: 'Detail Event',
                                items: [
                                  _InfoItem('Nama Event', event.name),
                                  _InfoItem('Tanggal', _formatDate(event.date)),
                                  _InfoItem('Waktu', event.time),
                                  _InfoItem('Lokasi', event.location),
                                  _InfoItem(
                                    'Deskripsi',
                                    event.description.isNotEmpty
                                        ? event.description
                                        : '-',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({required String title, required List<Widget> items}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...items,
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
