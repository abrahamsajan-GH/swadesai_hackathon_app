import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../controllers/venue_controller.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/theme/app_colors.dart';

class VenuesListPage extends ConsumerWidget {
  const VenuesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venuesAsync = ref.watch(venuesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book a Venue'),
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final currentUserId = ref.watch(currentUserIdProvider);
              return DropdownButton<String>(
                value: currentUserId,
                dropdownColor: AppColors.surface,
                icon: const Icon(Icons.person, color: AppColors.primary),
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'user_1', child: Text('John', style: TextStyle(color: AppColors.textPrimary))),
                  DropdownMenuItem(value: 'user_2', child: Text('Jane', style: TextStyle(color: AppColors.textPrimary))),
                ],
                onChanged: (val) {
                  if (val != null) {
                    ref.read(currentUserIdProvider.notifier).setUserId(val);
                    // Refresh venues and slots when user changes
                    ref.invalidate(venuesProvider);
                  }
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () {
              context.push('/my-bookings');
            },
          ),
        ],
      ),
      body: venuesAsync.when(
        data: (venues) {
          if (venues.isEmpty) {
            return const Center(child: Text('No venues found.', style: TextStyle(color: AppColors.textSecondary)));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: venues.length,
            itemBuilder: (context, index) {
              final venue = venues[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: GestureDetector(
                  onTap: () {
                    context.push('/venues/${venue.id}', extra: venue);
                  },
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (venue.imageUrl != null)
                          Image.network(
                            venue.imageUrl!,
                            height: 200,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              height: 200,
                              color: AppColors.surface,
                              child: const Icon(Icons.broken_image, size: 50, color: AppColors.textSecondary),
                            ),
                          )
                        else
                          Container(
                            height: 200,
                            color: AppColors.surface,
                            child: const Icon(Icons.sports_tennis, size: 50, color: AppColors.primary),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                venue.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.location_on, size: 18, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      venue.address,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 16),
              Text('Error loading venues\n$error', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.error)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(venuesProvider),
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
