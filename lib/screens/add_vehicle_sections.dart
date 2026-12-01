import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

import '../services/car_api_service.dart';

class VehicleMakeSection extends StatelessWidget {
  final List<CarMake> makes;
  final CarMake? selectedMake;
  final TextEditingController makeController;
  final ValueChanged<CarMake?> onMakeChanged;

  const VehicleMakeSection({
    super.key,
    required this.makes,
    required this.selectedMake,
    required this.makeController,
    required this.onMakeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<CarMake>(
          value: selectedMake,
          decoration: InputDecoration(
            labelText: t('Make'),
          ),
          items: makes.map((make) {
            return DropdownMenuItem(
              value: make,
              child: Text(make.name),
            );
          }).toList(),
          onChanged: onMakeChanged,
          validator: (value) {
            if (value == null && makeController.text.isEmpty) {
              return 'Please select a make or enter manually';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: makeController,
          decoration: InputDecoration(
            labelText: t('Make (if not in list)'),
          ),
        ),
      ],
    );
  }
}

class VehicleModelSection extends StatelessWidget {
  final List<CarModel> models;
  final CarMake? selectedMake;
  final CarModel? selectedModel;
  final TextEditingController modelController;
  final ValueChanged<CarModel?> onModelChanged;

  const VehicleModelSection({
    super.key,
    required this.models,
    required this.selectedMake,
    required this.selectedModel,
    required this.modelController,
    required this.onModelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selectedMake != null) ...[
          DropdownButtonFormField<CarModel>(
            value: selectedModel,
            decoration: InputDecoration(
              labelText: t('Model'),
              ),
            items: models.map((model) {
              return DropdownMenuItem(
                value: model,
                child: Text(model.name),
              );
            }).toList(),
            onChanged: onModelChanged,
            validator: (value) {
              if (value == null && modelController.text.isEmpty) {
                return 'Please select a model or enter manually';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
        ],
        TextFormField(
          controller: modelController,
          decoration: InputDecoration(
            labelText: t('Model (if not in list)'),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a model';
            }
            return null;
          },
        ),
      ],
    );
  }
}

class VehicleDetailsSection extends StatelessWidget {
  final TextEditingController yearController;
  final TextEditingController kilometersController;

  const VehicleDetailsSection({
    super.key,
    required this.yearController,
    required this.kilometersController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: yearController,
          decoration: InputDecoration(
            labelText: t('Year'),
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a year';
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
