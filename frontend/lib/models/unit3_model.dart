// lib/models/unit3_model.dart

class Unit3RelationsResult {
  final ZeroOneMatrixData zeroOneMatrix;
  final List<RelationPropertyData> relationProperties;
  final bool isEquivalenceRelation;
  final List<EquivalencePartitionData> equivalencePartitions;
  final FunctionPropertyData cardFunctionAnalysis;
  final List<PigeonHoleViolationData> pigeonHoleAnalysis;
  final String hasseDiagramBase64;

  Unit3RelationsResult({
    required this.zeroOneMatrix,
    required this.relationProperties,
    required this.isEquivalenceRelation,
    required this.equivalencePartitions,
    required this.cardFunctionAnalysis,
    required this.pigeonHoleAnalysis,
    required this.hasseDiagramBase64,
  });

  factory Unit3RelationsResult.fromJson(Map<String, dynamic> json) {
    return Unit3RelationsResult(
      zeroOneMatrix: ZeroOneMatrixData.fromJson(json['zero_one_matrix'] ?? {}),
      relationProperties: (json['relation_properties'] as List? ?? [])
          .map((e) => RelationPropertyData.fromJson(e))
          .toList(),
      isEquivalenceRelation: json['is_equivalence_relation'] ?? false,
      equivalencePartitions: (json['equivalence_partitions'] as List? ?? [])
          .map((e) => EquivalencePartitionData.fromJson(e))
          .toList(),
      cardFunctionAnalysis: FunctionPropertyData.fromJson(json['card_function_analysis'] ?? {}),
      pigeonHoleAnalysis: (json['pigeon_hole_analysis'] as List? ?? [])
          .map((e) => PigeonHoleViolationData.fromJson(e))
          .toList(),
      hasseDiagramBase64: json['hasse_diagram_base64'] ?? '',
    );
  }
}

class ZeroOneMatrixData {
  final List<String> rowStudents;
  final List<String> colBooks;
  final List<List<int>> matrix;

  ZeroOneMatrixData({
    required this.rowStudents,
    required this.colBooks,
    required this.matrix,
  });

  factory ZeroOneMatrixData.fromJson(Map<String, dynamic> json) {
    return ZeroOneMatrixData(
      rowStudents: List<String>.from(json['row_students'] ?? []),
      colBooks: List<String>.from(json['col_books'] ?? []),
      matrix: (json['matrix'] as List? ?? [])
          .map((r) => List<int>.from(r))
          .toList(),
    );
  }
}

class RelationPropertyData {
  final String name;
  final bool holds;
  final String formalDefinition;
  final String explanation;

  RelationPropertyData({
    required this.name,
    required this.holds,
    required this.formalDefinition,
    required this.explanation,
  });

  factory RelationPropertyData.fromJson(Map<String, dynamic> json) {
    return RelationPropertyData(
      name: json['name'] ?? '',
      holds: json['holds'] ?? false,
      formalDefinition: json['formal_definition'] ?? '',
      explanation: json['explanation'] ?? '',
    );
  }
}

class EquivalencePartitionData {
  final String partitionLabel;
  final int semester;
  final List<String> students;

  EquivalencePartitionData({
    required this.partitionLabel,
    required this.semester,
    required this.students,
  });

  factory EquivalencePartitionData.fromJson(Map<String, dynamic> json) {
    return EquivalencePartitionData(
      partitionLabel: json['partition_label'] ?? '',
      semester: json['semester'] ?? 0,
      students: List<String>.from(json['students'] ?? []),
    );
  }
}

class FunctionPropertyData {
  final int domainSize;
  final int codomainSize;
  final bool isInjective;
  final bool isSurjective;
  final bool isBijective;
  final Map<String, String> inverseMapping;
  final String formalProof;

  FunctionPropertyData({
    required this.domainSize,
    required this.codomainSize,
    required this.isInjective,
    required this.isSurjective,
    required this.isBijective,
    required this.inverseMapping,
    required this.formalProof,
  });

  factory FunctionPropertyData.fromJson(Map<String, dynamic> json) {
    return FunctionPropertyData(
      domainSize: json['domain_size'] ?? 0,
      codomainSize: json['codomain_size'] ?? 0,
      isInjective: json['is_injective'] ?? false,
      isSurjective: json['is_surjective'] ?? false,
      isBijective: json['is_bijective'] ?? false,
      inverseMapping: Map<String, String>.from(json['inverse_mapping'] ?? {}),
      formalProof: json['formal_proof'] ?? '',
    );
  }
}

class PigeonHoleViolationData {
  final String bookId;
  final String bookTitle;
  final int pigeonsReservations;
  final int pigeonholesAvailableCopies;
  final double contentionRatio;
  final int minStudentsPerCopy;
  final String alertMessage;

  PigeonHoleViolationData({
    required this.bookId,
    required this.bookTitle,
    required this.pigeonsReservations,
    required this.pigeonholesAvailableCopies,
    required this.contentionRatio,
    required this.minStudentsPerCopy,
    required this.alertMessage,
  });

  factory PigeonHoleViolationData.fromJson(Map<String, dynamic> json) {
    return PigeonHoleViolationData(
      bookId: json['book_id'] ?? '',
      bookTitle: json['book_title'] ?? '',
      pigeonsReservations: json['pigeons_reservations'] ?? 0,
      pigeonholesAvailableCopies: json['pigeonholes_available_copies'] ?? 0,
      contentionRatio: (json['contention_ratio'] as num? ?? 0.0).toDouble(),
      minStudentsPerCopy: json['min_students_per_copy'] ?? 0,
      alertMessage: json['alert_message'] ?? '',
    );
  }
}
