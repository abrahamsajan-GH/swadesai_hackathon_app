import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../data/models/venue_model.dart';
import '../controllers/venue_controller.dart';
import '../../../bookings/presentation/controllers/booking_controller.dart';
import '../../../../core/theme/app_colors.dart';

class SelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();
  
  void updateDate(DateTime date) => state = date;
}

final selectedDateProvider = NotifierProvider<SelectedDateNotifier, DateTime>(SelectedDateNotifier.new);

class VenueDetailPage extends ConsumerWidget {
  final VenueModel venue;

  const VenueDetailPage({super.key, required this.venue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
    
    final slotsAsync = ref.watch(venueSlotsProvider(VenueSlotParams(venue.id, formattedDate)));

    ref.listen<AsyncValue<void>>(
      bookingControllerProvider,
      (_, state) {
        state.whenOrNull(
          error: (error, stackTrace) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Booking Failed: $error', style: const TextStyle(color: Colors.white)), backgroundColor: AppColors.error),
            );
          },
        );
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(venue.name),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: 14,
              itemBuilder: (context, index) {
                final date = DateTime.now().add(Duration(days: index));
                final isSelected = date.year == selectedDate.year && 
                                   date.month == selectedDate.month && 
                                   date.day == selectedDate.day;
                
                return GestureDetector(
                  onTap: () => ref.read(selectedDateProvider.notifier).updateDate(date),
                  child: Container(
                    width: 65,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(76),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ] : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('MMM').format(date).toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            color: isSelected ? AppColors.background : AppColors.textSecondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('d').format(date),
                          style: TextStyle(
                            fontSize: 24,
                            color: isSelected ? AppColors.background : AppColors.textPrimary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: AppColors.surface),
          
          Expanded(
            child: slotsAsync.when(
              data: (slots) {
                if (slots.isEmpty) {
                  return const Center(
                    child: Text('No slots available for this date.', 
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 16)
                    ),
                  );
                }
                
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final slot = slots[index];
                    final timeParts = slot.startTime.split(':');
                    final hour = int.parse(timeParts[0]);
                    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
                    final amPm = hour >= 12 ? 'PM' : 'AM';
                    final startTimeStr = '$displayHour:${timeParts[1]} $amPm';
                    
                    return InkWell(
                      onTap: slot.isBooked ? null : () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: AppColors.surface,
                            title: const Text('Confirm Booking', style: TextStyle(color: AppColors.textPrimary)),
                            content: Text('Book $startTimeStr on $formattedDate?', style: const TextStyle(color: AppColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                                onPressed: () {
                                  Navigator.pop(context);
                                  ref.read(bookingControllerProvider.notifier).bookSlot(slot.id, venue.id, formattedDate);
                                },
                                child: const Text('Confirm', style: TextStyle(color: AppColors.background)),
                              ),
                            ],
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: slot.isBooked ? AppColors.slotBooked : AppColors.slotAvailable,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: slot.isBooked ? Colors.transparent : AppColors.primary.withAlpha(128),
                            width: slot.isBooked ? 0 : 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          startTimeStr,
                          style: TextStyle(
                            fontSize: 14,
                            color: slot.isBooked ? AppColors.textSecondary.withAlpha(128) : AppColors.primary,
                            fontWeight: slot.isBooked ? FontWeight.normal : FontWeight.bold,
                            decoration: slot.isBooked ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
              error: (error, stackTrace) => Center(
                child: Text('Error loading slots\n$error', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.error)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
