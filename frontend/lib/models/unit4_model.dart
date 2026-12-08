// lib/models/unit4_model.dart

class Unit4ForecastResult {
  final FirstOrderSolutionData firstOrderResult;
  final SecondOrderSolutionData secondOrderResult;
  final String libraryInterpretation;

  Unit4ForecastResult({
    required this.firstOrderResult,
    required this.secondOrderResult,
    required this.libraryInterpretation,
  });

  factory Unit4ForecastResult.fromJson(Map<String, dynamic> json) {
    return Unit4ForecastResult(
      firstOrderResult: FirstOrderSolutionData.fromJson(json['first_order_result'] ?? {}),
      secondOrderResult: SecondOrderSolutionData.fromJson(json['second_order_result'] ?? {}),
      libraryInterpretation: json['library_interpretation'] ?? '',
    );
  }
}

class TimeSeriesPointData {
  final int period;
  final double value;

  TimeSeriesPointData({required this.period, required this.value});

  factory TimeSeriesPointData.fromJson(Map<String, dynamic> json) {
    return TimeSeriesPointData(
      period: json['period'] ?? 0,
      value: (json['value'] as num? ?? 0.0).toDouble(),
    );
  }
}

class FirstOrderSolutionData {
  final String recurrenceEquation;
  final String closedFormFormula;
  final String? steadyStateOrLimit;
  final List<String> derivationSteps;
  final List<TimeSeriesPointData> forecastSeries;

  FirstOrderSolutionData({
    required this.recurrenceEquation,
    required this.closedFormFormula,
    this.steadyStateOrLimit,
    required this.derivationSteps,
    required this.forecastSeries,
  });

  factory FirstOrderSolutionData.fromJson(Map<String, dynamic> json) {
    return FirstOrderSolutionData(
      recurrenceEquation: json['recurrence_equation'] ?? '',
      closedFormFormula: json['closed_form_formula'] ?? '',
      steadyStateOrLimit: json['steady_state_or_limit'],
      derivationSteps: List<String>.from(json['derivation_steps'] ?? []),
      forecastSeries: (json['forecast_series'] as List? ?? [])
          .map((e) => TimeSeriesPointData.fromJson(e))
          .toList(),
    );
  }
}

class SecondOrderSolutionData {
  final String recurrenceEquation;
  final String characteristicEquation;
  final double discriminant;
  final String rootsType;
  final List<String> roots;
  final Map<String, dynamic> constants;
  final String closedFormFormula;
  final List<String> derivationSteps;
  final List<TimeSeriesPointData> forecastSeries;

  SecondOrderSolutionData({
    required this.recurrenceEquation,
    required this.characteristicEquation,
    required this.discriminant,
    required this.rootsType,
    required this.roots,
    required this.constants,
    required this.closedFormFormula,
    required this.derivationSteps,
    required this.forecastSeries,
  });

  factory SecondOrderSolutionData.fromJson(Map<String, dynamic> json) {
    return SecondOrderSolutionData(
      recurrenceEquation: json['recurrence_equation'] ?? '',
      characteristicEquation: json['characteristic_equation'] ?? '',
      discriminant: (json['discriminant'] as num? ?? 0.0).toDouble(),
      rootsType: json['roots_type'] ?? '',
      roots: List<String>.from(json['roots'] ?? []),
      constants: Map<String, dynamic>.from(json['constants'] ?? {}),
      closedFormFormula: json['closed_form_formula'] ?? '',
      derivationSteps: List<String>.from(json['derivation_steps'] ?? []),
      forecastSeries: (json['forecast_series'] as List? ?? [])
          .map((e) => TimeSeriesPointData.fromJson(e))
          .toList(),
    );
  }
}
