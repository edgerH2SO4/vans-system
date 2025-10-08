import 'package:flutter/material.dart';
import 'package:campus_timetable_app/screens/venues/venue_list.dart';
import 'package:campus_timetable_app/screens/courses/course_list.dart';
import 'package:campus_timetable_app/screens/timetable/timetable_view.dart';
import 'package:campus_timetable_app/screens/notifications/notification_list.dart';
import 'package:campus_timetable_app/widgets/app_drawer.dart';
import 'package:provider/provider.dart';
import 'package:campus_timetable_app/providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required userRole});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Welcome to VANS'),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await authProvider.logout();
                // ignore: use_build_context_synchronously
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.schedule), text: 'Timetable'),
              Tab(icon: Icon(Icons.location_city), text: 'Venues'),
              Tab(icon: Icon(Icons.school), text: 'Courses'),
              Tab(icon: Icon(Icons.notifications), text: 'Notifications'),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        body: const TabBarView(
          children: [
            TimetableView(),
            VenueListScreen(),
            CourseListScreen(),
            NotificationListScreen(),
          ],
        ),
      ),
    );
  }
}
