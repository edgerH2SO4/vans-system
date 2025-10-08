import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_timetable_app/models/venue.dart';
import 'package:campus_timetable_app/models/timetable.dart';
import 'package:campus_timetable_app/providers/venue_provider.dart';
import 'package:campus_timetable_app/providers/timetable_provider.dart';
import 'package:campus_timetable_app/providers/auth_provider.dart';

class LectureVenueScreen extends StatefulWidget {
  const LectureVenueScreen({super.key});

  @override
  State<LectureVenueScreen> createState() => _LectureVenueScreenState();
}

class _LectureVenueScreenState extends State<LectureVenueScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      // ignore: use_build_context_synchronously
      final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
      // ignore: use_build_context_synchronously
      final venueProvider = Provider.of<VenueProvider>(context, listen: false);
      await timetableProvider.fetchTimetable();
      await venueProvider.fetchVenues();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.role == 'admin';

    if (!isAdmin) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Access Denied\nYou are not allowed to access this page',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lecture Venue Management'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.list), text: 'All'),
              Tab(icon: Icon(Icons.check_circle), text: 'Free'),
              Tab(icon: Icon(Icons.event_busy), text: 'In Use'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () async {
                await Provider.of<TimetableProvider>(context, listen: false).fetchTimetable();
                // ignore: use_build_context_synchronously
                await Provider.of<VenueProvider>(context, listen: false).fetchVenues();
              },
            ),
          ],
        ),
        body: Consumer2<TimetableProvider, VenueProvider>(
          builder: (context, timetableProvider, venueProvider, child) {
            if (venueProvider.isLoading || timetableProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return const TabBarView(
              children: [
                AllVenuesTab(),
                FreeVenuesTab(),
                InUseVenuesTab(),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => showVenueStatistics(context),
          tooltip: 'View Statistics',
          child: const Icon(Icons.analytics),
        ),
      ),
    );
  }

  void showVenueStatistics(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context, listen: false);
    final free = venueProvider.getFreeVenues().length;
    final inUse = venueProvider.getInUseVenues().length;
    final total = venueProvider.venues.length;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Venue Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Total Venues: $total'),
            Text('Free Venues: $free'),
            Text('In Use Venues: $inUse'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class AllVenuesTab extends StatelessWidget {
  const AllVenuesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context);
    return VenueList(venues: venueProvider.venues);
  }
}

class FreeVenuesTab extends StatelessWidget {
  const FreeVenuesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context);
    return VenueList(venues: venueProvider.getFreeVenues());
  }
}

class InUseVenuesTab extends StatelessWidget {
  const InUseVenuesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final venueProvider = Provider.of<VenueProvider>(context);
    return VenueList(venues: venueProvider.getInUseVenues());
  }
}

class VenueList extends StatelessWidget {
  final List<Venue> venues;

  const VenueList({super.key, required this.venues});

  @override
  Widget build(BuildContext context) {
    final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);

    if (venues.isEmpty) {
      return const Center(child: Text('No venues available'));
    }

    return ListView.builder(
      itemCount: venues.length,
      itemBuilder: (context, index) {
        final venue = venues[index];
        final isFree = venue.status == 'Free';
        final currentSchedule = timetableProvider
            .getVenueSchedule(venue.venueId)
            .firstWhere((e) => e.status == 'Scheduled', orElse: () => TimetableEntry.empty());

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          elevation: 2,
          child: ListTile(
            title: Text(venue.venueName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status: ${venue.status}'),
                if (currentSchedule.timetableId != -1)
                  Text('Scheduled: ${currentSchedule.dayOfWeek} '
                      '${currentSchedule.startTime}-${currentSchedule.endTime}'),
                if (venue.capacity != null) Text('Capacity: ${venue.capacity}'),
              ],
            ),
            leading: Icon(
              isFree ? Icons.check_circle : Icons.event_available,
              color: isFree ? Colors.green : Colors.orange,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isFree)
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    tooltip: 'Cancel booking',
                    onPressed: () => _cancelBooking(context, venue),
                  ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.blue),
                  onPressed: () async {
                    await timetableProvider.fetchTimetable();
                    // ignore: use_build_context_synchronously
                    await Provider.of<VenueProvider>(context, listen: false).fetchVenues();
                  },
                  tooltip: 'Refresh',
                ),
              ],
            ),
            onTap: () => _showVenueDetails(context, venue),
          ),
        );
      },
    );
  }

  void _cancelBooking(BuildContext context, Venue venue) async {
    final timetableProvider = Provider.of<TimetableProvider>(context, listen: false);
    final bookings = timetableProvider
        .getVenueSchedule(venue.venueId)
        .where((e) => e.status == 'Scheduled');

    if (bookings.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Booking'),
        content: const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Yes')),
        ],
      ),
    );

    if (confirm == true) {
      for (final b in bookings) {
        await timetableProvider.cancelBooking(b.timetableId);
      }
      await timetableProvider.fetchTimetable();
      // ignore: use_build_context_synchronously
      await Provider.of<VenueProvider>(context, listen: false).fetchVenues();
    }
  }

  void _showVenueDetails(BuildContext context, Venue venue) {
    final schedule =
        Provider.of<TimetableProvider>(context, listen: false).getVenueSchedule(venue.venueId);

    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(venue.venueName, style: Theme.of(context).textTheme.titleLarge),
            if (venue.location != null) Text('Location: ${venue.location}'),
            if (venue.capacity != null) Text('Capacity: ${venue.capacity}'),
            if (venue.facilities != null) Text('Facilities: ${venue.facilities}'),
            const SizedBox(height: 16),
            const Text('Upcoming Schedule:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...schedule.map(
              (e) => ListTile(
                title: Text('${e.dayOfWeek} ${e.startTime}-${e.endTime}'),
                subtitle: Text('Status: ${e.status}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
