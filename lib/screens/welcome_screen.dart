import 'package:flutter/material.dart';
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

      // Create comprehensive default maintenance schedule
      final now = DateTime.now();
      final defaultMaintenanceEvents = [
        // 1. Oil Change (High Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.oilChange,
          title: 'Oil Change',
          description:
              'Regular engine oil change to maintain engine performance and longevity',
          kilometersAtService: kilometers + 5000,
          serviceDate: now.add(const Duration(days: 30)),
          cost: 50.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 2. Brake Pad Replacement (High Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.brakePadReplacement,
          title: 'Brake Pad Replacement',
          description:
              'Brake pad replacement for optimal braking performance and safety',
          kilometersAtService: kilometers + 40000,
          serviceDate: now.add(const Duration(days: 240)),
          cost: 200.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 3. Air Filter Replacement (Medium Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.airFilterChange,
          title: 'Air Filter Replacement',
          description:
              'Engine air filter replacement to ensure clean air intake',
          kilometersAtService: kilometers + 15000,
          serviceDate: now.add(const Duration(days: 90)),
          cost: 30.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 4. Tire Rotation (Low Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.tireRotation,
          title: 'Tire Rotation',
          description:
              'Tire rotation to ensure even tire wear and extend tire life',
          kilometersAtService: kilometers + 10000,
          serviceDate: now.add(const Duration(days: 60)),
          cost: 25.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 5. Brake Fluid Change (Medium Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.brakeFluidChange,
          title: 'Brake Fluid Change',
          description:
              'Brake fluid change to maintain braking system performance',
          kilometersAtService: kilometers + 20000,
          serviceDate: now.add(const Duration(days: 120)),
          cost: 80.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 6. Fuel Filter Replacement (Medium Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.fuelFilterChange,
          title: 'Fuel Filter Replacement',
          description:
              'Fuel filter replacement to maintain fuel system cleanliness',
          kilometersAtService: kilometers + 30000,
          serviceDate: now.add(const Duration(days: 180)),
          cost: 40.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 7. Timing Belt Replacement (High Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.custom,
          title: 'Timing Belt Replacement',
          description: 'Timing belt replacement to prevent engine damage',
          kilometersAtService: kilometers + 60000,
          serviceDate: now.add(const Duration(days: 365)),
          cost: 500.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 8. Transmission Fluid Change (Medium Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.transmissionFluidChange,
          title: 'Transmission Fluid Change',
          description:
              'Transmission fluid change to maintain transmission performance',
          kilometersAtService: kilometers + 50000,
          serviceDate: now.add(const Duration(days: 300)),
          cost: 150.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 9. Coolant Change (Low Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.coolantChange,
          title: 'Coolant Change',
          description: 'Coolant change to maintain engine cooling system',
          kilometersAtService: kilometers + 40000,
          serviceDate: now.add(const Duration(days: 240)),
          cost: 100.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),

        // 10. Spark Plug Replacement (Low Priority)
        MaintenanceEvent(
          id: '',
          vehicleId: '', // Will be set by Firebase
          userId: provider.currentUser!.uid,
          type: MaintenanceType.sparkPlugReplacement,
          title: 'Spark Plug Replacement',
          description:
              'Spark plug replacement to maintain engine ignition system',
          kilometersAtService: kilometers + 60000,
          serviceDate: now.add(const Duration(days: 365)),
          cost: 120.0,
          serviceProvider: 'Local Garage',
          attachments: [],
          createdAt: now,
          updatedAt: now,
        ),
      ];

      // Add all default maintenance events
      for (final event in defaultMaintenanceEvents) {
        if (!mounted) return;
        await provider.addMaintenanceEvent(event);
      }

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
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 48,
              ),
              child: IntrinsicHeight(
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
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Get Started',
                          style: TextStyle(fontSize: 18),
                        ),
                ),

                const Spacer(),

                // Skip option
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed('/main');
                  },
                  child: const Text('Skip for now'),
                ),
              ],
            ),
          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
