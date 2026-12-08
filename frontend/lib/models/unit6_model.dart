// lib/models/unit6_model.dart

class Unit6OptimizationResult {
  final SymbolicAnalysisData symbolicAnalysis;
  final LagrangeResultData lagrangeMultipliers;
  final Map<String, dynamic> unconstrainedMinimum;
  final Map<String, dynamic> gradientDescent;
  final String convergenceContourPlotBase64;

  Unit6OptimizationResult({
    required this.symbolicAnalysis,
    required this.lagrangeMultipliers,
    required this.unconstrainedMinimum,
    required this.gradientDescent,
    required this.convergenceContourPlotBase64,
  });

  factory Unit6OptimizationResult.fromJson(Map<String, dynamic> json) {
    return Unit6OptimizationResult(
      symbolicAnalysis: SymbolicAnalysisData.fromJson(json['symbolic_analysis'] ?? {}),
      lagrangeMultipliers: LagrangeResultData.fromJson(json['lagrange_multipliers'] ?? {}),
      unconstrainedMinimum: Map<String, dynamic>.from(json['unconstrained_minimum'] ?? {}),
      gradientDescent: Map<String, dynamic>.from(json['gradient_descent'] ?? {}),
      convergenceContourPlotBase64: json['convergence_contour_plot_base64'] ?? '',
    );
  }
}

class SymbolicAnalysisData {
  final String costFunctionLatex;
  final String costFunctionStr;
  final String gradientVectorLatex;
  final String hessianMatrixLatex;
  final List<double> hessianEigenvalues;
  final bool isStrictlyConvex;
  final String convexityInterpretation;

  SymbolicAnalysisData({
    required this.costFunctionLatex,
    required this.costFunctionStr,
    required this.gradientVectorLatex,
    required this.hessianMatrixLatex,
    required this.hessianEigenvalues,
    required this.isStrictlyConvex,
    required this.convexityInterpretation,
  });

  factory SymbolicAnalysisData.fromJson(Map<String, dynamic> json) {
    return SymbolicAnalysisData(
      costFunctionLatex: json['cost_function_latex'] ?? '',
      costFunctionStr: json['cost_function_str'] ?? '',
      gradientVectorLatex: json['gradient_vector_latex'] ?? '',
      hessianMatrixLatex: json['hessian_matrix_latex'] ?? '',
      hessianEigenvalues: (json['hessian_eigenvalues'] as List? ?? [])
          .map((e) => (e as num).toDouble())
          .toList(),
      isStrictlyConvex: json['is_strictly_convex'] ?? false,
      convexityInterpretation: json['convexity_interpretation'] ?? '',
    );
  }
}

class LagrangeResultData {
  final String constraintEquation;
  final double optimalX1;
  final double optimalX2;
  final double lambdaShadowPrice;
  final double minimumConstrainedCost;
  final List<String> derivationSteps;

  LagrangeResultData({
    required this.constraintEquation,
    required this.optimalX1,
    required this.optimalX2,
    required this.lambdaShadowPrice,
    required this.minimumConstrainedCost,
    required this.derivationSteps,
  });

  factory LagrangeResultData.fromJson(Map<String, dynamic> json) {
    return LagrangeResultData(
      constraintEquation: json['constraint_equation'] ?? '',
      optimalX1: (json['optimal_x1'] as num? ?? 0.0).toDouble(),
      optimalX2: (json['optimal_x2'] as num? ?? 0.0).toDouble(),
      lambdaShadowPrice: (json['lambda_shadow_price'] as num? ?? 0.0).toDouble(),
      minimumConstrainedCost: (json['minimum_constrained_cost'] as num? ?? 0.0).toDouble(),
      derivationSteps: List<String>.from(json['derivation_steps'] ?? []),
    );
  }
}
