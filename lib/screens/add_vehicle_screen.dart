import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/vehicle.dart';
import '../services/car_api_service.dart';
import 'add_vehicle_sections.dart';

class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _kilometersController = TextEditingController();

  List<CarMake> _makes = [];
  List<CarModel> _models = [];
  CarMake? _selectedMake;
  CarModel? _selectedModel;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadMakes();
  }

  @override
  void dispose() {
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _kilometersController.dispose();
    super.dispose();
  }

  Future<void> _loadMakes() async {
    setState(() => _isLoading = true);
    try {
      final makes = await CarApiService().getMakes();
      setState(() {
        _makes = makes;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading makes: $e')));
    }
  }

  Future<void> _loadModels(String makeId) async {
    setState(() => _isLoading = true);
    try {
      final models = await CarApiService().getModels(makeId);
      setState(() {
        _models = models;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error loading models: $e')));
    }
  }

  void _onMakeChanged(CarMake? make) {
    setState(() {
      _selectedMake = make;
      _selectedModel = null;
      _modelController.clear();
    });
    if (make != null) {
      _loadModels(make.id);
    }
  }

  void _onModelChanged(CarModel? model) {
    setState(() {
      _selectedModel = model;
    });
    if (model != null) {
      _modelController.text = model.name;
    }
  }

  void _saveVehicle() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final currentUser = provider.currentUser;

      if (currentUser == null) return;

      final vehicle = Vehicle(
        id: '', // Will be set by Firestore
        make: _selectedMake?.name ?? _makeController.text,
        model: _selectedModel?.name ?? _modelController.text,
        year: int.parse(_yearController.text),
        userId: currentUser.uid,
        currentKilometers: 0,
        startKilometers: double.parse(_kilometersController.text),
        lastMaintenanceDate: DateTime.now(),
        maintenanceIntervals: {
          'oilChange': 5000,
          'brakePadReplacement': 50000,
          'filterChange': 15000,
          'tireRotation': 10000,
        },
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      provider
          .addVehicle(vehicle)
          .then((_) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Vehicle added successfully')),
            );
          })
          .catchError((error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error adding vehicle: $error')),
            );
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Vehicle'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Make selection
                    VehicleMakeSection(
                      makes: _makes,
                      selectedMake: _selectedMake,
                      makeController: _makeController,
                      onMakeChanged: _onMakeChanged,
                    ),
                    const SizedBox(height: 16),

                    // Model selection
                    VehicleModelSection(
                      models: _models,
                      selectedMake: _selectedMake,
                      selectedModel: _selectedModel,
                      modelController: _modelController,
                      onModelChanged: _onModelChanged,
                    ),
                    const SizedBox(height: 16),

                    // Year
                    VehicleDetailsSection(
                      yearController: _yearController,
                      kilometersController: _kilometersController,
                    ),
                    const SizedBox(height: 32),

                    // Save button
                    ElevatedButton(
                      onPressed: _saveVehicle,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Add Vehicle',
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
