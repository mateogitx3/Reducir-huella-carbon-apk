import 'dart:io';

import 'package:aplicacion_ambiental/data/sample_data.dart';
import 'package:aplicacion_ambiental/models/activity_measurement.dart';
import 'package:aplicacion_ambiental/models/emission_category.dart';
import 'package:aplicacion_ambiental/models/emission_factor.dart';
import 'package:aplicacion_ambiental/services/carbon_calculator.dart';
import 'package:aplicacion_ambiental/services/recommendation_engine.dart';
import 'package:aplicacion_ambiental/services/report_formatter.dart';
import 'package:aplicacion_ambiental/utils/domain_scope_helper.dart';
import 'package:aplicacion_ambiental/utils/input_parser.dart';

void main(List<String> args) {
  final dataset = SampleData.defaultMeasurements();
  final calculator = CarbonCalculator(dataset);
  const input = InputParser();
  final formatter = ReportFormatter();

  stdout.writeln('Plataforma de Gestión de Huella de Carbono - Industria Software');

  var exit = false;
  while (!exit) {
    stdout.writeln('\nSelecciona una opción:');
    stdout.writeln('1) Ver resumen de emisiones');
    stdout.writeln('2) Agregar nueva medición');
    stdout.writeln('3) Simular reducción por dominio');
    stdout.writeln('4) Obtener recomendaciones');
    stdout.writeln('5) Listar mediciones registradas');
    stdout.writeln('0) Salir');

    final option = stdin.readLineSync();
    switch (option) {
      case '1':
        final report = calculator.buildReport();
        stdout.writeln(formatter.formatSummary(report));
        break;
      case '2':
        _handleAddMeasurement(input, calculator);
        break;
      case '3':
        _handleSimulation(input, calculator);
        break;
      case '4':
        final report = calculator.buildReport();
        final engine = RecommendationEngine(report);
        stdout.writeln('===== Recomendaciones =====');
        for (final recommendation in engine.recommendations()) {
          stdout.writeln('- $recommendation');
        }
        break;
      case '5':
        _printMeasurements(calculator.measurements);
        break;
      case '0':
        exit = true;
        stdout.writeln('Hasta pronto.');
        break;
      default:
        stdout.writeln('Opción no válida.');
    }
  }
}

void _handleAddMeasurement(InputParser input, CarbonCalculator calculator) {
  stdout.writeln('\n=== Nueva medición ===');
  final id = input.prompt('Identificador único');
  final description = input.prompt('Descripción de la actividad');

  final domain = _chooseDomain(input);
  final scope = _chooseScope(input, domain);

  final quantity = input.promptDouble('Cantidad registrada');
  final unit = input.prompt('Unidad asociada (kWh, GB, minutos)');
  final factor = input.promptDouble('Factor de emisión (kgCO2e por unidad)');
  final factorSource = input.prompt('Fuente del factor de emisión');

  final measurement = ActivityMeasurement(
    id: id,
    description: description,
    domain: domain,
    scope: scope,
    activityData: ActivityData(
      quantity: quantity,
      unit: unit,
      collectionMethod: input.prompt('Método de recolección de datos'),
    ),
    emissionFactor: EmissionFactor(
      source: factorSource,
      unit: 'kgCO2e/$unit',
      kgCo2ePerUnit: factor,
    ),
  );

  calculator.addMeasurement(measurement);
  stdout.writeln('Medición agregada correctamente.');
}

void _handleSimulation(InputParser input, CarbonCalculator calculator) {
  stdout.writeln('\n=== Simulación de reducción ===');
  final domain = _chooseDomain(input);
  final efficiency = input.promptDouble(
    'Porcentaje de mejora esperado (0-100)',
  );

  final reduction = calculator.simulateReduction(
    domain: domain,
    efficiencyGain: (efficiency / 100).clamp(0, 1),
  );

  stdout.writeln(
    'Reducción potencial: ${reduction.toStringAsFixed(2)} kgCO2e en ${domain.label}',
  );
}

EmissionDomain _chooseDomain(InputParser input) {
  stdout.writeln('\nSelecciona dominio:');
  for (final domain in EmissionDomain.values) {
    stdout.writeln('[${domain.index}] ${domain.label}');
  }
  final option = input.prompt('Dominio').trim();
  final index = int.tryParse(option);
  if (index == null || index < 0 || index >= EmissionDomain.values.length) {
    stdout.writeln('Selección inválida.');
    return _chooseDomain(input);
  }
  return EmissionDomain.values[index];
}

EmissionScope _chooseScope(InputParser input, EmissionDomain domain) {
  stdout.writeln('\nSelecciona alcance para ${domain.label}:');
  final scopes = DomainScopeHelper.scopesForDomain(domain);
  for (var i = 0; i < scopes.length; i++) {
    stdout.writeln('[$i] ${scopes[i].label}');
  }
  final option = input.prompt('Alcance').trim();
  final index = int.tryParse(option);
  if (index == null || index < 0 || index >= scopes.length) {
    stdout.writeln('Selección inválida.');
    return _chooseScope(input, domain);
  }
  return scopes[index];
}

void _printMeasurements(List<ActivityMeasurement> measurements) {
  stdout.writeln('\n=== Mediciones registradas ===');
  for (final measurement in measurements) {
    stdout.writeln(
      '[${measurement.id}] ${measurement.description}\n'
      '  Dominio: ${measurement.domain.label}\n'
      '  Alcance: ${measurement.scope.label}\n'
      '  Cantidad: ${measurement.activityData.quantity} '
      '${measurement.activityData.unit}\n'
      '  Factor: ${measurement.emissionFactor.kgCo2ePerUnit} '
      '${measurement.emissionFactor.unit}\n'
      '  Emisiones: ${measurement.emissionsKgCo2e.toStringAsFixed(2)} kgCO2e\n',
    );
  }
}
