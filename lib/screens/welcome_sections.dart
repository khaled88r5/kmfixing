import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  Widget _point(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: const Color(0xFFFF7A00)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFFF7A00),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(Icons.directions_car_filled,
              size: 40, color: Colors.black),
        ),
        const SizedBox(height: 20),
        Text(
          t('KM Fixing'),
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          t('Track every trip and never miss a service.'),
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        _point(Icons.route, t('Trips are recorded automatically')),
        _point(Icons.build_circle_outlined, t('Service reminders by km, in EGP')),
        _point(Icons.directions_car, t('Add your car to get started')),
        const SizedBox(height: 24),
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
          decoration: InputDecoration(
            labelText: t('Car Make'),
            prefixIcon: Icon(Icons.directions_car),
          ),
          items: isLoadingMakes
              ? [
                  DropdownMenuItem(
                    value: null,
                    child: Text(t('Loading...')),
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
          decoration: InputDecoration(
            labelText: t('Car Model'),
            prefixIcon: Icon(Icons.car_rental),
          ),
          items: isLoadingModels
              ? [
                  DropdownMenuItem(
                    value: null,
                    child: Text(t('Loading...')),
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
          decoration: InputDecoration(
            labelText: t('Year'),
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
          decoration: InputDecoration(
            labelText: t('Current Kilometers'),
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
