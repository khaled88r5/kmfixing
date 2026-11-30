import 'package:flutter/material.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        SizedBox(height: 40),
        Icon(Icons.directions_car, size: 80, color: const Color(0xFFFF7A00)),
        SizedBox(height: 24),
        Text(
          'Welcome to Car Maintenance Tracker!',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 12),
        Text(
          'Let\'s set up your first vehicle to get started',
          style: TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 40),
      ],
    );
  }
}

class WelcomeFormFields extends StatelessWidget {
  final bool isLoadingMakes;
  final bool isLoadingModels;
  final List<String> makes;
  final List<String> models;
  final String? selectedMake;
  final String? selectedModel;
  final TextEditingController yearController;
  final TextEditingController kilometersController;
  final ValueChanged<String?> onMakeChanged;
  final ValueChanged<String?> onModelChanged;

  const WelcomeFormFields({
    super.key,
    required this.isLoadingMakes,
    required this.isLoadingModels,
    required this.makes,
    required this.models,
    required this.selectedMake,
    required this.selectedModel,
    required this.yearController,
    required this.kilometersController,
    required this.onMakeChanged,
    required this.onModelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          value: selectedMake,
          decoration: const InputDecoration(
            labelText: 'Car Make',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.directions_car),
          ),
          items: isLoadingMakes
              ? [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Loading...'),
                  ),
                ]
              : makes.map((make) {
                  return DropdownMenuItem(
                    value: make,
                    child: Text(make),
                  );
                }).toList(),
          onChanged: isLoadingMakes ? null : onMakeChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a car make';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: selectedModel,
          decoration: const InputDecoration(
            labelText: 'Car Model',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.car_rental),
          ),
          items: isLoadingModels
              ? [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Loading...'),
                  ),
                ]
              : models.map((model) {
                  return DropdownMenuItem(
                    value: model,
                    child: Text(model),
                  );
                }).toList(),
          onChanged: isLoadingModels ? null : onModelChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a car model';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: yearController,
          decoration: const InputDecoration(
            labelText: 'Year',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.calendar_today),
            hintText: 'e.g., 2020',
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter the year';
            }
            final year = int.tryParse(value);
            if (year == null ||
                year < 1900 ||
                year > DateTime.now().year + 1) {
              return 'Please enter a valid year';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: kilometersController,
          decoration: const InputDecoration(
            labelText: 'Current Kilometers',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.speed),
            hintText: 'e.g., 50000',
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter current kilometers';
            }
            final km = double.tryParse(value);
            if (km == null || km < 0) {
              return 'Please enter a valid number';
            }
            return null;
          },
        ),
      ],
    );
  }
}
