import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/booking_model.dart';
import '../providers/bookings_provider.dart';
import '../../data/bookings_repository.dart';

class BookingDetailsScreen extends ConsumerWidget {
  final BookingModel booking;

  const BookingDetailsScreen({super.key, required this.booking});

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, String newStatus) async {
    try {
      final repository = ref.read(bookingsRepositoryProvider);
      final success = await repository.updateBookingStatus(booking.id.toString(), newStatus);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $newStatus')));
        ref.invalidate(bookingsProvider);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    DateTime? bdate;
    try {
      bdate = DateFormat("yyyy-MM-dd").parse(booking.bdate);
    } catch (e) {
      // Ignore
    }

    final String clientName = booking.bookingFor == 'Myself' 
        ? '${booking.uname} (Myself)' 
        : '${booking.recipient} (Recipient)';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text('Booking Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Invoice #${booking.invoiceId}',
                  style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(booking.status).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    booking.status.toUpperCase(),
                    style: TextStyle(
                      color: _getStatusColor(booking.status),
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Service Details
            _buildSection(
              title: 'Service Information',
              icon: Icons.spa_outlined,
              children: [
                _buildDetailRow('Service', booking.service, isBold: true),
                _buildDetailRow('Date', bdate != null ? DateFormat('MMMM dd, yyyy').format(bdate) : booking.bdate),
                _buildDetailRow('Time', booking.timeslot),
                _buildDetailRow('Duration', booking.duration),
              ],
            ),
            
            const SizedBox(height: 24),

            // Client Details
            _buildSection(
              title: 'Client Information',
              icon: Icons.person_outline,
              children: [
                _buildDetailRow('Name', clientName),
                if (booking.note.isNotEmpty && booking.note != 'null') 
                  _buildDetailRow('Note', booking.note),
              ],
            ),
            
            const SizedBox(height: 24),

            // Location
            _buildSection(
              title: 'Location',
              icon: Icons.location_on_outlined,
              children: [
                if (booking.address.isNotEmpty && booking.address != 'null')
                  Text(
                    booking.address,
                    style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.5),
                  )
                else
                  const Text('No address provided', style: TextStyle(color: Colors.grey)),
              ],
            ),

            const SizedBox(height: 24),

            // Payment Breakdown
            _buildSection(
              title: 'Payment Breakdown',
              icon: Icons.payment_outlined,
              children: [
                _buildDetailRow('Service Charge', '\$${booking.scharge}'),
                _buildDetailRow('Travel Fee', '\$${booking.tfee}'),
                const Divider(),
                _buildDetailRow('Total', '\$${booking.total}', isBold: true, color: AppColors.primary),
                _buildDetailRow('Payment Status', booking.paymentStatus, 
                    color: booking.paymentStatus == 'Paid' ? Colors.green : Colors.orange),
              ],
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: _buildActionButtons(context, ref),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    if (booking.status != 'Pending' && booking.status != 'Confirmed' && booking.status != 'Approved') {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (booking.status == 'Pending')
            Expanded(
              child: ElevatedButton(
                onPressed: () => _updateStatus(context, ref, 'Confirmed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Confirm', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          if (booking.status == 'Pending') const SizedBox(width: 12),
          if (booking.status == 'Confirmed' || booking.status == 'Approved')
            Expanded(
              child: ElevatedButton(
                onPressed: () => _updateStatus(context, ref, 'Completed'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Complete', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: () => _updateStatus(context, ref, 'Cancelled'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.black.withValues(alpha: 0.03)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              fontSize: isBold ? 16 : 14,
              color: color ?? Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'Completed': return Colors.green;
      case 'Cancelled': return Colors.red;
      default: return AppColors.primary;
    }
  }
}
