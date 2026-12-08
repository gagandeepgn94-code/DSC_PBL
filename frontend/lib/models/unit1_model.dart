// lib/models/unit1_model.dart

class Unit1EvaluationResult {
  final String studentId;
  final String studentName;
  final String bookId;
  final String bookTitle;
  final Map<String, PropositionItem> propositions;
  final String decision;
  final String reason;
  final Map<String, String> simplifiedExpressions;
  final List<InferenceStepItem> inferenceTrace;
  final List<TruthTableRowItem> truthTable;

  Unit1EvaluationResult({
    required this.studentId,
    required this.studentName,
    required this.bookId,
    required this.bookTitle,
    required this.propositions,
    required this.decision,
    required this.reason,
    required this.simplifiedExpressions,
    required this.inferenceTrace,
    required this.truthTable,
  });

  factory Unit1EvaluationResult.fromJson(Map<String, dynamic> json) {
    final props = <String, PropositionItem>{};
    if (json['propositions'] != null) {
      (json['propositions'] as Map<String, dynamic>).forEach((k, v) {
        props[k] = PropositionItem.fromJson(v);
      });
    }

    return Unit1EvaluationResult(
      studentId: json['student_id'] ?? '',
      studentName: json['student_name'] ?? '',
      bookId: json['book_id'] ?? '',
      bookTitle: json['book_title'] ?? '',
      propositions: props,
      decision: json['decision'] ?? 'DENIED',
      reason: json['reason'] ?? '',
      simplifiedExpressions: Map<String, String>.from(json['simplified_expressions'] ?? {}),
      inferenceTrace: (json['inference_trace'] as List? ?? [])
          .map((e) => InferenceStepItem.fromJson(e))
          .toList(),
      truthTable: (json['truth_table'] as List? ?? [])
          .map((e) => TruthTableRowItem.fromJson(e))
          .toList(),
    );
  }
}

class PropositionItem {
  final String name;
  final bool value;
  final String fact;

  PropositionItem({
    required this.name,
    required this.value,
    required this.fact,
  });

  factory PropositionItem.fromJson(Map<String, dynamic> json) {
    return PropositionItem(
      name: json['name'] ?? '',
      value: json['value'] ?? false,
      fact: json['fact'] ?? '',
    );
  }
}

class InferenceStepItem {
  final int step;
  final String statement;
  final String rule;
  final String symbolic;

  InferenceStepItem({
    required this.step,
    required this.statement,
    required this.rule,
    required this.symbolic,
  });

  factory InferenceStepItem.fromJson(Map<String, dynamic> json) {
    return InferenceStepItem(
      step: json['step'] ?? 0,
      statement: json['statement'] ?? '',
      rule: json['rule'] ?? '',
      symbolic: json['symbolic'] ?? '',
    );
  }
}

class TruthTableRowItem {
  final int rowId;
  final int P;
  final int Q;
  final int R;
  final int S;
  final int issue;
  final int reserve;
  final String decision;
  final bool isCurrentState;

  TruthTableRowItem({
    required this.rowId,
    required this.P,
    required this.Q,
    required this.R,
    required this.S,
    required this.issue,
    required this.reserve,
    required this.decision,
    required this.isCurrentState,
  });

  factory TruthTableRowItem.fromJson(Map<String, dynamic> json) {
    return TruthTableRowItem(
      rowId: json['row_id'] ?? 0,
      P: json['P'] ?? 0,
      Q: json['Q'] ?? 0,
      R: json['R'] ?? 0,
      S: json['S'] ?? 0,
      issue: json['issue'] ?? 0,
      reserve: json['reserve'] ?? 0,
      decision: json['decision'] ?? '',
      isCurrentState: json['is_current_state'] ?? false,
    );
  }
}
