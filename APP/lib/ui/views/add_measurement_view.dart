import 'package:flutter/material.dart';

import '../../models/activity_measurement.dart';
import '../../models/emission_category.dart';
import '../../models/emission_factor.dart';
import '../../utils/domain_scope_helper.dart';

class AddMeasurementView extends StatefulWidget {
  const AddMeasurementView({
    required this.onCreate,
    super.key,
  });

  final ValueChanged<ActivityMeasurement> onCreate;

  @override
  State<AddMeasurementView> createState() => _AddMeasurementViewState();
}

class _AddMeasurementViewState extends State<AddMeasurementView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _unitController = TextEditingController();
  final _factorController = TextEditingController();
  final _factorSourceController = TextEditingController();
  final _collectionMethodController = TextEditingController();

  EmissionDomain _selectedDomain = EmissionDomain.itInfrastructure;
  EmissionScope? _selectedScope;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: _generateId());
    final scopes = DomainScopeHelper.scopesForDomain(_selectedDomain);
    _selectedScope = scopes.first;
  }

  @override
  void dispose() {
    _idController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _unitController.dispose();
    _factorController.dispose();
    _factorSourceController.dispose();
    _collectionMethodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF81C784), Color(0xFF388E3C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Registrar nueva medición',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Captura actividades del ciclo de vida de software y la infraestructura digital.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _idController,
                    decoration: const InputDecoration(
                      labelText: 'Identificador',
                      hintText: 'Ej. runtime-cdn-002',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Ingresa un identificador único';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Descripción',
                      hintText: 'Describe la actividad medida',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Detalla la actividad';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<EmissionDomain>(
                    initialValue: _selectedDomain,
                    items: EmissionDomain.values
                        .map(
                          (domain) => DropdownMenuItem(
                            value: domain,
                            child: Text(domain.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedDomain = value;
                        final scopes =
                            DomainScopeHelper.scopesForDomain(_selectedDomain);
                        _selectedScope = scopes.first;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Dominio',
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<EmissionScope>(
                    initialValue: _selectedScope,
                    items: DomainScopeHelper.scopesForDomain(_selectedDomain)
                        .map(
                          (scope) => DropdownMenuItem(
                            value: scope,
                            child: Text(scope.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedScope = value);
                      }
                    },
                    decoration: const InputDecoration(
                      labelText: 'Alcance',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _quantityController,
                    decoration: const InputDecoration(
                      labelText: 'Cantidad registrada',
                      hintText: 'Ej. 4500',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      final parsed = double.tryParse(
                        (value ?? '').replaceAll(',', '.'),
                      );
                      if (parsed == null || parsed <= 0) {
                        return 'Ingresa un número mayor a cero';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _unitController,
                    decoration: const InputDecoration(
                      labelText: 'Unidad',
                      hintText: 'Ej. kWh, GB, minutos',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Define la unidad';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _factorController,
                    decoration: const InputDecoration(
                      labelText: 'Factor de emisión (kgCO2e por unidad)',
                      hintText: 'Ej. 0.005',
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      final parsed = double.tryParse(
                        (value ?? '').replaceAll(',', '.'),
                      );
                      if (parsed == null || parsed <= 0) {
                        return 'Ingresa un factor válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _factorSourceController,
                    decoration: const InputDecoration(
                      labelText: 'Fuente del factor',
                      hintText: 'Ej. Inventario de emisiones 2024',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Incluye la fuente de referencia';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _collectionMethodController,
                    decoration: const InputDecoration(
                      labelText: 'Método de recolección',
                      hintText: 'Ej. Telemetría, encuestas, facturación',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Describe cómo se obtuvo el dato';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.save_alt),
                      label: const Text('Guardar medición'),
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    if (_selectedScope == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un alcance válido.')),
      );
      return;
    }

    final measurement = ActivityMeasurement(
      id: _idController.text.trim(),
      description: _descriptionController.text.trim(),
      domain: _selectedDomain,
      scope: _selectedScope!,
      activityData: ActivityData(
        quantity: double.parse(_quantityController.text.replaceAll(',', '.')),
        unit: _unitController.text.trim(),
        collectionMethod: _collectionMethodController.text.trim(),
      ),
      emissionFactor: EmissionFactor(
        source: _factorSourceController.text.trim(),
        unit: 'kgCO2e/${_unitController.text.trim()}',
        kgCo2ePerUnit:
            double.parse(_factorController.text.replaceAll(',', '.')),
      ),
    );

    widget.onCreate(measurement);
    _formKey.currentState?.reset();
    setState(() {
      _idController.text = _generateId();
      _selectedDomain = EmissionDomain.itInfrastructure;
      final scopes = DomainScopeHelper.scopesForDomain(_selectedDomain);
      _selectedScope = scopes.first;
    });
    _descriptionController.clear();
    _quantityController.clear();
    _unitController.clear();
    _factorController.clear();
    _factorSourceController.clear();
    _collectionMethodController.clear();
  }

  String _generateId() {
    final now = DateTime.now();
    return 'act-${now.millisecondsSinceEpoch}';
  }
}
