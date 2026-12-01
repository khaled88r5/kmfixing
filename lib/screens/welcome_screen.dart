import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/vehicle.dart';
import '../services/car_api_service.dart';
import '../models/maintenance_event.dart'; // Added import for MaintenanceEvent
import '../models/maintenance_type.dart'; // Added import for MaintenanceType
import '../services/maintenance_service.dart'; // Added import for MaintenanceService
import 'welcome_sections.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _carApiService = CarApiService();

  String? _selectedMake;
  String? _selectedModel;
  final _yearController = TextEditingController();
  final _kilometersController = TextEditingController();

  List<CarMake> _makes = [];
  List<CarModel> _models = [];
  bool _isLoadingMakes = true;
  bool _isLoadingModels = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadMakes();
  }

  @override
  void dispose() {
    _yearController.dispose();
    _kilometersController.dispose();
    super.dispose();
  }

  Future<void> _loadMakes() async {
    try {
      if (!mounted) return;
      setState(() => _isLoadingMakes = true);
      final makes = await _carApiService.getMakes();
      if (!mounted) return;
      setState(() {
        _makes = makes;
        _isLoadingMakes = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMakes = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load car makes: $e')));
      }
    }
  }

  Future<void> _loadModels(String make) async {
    try {
      if (!mounted) return;
      setState(() => _isLoadingModels = true);
      final models = await _carApiService.getModelsByMakeName(make);
      if (!mounted) return;
      setState(() {
        _models = models;
        _isLoadingModels = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingModels = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load car models: $e')),
        );
      }
    }
  }

  void _onMakeChanged(String? make) {
    if (!mounted) return;
    setState(() {
      _selectedMake = make;
      _selectedModel = null;
      _models = [];
    });
    if (make != null) {
      _loadModels(make);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      if (!mounted) return;
      setState(() => _isSubmitting = true);

      final provider = context.read<AppProvider>();
      final maintenanceService = MaintenanceService();
      final currentYear = DateTime.now().year;
      final year = int.tryParse(_yearController.text) ?? currentYear;
      final kilometers = double.tryParse(_kilometersController.text) ?? 0.0;

      final vehicle = Vehicle(
        id: '',
        make: _selectedMake!,
        model: _selectedModel!,
        year: year,
        userId: provider.currentUser!.uid,
        currentKilometers: 0,
        lastMaintenanceDate: DateTime.now(),
        maintenanceIntervals: maintenanceService
            .getDefaultMaintenanceIntervals(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        startKilometers: kilometers,
      );

      await provider.addVehicle(vehicle);

      // Starter service schedule is created by AppProvider.addVehicle.
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/main');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add vehicle: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const WelcomeHeader(),
                WelcomeFormFields(
                  isLoadingMakes: _isLoadingMakes,
                  isLoadingModels: _isLoadingModels,
                  makes: _makes.map((make) => make.name).toList(),
                  models: _models.map((model) => model.name).toList(),
                  selectedMake: _selectedMake,
                  selectedModel: _selectedModel,
                  yearController: _yearController,
                  kilometersController: _kilometersController,
                  onMakeChanged: _onMakeChanged,
                  onModelChanged: (value) {
                    setState(() => _selectedModel = value);
                  },
                ),
                const SizedBox(height: 32),

                // Submit Button
                FilledButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          t('Get Started'),
                          style: TextStyle(fontSize: 18),
                        ),
                ),

                const Spacer(),

                // Skip option
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed('/main');
                  },
                  child: Text(t('Skip for now')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
