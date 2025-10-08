import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_timetable_app/providers/course_provider.dart';
import 'package:campus_timetable_app/providers/auth_provider.dart';
import 'package:campus_timetable_app/screens/courses/course_detail.dart';
import 'package:campus_timetable_app/screens/courses/add_course.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _CourseListScreenState createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchCourses();
    });
  }

  Future<void> _fetchCourses() async {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    try {
      await courseProvider.fetchCourses(context);
    } catch (error) {
      _showErrorDialog(error.toString());
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);  // get auth provider
    final isAdmin = authProvider.role == 'admin';              // check role

    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      body: courseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : courseProvider.error != null
              ? Center(child: Text(courseProvider.error!))
              : courseProvider.courses.isEmpty
                  ? const Center(child: Text('No courses available'))
                  : RefreshIndicator(
                      onRefresh: _fetchCourses,
                      child: ListView.builder(
                        itemCount: courseProvider.courses.length,
                        itemBuilder: (context, index) {
                          final course = courseProvider.courses[index];
                          return ListTile(
                            leading: const Icon(Icons.school, color: Colors.blue),
                            title: Text(
                              '${course.courseCode} - ${course.courseName}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${course.department ?? 'No Department'} • ${course.level ?? 'No Level'}',
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CourseDetailScreen(course: course),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
      floatingActionButton: isAdmin // show button only if admin
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddCourseScreen()),
                ).then((_) {
                  _fetchCourses();
                });
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
