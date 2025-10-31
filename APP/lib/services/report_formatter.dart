import 'package:intl/intl.dart';

import '../models/emission_report.dart';
import '../models/emission_category.dart';

/// Formats emission reports into human-readable tables for CLI output.
class ReportFormatter {
  ReportFormatter()
      : _numberFormat = NumberFormat.decimalPattern('es_ES');

  final NumberFormat _numberFormat;

  String formatSummary(EmissionReport report) {
    final buffer = StringBuffer()
      ..writeln('===== Resumen de Emisiones =====')
      ..writeln('Total: ${_kg(report.totalKgCo2e)} kgCO2e');

    buffer.writeln('\n-- Por Dominio --');
    report.totalByDomain.forEach((domain, value) {
      buffer.writeln('${domain.label.padRight(32)} ${_kg(value)} kgCO2e');
    });

    buffer.writeln('\n-- Por Alcance --');
    report.totalByScope.forEach((scope, value) {
      buffer.writeln('${scope.label.padRight(32)} ${_kg(value)} kgCO2e');
    });

    return buffer.toString();
  }

  String _kg(double value) => _numberFormat.format(value);
}
