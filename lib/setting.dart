import 'package:campus_timetable_app/providers/setting_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true, backgroundColor: Colors.grey),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle(context, 'App Preferences'),
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text('Time Format'),
            subtitle: Text('Currently: ${settings.timeFormat}'),
            onTap: () => _showTimeFormatDialog(context),
          ),
          ListTile(
            leading: const Icon(Icons.view_week),
            title: const Text('Default Calendar View'),
            subtitle: Text('Currently: ${settings.defaultView}'),
            onTap: () => _showViewDialog(context),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.sync),
            title: const Text('Auto-Refresh Notifications'),
            value: settings.autoRefresh,
            onChanged: (val) => settings.toggleAutoRefresh(val),
          ),
          _sectionTitle(context, 'Notification Settings'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active),
            title: const Text('Venue Availability Alerts'),
            value: settings.venueAlerts,
            onChanged: (val) => settings.toggleVenueAlerts(val),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.calendar_today),
            title: const Text('Booking Confirmations'),
            value: settings.bookingAlerts,
            onChanged: (val) => settings.toggleBookingAlerts(val),
          ),
          _sectionTitle(context, 'Appearance'),
          SwitchListTile(
            secondary: const Icon(Icons.brightness_6),
            title: const Text('Dark Mode'),
            value: settings.isDarkMode,
            onChanged: (val) => settings.toggleDarkMode(val),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
      ),
    );
  }

  void _showTimeFormatDialog(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Time Format'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('24 Hour'),
              value: '24h',
              groupValue: settings.timeFormat,
              onChanged: (value) {
                settings.setTimeFormat(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile(
              title: const Text('12 Hour'),
              value: '12h',
              groupValue: settings.timeFormat,
              onChanged: (value) {
                settings.setTimeFormat(value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showViewDialog(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Default Calendar View'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile(
              title: const Text('Week View'),
              value: 'Week',
              groupValue: settings.defaultView,
              onChanged: (value) {
                settings.setDefaultView(value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile(
              title: const Text('Day View'),
              value: 'Day',
              groupValue: settings.defaultView,
              onChanged: (value) {
                settings.setDefaultView(value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
