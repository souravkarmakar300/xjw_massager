import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/bookings_provider.dart';
import '../../domain/models/booking_model.dart';
import '../widgets/booking_card.dart';

class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingsProvider);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        appBar: AppBar(
          title: const Text('All Bookings'),
          backgroundColor: Colors.white,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          bottom: const TabBar(
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: 'All'),
              Tab(text: 'Pending'),
              Tab(text: 'Confirmed'),
              Tab(text: 'Completed'),
            ],
          ),
        ),
        body: bookingsAsync.when(
          data: (bookings) {
            if (bookings.isEmpty) {
              return const Center(child: Text('No bookings found.'));
            }

            return TabBarView(
              children: [
                _buildBookingList(bookings, 'All', ref),
                _buildBookingList(bookings, 'Pending', ref),
                _buildBookingList(bookings, 'Confirmed', ref),
                _buildBookingList(bookings, 'Completed', ref),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }

  Widget _buildBookingList(List<BookingModel> bookings, String filter, WidgetRef ref) {
    List<BookingModel> filteredBookings;
    if (filter == 'All') {
      filteredBookings = bookings;
    } else if (filter == 'Confirmed') {
      filteredBookings = bookings.where((b) => b.status == 'Confirmed' || b.status == 'Approved').toList();
    } else {
      filteredBookings = bookings.where((b) => b.status == filter).toList();
    }

    if (filteredBookings.isEmpty) {
      return Center(child: Text('No $filter bookings found.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
      itemCount: filteredBookings.length,
      itemBuilder: (context, index) {
        return BookingCard(booking: filteredBookings[index]);
      },
    );
  }

}
