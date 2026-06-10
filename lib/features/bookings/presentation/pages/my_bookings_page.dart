import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/booking_controller.dart';
import '../../../../core/theme/app_colors.dart';

class MyBookingsPage extends ConsumerWidget {
  const MyBookingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(myBookingsProvider);

    ref.listen<AsyncValue<void>>(
      bookingControllerProvider,
      (_, state) {
        state.whenOrNull(
          error: (error, stackTrace) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed: $error', style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.error),
            );
          },
        );
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          if (bookings.isEmpty) {
            return const Center(child: Text('You have no bookings yet.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, index) {
              final booking = bookings[index];
              final timeParts = booking.startTime.split(':');
              final hour = int.parse(timeParts[0]);
              final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
              final amPm = hour >= 12 ? 'PM' : 'AM';
              final startTimeStr = '$displayHour:${timeParts[1]} $amPm';

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      booking.venueName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text('Date: ${booking.slotDate}', style: const TextStyle(color: AppColors.textSecondary)),
                        const SizedBox(height: 4),
                        Text('Time: $startTimeStr', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.cancel, color: AppColors.error),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppColors.surface,
                            title: const Text('Cancel Booking', style: TextStyle(color: AppColors.textPrimary)),
                            content: const Text('Are you sure you want to cancel this booking?', style: TextStyle(color: AppColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('No', style: TextStyle(color: AppColors.textSecondary)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                onPressed: () {
                                  Navigator.pop(context);
                                  ref.read(bookingControllerProvider.notifier).cancelBooking(booking.bookingId);
                                },
                                child: const Text('Yes, Cancel', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, stackTrace) => Center(
          child: Text('Error loading bookings\n$error', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.error)),
        ),
      ),
    );
  }
}
