import 'package:go_router/go_router.dart';
import '../../features/venues/presentation/pages/venues_list_page.dart';
import '../../features/venues/presentation/pages/venue_detail_page.dart';
import '../../features/bookings/presentation/pages/my_bookings_page.dart';
import '../../features/venues/data/models/venue_model.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const VenuesListPage(),
    ),
    GoRoute(
      path: '/venues/:id',
      builder: (context, state) {
        final venue = state.extra as VenueModel;
        return VenueDetailPage(venue: venue);
      },
    ),
    GoRoute(
      path: '/my-bookings',
      builder: (context, state) => const MyBookingsPage(),
    ),
  ],
);
