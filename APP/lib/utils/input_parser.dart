import 'dart:io';

/// Helper to read user input with validation.
class InputParser {
  const InputParser();

  String prompt(String message, {String? defaultValue}) {
    stdout.write('$message${defaultValue != null ? " [$defaultValue]" : ''}: ');
    final input = stdin.readLineSync();
    if (input == null || input.trim().isEmpty) {
      if (defaultValue != null) {
        return defaultValue;
      }
      stdout.writeln('Entrada vacía, intenta de nuevo.');
      return prompt(message, defaultValue: defaultValue);
    }
    return input.trim();
  }

  double promptDouble(String message, {double? defaultValue}) {
    final raw = prompt(
      message,
      defaultValue: defaultValue != null ? '$defaultValue' : null,
    );
    final value = double.tryParse(raw.replaceAll(',', '.'));
    if (value == null) {
      stdout.writeln('Valor no numérico, intenta de nuevo.');
      return promptDouble(message, defaultValue: defaultValue);
    }
    return value;
  }
}
