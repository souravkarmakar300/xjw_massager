import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/presentation/providers/bookings_provider.dart';
import '../../../bookings/domain/models/booking_model.dart';
import '../../../bookings/data/bookings_repository.dart';
import '../../../bookings/presentation/widgets/booking_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final practitioner = authState.practitioner;
    final bookingsAsync = ref.watch(bookingsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(practitioner?.firstname ?? ''),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                'Active Appointments',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: bookingsAsync.when(
                data: (bookings) {
                  final activeBookings = bookings.where((b) {
                    return b.status != 'Cancelled' && b.status != 'Completed';
                  }).toList();

                  activeBookings.sort((a, b) {
                    try {
                      final dateA = DateFormat("yyyy-MM-dd").parse(a.bdate);
                      final dateB = DateFormat("yyyy-MM-dd").parse(b.bdate);
                      return dateA.compareTo(dateB);
                    } catch (e) {
                      return a.bdate.compareTo(b.bdate);
                    }
                  });

                  final pendingCount = activeBookings.where((b) => b.status == 'Pending').length;
                  final confirmedCount = activeBookings.where((b) => b.status == 'Confirmed' || b.status == 'Approved').length;
                  final completedCount = bookings.where((b) => b.status == 'Completed').length;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        child: Row(
                          children: [
                            _buildStatCard('Pending', pendingCount, Colors.orange),
                            const SizedBox(width: 12),
                            _buildStatCard('Confirmed', confirmedCount, AppColors.primary),
                            const SizedBox(width: 12),
                            _buildStatCard('Completed', completedCount, Colors.green),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: activeBookings.isEmpty
                            ? const Center(child: Text('No appointments today!'))
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                                itemCount: activeBookings.length,
                                itemBuilder: (context, index) {
                                  return BookingCard(booking: activeBookings[index]);
                                },
                              ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading bookings: $error'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good Morning,',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, BookingModel booking, String newStatus) async {
    try {
      final repository = ref.read(bookingsRepositoryProvider);
      final success = await repository.updateBookingStatus(booking.id.toString(), newStatus);
      if (success && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $newStatus')));
        ref.invalidate(bookingsProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update status: $e')));
      }
    }
  }
}
