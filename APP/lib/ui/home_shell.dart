import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/activity_measurement.dart';
import '../services/carbon_calculator.dart';
import '../services/recommendation_engine.dart';
import 'views/add_measurement_view.dart';
import 'views/dashboard_view.dart';
import 'views/measurements_view.dart';
import 'views/recommendations_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final List<ActivityMeasurement> _measurements;
  late final CarbonCalculator _calculator;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _measurements = [...SampleData.defaultMeasurements()];
    _calculator = CarbonCalculator(_measurements);
  }

  void _openTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _addMeasurement(ActivityMeasurement measurement) {
    setState(() {
      _calculator.addMeasurement(measurement);
      _currentIndex = 1;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Medición registrada correctamente.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final report = _calculator.buildReport();
    final recommendationEngine = RecommendationEngine(report);

    final pages = [
      DashboardView(
        key: const ValueKey('dashboard_view'),
        report: report,
        calculator: _calculator,
      ),
      MeasurementsView(
        key: const ValueKey('measurements_view'),
        measurements: _calculator.measurements,
      ),
      AddMeasurementView(
        key: const ValueKey('add_view'),
        onCreate: _addMeasurement,
      ),
      RecommendationsView(
        key: const ValueKey('recommendations_view'),
        recommendations: recommendationEngine.recommendations().toList(),
        report: report,
      ),
    ];

    // AppBar now displays a full-width banner logo; section titles are omitted.

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 120,
        centerTitle: false,
        title: null,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        // Show the logo fully without cropping by containing it within the AppBar height.
        flexibleSpace: SafeArea(
          bottom: false,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: Theme.of(context).colorScheme.surface,
            // FittedBox with BoxFit.contain ensures the full image is visible (no crop).
            child: FittedBox(
              fit: BoxFit.contain,
              child: Image.asset(
                'assets/images/logo.png',
                // Use semantic label for accessibility.
                semanticLabel: 'Logo',
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.eco_outlined, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          'Huella de Carbono Digital',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        actions: _currentIndex == 0
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: FilledButton.icon(
                    onPressed: () => _openTab(2),
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Capturar'),
                  ),
                ),
              ]
            : null,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: pages[_currentIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        surfaceTintColor: Colors.transparent,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Panel',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_task_outlined),
            selectedIcon: Icon(Icons.add_task),
            label: 'Captura',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Acciones',
          ),
        ],
      ),
    );
  }
}
