import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/bookings_repository.dart';
import '../../domain/models/booking_model.dart';

final bookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final authState = ref.watch(authProvider);
  final practitioner = authState.practitioner;
  
  if (practitioner == null) {
    return [];
  }

  final repository = ref.watch(bookingsRepositoryProvider);
  final firstName = practitioner.firstname.trim();
  
  return repository.getBookings(firstName);
});
