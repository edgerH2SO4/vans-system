
import 'package:campus_timetable_app/screens/courses/course_list.dart';
import 'package:campus_timetable_app/screens/lecture_marking_screen.dart';
import 'package:campus_timetable_app/screens/notifications/notification_list.dart';
import 'package:campus_timetable_app/screens/timetable/timetable_view.dart';
import 'package:campus_timetable_app/screens/venues/venue_list.dart';
import 'package:campus_timetable_app/setting.dart';
import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
const DrawerHeader(
  decoration: BoxDecoration(
    image: DecorationImage(
      image: AssetImage('assets/images/nit.jpg'),
      fit: BoxFit.cover,
      colorFilter: ColorFilter.mode(
        Colors.black45, // semi-transparent overlay
        BlendMode.darken,
      ),
    ),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.end,
    children: [
      Text(
        'Vans',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              blurRadius: 4,
              color: Colors.black45,
              offset: Offset(1, 1),
            ),
          ],
        ),
      ),
      Text(
        'National Institute of Transport',
        style: TextStyle(
          color: Colors.white70,
          fontSize: 14,
        ),
      ),
    ],
  ),
),

          ListTile(
            leading: const Icon(Icons.home,color: Colors.black,),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.schedule,color: Colors.blue,),
            title: const Text('Timetable'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => TimetableView(),));
            },
          ),
          ListTile(
            leading: const Icon(Icons.location_city),
            title: const Text('Venues'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => VenueListScreen(),));
            },
          ),
          ListTile(
            leading: const Icon(Icons.school,color: Colors.brown,),
            title: const Text('Courses'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => CourseListScreen(),));
              
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications,color: Colors.green,),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => NotificationListScreen(),));
            
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsScreen(),));
            },
          ),
           ListTile(
            leading: const Icon(Icons.person,color: Colors.purple,),
            title: const Text('Lecturer page'),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => LectureVenueScreen(),));
            },
          ),
                       
              
        ],
      ),
    );
  }
}