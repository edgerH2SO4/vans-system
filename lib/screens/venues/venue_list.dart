import 'package:campus_timetable_app/screens/venues/add_venue.dart';
import 'package:flutter/material.dart';
import 'package:campus_timetable_app/models/venue.dart';
import 'package:campus_timetable_app/services/api_service.dart';
import 'package:campus_timetable_app/widgets/venue_card.dart';
import 'package:provider/provider.dart';  // Import provider
import 'package:campus_timetable_app/providers/auth_provider.dart';  // Import your AuthProvider

class VenueListScreen extends StatefulWidget {
  const VenueListScreen({super.key});

  @override
  State<VenueListScreen> createState() => _VenueListScreenState();
}

class _VenueListScreenState extends State<VenueListScreen> {
  List<Venue> venues = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchVenues();
  }

  Future<void> fetchVenues() async {
    try {
      final response = await ApiService().get('venues');
      final List<Venue> loaded = (response as List)
          .map((json) => Venue.fromJson(json))
          .toList();

      setState(() {
        venues = loaded;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading venues: ${e.toString()}')),
      );
    }
  }

  void _navigateToAddVenue() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddVenueScreen()),
    );

    if (result == true) {
      fetchVenues();
    }

    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Venue added successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Venues'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : venues.isEmpty
              ? const Center(child: Text('No venues found.'))
              : RefreshIndicator(
                  onRefresh: fetchVenues,
                  child: ListView.builder(
                    itemCount: venues.length,
                    itemBuilder: (context, index) => VenueCard(
                      venue: venues[index],
                      scheduleToday: null,
                      onTap: () {},
                    ),
                  ),
                ),
      floatingActionButton: isAdmin
          ? FloatingActionButton(
              onPressed: _navigateToAddVenue,
              tooltip: 'Add Venue',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
