import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/maintenance_event.dart';
import '../models/maintenance_type.dart';
import 'add_maintenance_sections.dart';

class AddMaintenanceScreen extends StatefulWidget {
  const AddMaintenanceScreen({super.key});

  @override
  State<AddMaintenanceScreen> createState() => _AddMaintenanceScreenState();
}

class _AddMaintenanceScreenState extends State<AddMaintenanceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _costController = TextEditingController();
  final _serviceProviderController = TextEditingController();
  final _kmReminderController = TextEditingController();
  final _dateReminderController = TextEditingController();

  MaintenanceType _selectedType = MaintenanceType.oilChange;
  // Removed selected date state since service date is auto-set to now

  // New reminder fields
  bool _kmReminderEnabled = false;
  bool _dateReminderEnabled = false;
  String _dateReminderUnit = 'month';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    _serviceProviderController.dispose();
    _kmReminderController.dispose();
    _dateReminderController.dispose();
    super.dispose();
  }

  void _saveMaintenanceEvent() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final currentUser = provider.currentUser;
      final selectedVehicle = provider.selectedVehicle;

      if (currentUser == null || selectedVehicle == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a vehicle first')),
        );
        return;
      }

      // Calculate current kilometers from start km + total trips distance
      final trips = provider.trips
          .where((trip) => trip.vehicleId == selectedVehicle.id)
          .toList();
      final currentKm = selectedVehicle.calculateCurrentKilometers(trips);
      final event = MaintenanceEvent(
        id: '', // Will be set by Firestore
        vehicleId: selectedVehicle.id,
        userId: currentUser.uid,
        type: _selectedType,
        title: _titleController.text.isNotEmpty
            ? _titleController.text
            : _selectedType.typeDisplayName,
        description: _descriptionController.text,
        kilometersAtService: currentKm,
        serviceDate: DateTime.now(),
        cost: double.tryParse(_costController.text) ?? 0.0,
        serviceProvider: _serviceProviderController.text,
        attachments: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        kmReminderEnabled: _kmReminderEnabled,
        kmReminderInterval: _kmReminderEnabled
            ? double.tryParse(_kmReminderController.text) ?? 0.0
            : 0.0,
        dateReminderEnabled: _dateReminderEnabled,
        dateReminderInterval: _dateReminderEnabled
            ? int.tryParse(_dateReminderController.text) ?? 0
            : 0,
        dateReminderUnit: _dateReminderUnit,
      );

      provider
          .addMaintenanceEvent(event)
          .then((_) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Maintenance event added successfully'),
              ),
            );
          })
          .catchError((error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error adding maintenance event: $error')),
            );
          });
    }
  }

  // Removed date picker since service date input was removed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Maintenance Event'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Maintenance type
              DropdownButtonFormField<MaintenanceType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Maintenance Type',
                  border: OutlineInputBorder(),
                ),
                items: MaintenanceType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.typeDisplayName),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title (optional)',
                  border: OutlineInputBorder(),
                  hintText: 'Leave empty to use default title',
                ),
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Removed: Kilometers at Service and Service Date inputs

              // Cost
              TextFormField(
                controller: _costController,
                decoration: const InputDecoration(
                  labelText: 'Cost (optional)',
                  border: OutlineInputBorder(),
                  prefixText: '\$',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value != null && value.isNotEmpty) {
                    final cost = double.tryParse(value);
                    if (cost == null || cost < 0) {
                      return 'Please enter a valid cost';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Service provider
              TextFormField(
                controller: _serviceProviderController,
                decoration: const InputDecoration(
                  labelText: 'Service Provider (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              MaintenanceReminderSection(
                kmReminderEnabled: _kmReminderEnabled,
                dateReminderEnabled: _dateReminderEnabled,
                dateReminderUnit: _dateReminderUnit,
                kmReminderController: _kmReminderController,
                dateReminderController: _dateReminderController,
                onKmReminderToggle: (value) {
                  setState(() {
                    _kmReminderEnabled = value;
                  });
                },
                onDateReminderToggle: (value) {
                  setState(() {
                    _dateReminderEnabled = value;
                  });
                },
                onDateReminderUnitChanged: (value) {
                  setState(() {
                    _dateReminderUnit = value!;
                  });
                },
              ),
              const SizedBox(height: 24),

              // Save button
              ElevatedButton(
                onPressed: _saveMaintenanceEvent,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Add Maintenance Event',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
