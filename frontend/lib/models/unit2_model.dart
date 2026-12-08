// lib/models/unit2_model.dart

class Unit2CombinatoricsResult {
  final Map<String, dynamic> sumRule;
  final Map<String, dynamic> productRule;
  final Map<String, dynamic> permutations;
  final Map<String, dynamic> combinations;
  final Map<String, dynamic> combinationsWithRepetition;
  final Map<String, dynamic> binomialExpansion;
  final Map<String, dynamic> mathematicalInduction;
  final Map<String, dynamic> wellOrderingPrinciple;

  Unit2CombinatoricsResult({
    required this.sumRule,
    required this.productRule,
    required this.permutations,
    required this.combinations,
    required this.combinationsWithRepetition,
    required this.binomialExpansion,
    required this.mathematicalInduction,
    required this.wellOrderingPrinciple,
  });

  factory Unit2CombinatoricsResult.fromJson(Map<String, dynamic> json) {
    return Unit2CombinatoricsResult(
      sumRule: Map<String, dynamic>.from(json['sum_rule'] ?? {}),
      productRule: Map<String, dynamic>.from(json['product_rule'] ?? {}),
      permutations: Map<String, dynamic>.from(json['permutations_P_n_k'] ?? {}),
      combinations: Map<String, dynamic>.from(json['combinations_C_n_k'] ?? {}),
      combinationsWithRepetition: Map<String, dynamic>.from(json['combinations_with_repetition'] ?? {}),
      binomialExpansion: Map<String, dynamic>.from(json['binomial_expansion'] ?? {}),
      mathematicalInduction: Map<String, dynamic>.from(json['mathematical_induction'] ?? {}),
      wellOrderingPrinciple: Map<String, dynamic>.from(json['well_ordering_principle'] ?? {}),
    );
  }
}
