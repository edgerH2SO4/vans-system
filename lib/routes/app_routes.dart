import 'package:campus_timetable_app/screens/homescreen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_timetable_app/providers/auth_provider.dart';
import 'package:campus_timetable_app/screens/auth/login_screen.dart';
import 'package:campus_timetable_app/screens/auth/register_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(builder: (context) => const LoginScreen());

      case '/register':
        return MaterialPageRoute(builder: (context) => const RegisterScreen());

      case '/home':
        return MaterialPageRoute(
          builder: (context) => FutureBuilder(
            future: Provider.of<AuthProvider>(context, listen: false).getUserData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final userData = snapshot.data;
              if (userData == null) {
                return const LoginScreen();
              }

              return HomeScreen(userRole: userData['role']);
            },
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (context) => FutureBuilder(
            future: Provider.of<AuthProvider>(context, listen: false).isLoggedIn(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final isLoggedIn = snapshot.data ?? false;
              return isLoggedIn
                  ? HomeScreen(userRole: '') // Pass default/empty role if unknown
                  : const LoginScreen();
            },
          ),
        );
    }
  }
}
