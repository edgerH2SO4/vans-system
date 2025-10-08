import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_timetable_app/providers/venue_provider.dart';

class AddVenueScreen extends StatefulWidget {
  const AddVenueScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddVenueScreenState createState() => _AddVenueScreenState();
}

class _AddVenueScreenState extends State<AddVenueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _venueNameController = TextEditingController();
  final _capacityController = TextEditingController();
  final _locationController = TextEditingController();
  final _facilitiesController = TextEditingController();

  @override
  void dispose() {
    _venueNameController.dispose();
    _capacityController.dispose();
    _locationController.dispose();
    _facilitiesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Venue')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _venueNameController,
                decoration: const InputDecoration(labelText: 'Venue Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a venue name';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(labelText: 'Capacity'),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(labelText: 'Location'),
              ),
              TextFormField(
                controller: _facilitiesController,
                decoration: const InputDecoration(labelText: 'Facilities'),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                child: const Text('Save Venue'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final venueProvider = Provider.of<VenueProvider>(context, listen: false);
      
      final data = {
        'venue_name': _venueNameController.text,
        'capacity': _capacityController.text.isNotEmpty 
            ? int.tryParse(_capacityController.text) 
            : null,
        'location': _locationController.text,
        'facilities': _facilitiesController.text,
      };
      
      venueProvider.addVenue(data).then((_) {
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
      }).catchError((error) {
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $error')),
        );
      });
    }
  }
}