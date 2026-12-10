// lib/screens/unit1_logic_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/section_header.dart';
import '../theme/app_theme.dart';

class Unit1LogicScreen extends StatefulWidget {
  const Unit1LogicScreen({super.key});

  @override
  State<Unit1LogicScreen> createState() => _Unit1LogicScreenState();
}

class _Unit1LogicScreenState extends State<Unit1LogicScreen> {
  String selectedStudent = "S101";
  String selectedBook = "B101";
  int maxLimit = 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (!prov.isLibrarian && prov.currentUser?.studentId != null) {
        setState(() => selectedStudent = prov.currentUser!.studentId!);
      }
      if (prov.overview == null) {
        prov.loadOverview();
      }
      if (prov.unit1Result == null) {
        prov.evaluateUnit1(studentId: selectedStudent, bookId: selectedBook, maxBorrowLimit: maxLimit);
      }
    });
  }

  void _runEvaluation() {
    final prov = Provider.of<LibraryProvider>(context, listen: false);
    prov.evaluateUnit1(studentId: selectedStudent, bookId: selectedBook, maxBorrowLimit: maxLimit);
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);
    final ov = prov.overview;
    final res = prov.unit1Result;

    final studentList = ov?.students ?? [];
    final bookList = ov?.books ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const SectionHeader(
            title: "Unit 1: Propositional Logic & Automated Inference",
            subtitle: "SymPy Boolean Simplification, Modus Ponens Derivations & 16-Row Truth Table Verification",
          ),

          // Control Panel Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Evaluate Transaction Propositional State",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 650;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Student Dropdown
                          SizedBox(
                            width: isWide ? 220 : double.infinity,
                            child: DropdownButtonFormField<String>(
                              value: studentList.any((s) => s.studentId == selectedStudent) ? selectedStudent : null,
                              decoration: InputDecoration(
                                labelText: prov.isLibrarian ? "Select Student" : "Student (Locked to Self)",
                              ),
                              items: studentList.map((s) {
                                return DropdownMenuItem(
                                  value: s.studentId,
                                  child: Text("${s.studentId}: ${s.name}"),
                                );
                              }).toList(),
                              onChanged: prov.isLibrarian
                                  ? (val) {
                                      if (val != null) setState(() => selectedStudent = val);
                                    }
                                  : null,
                            ),
                          ),

                          // Book Dropdown
                          SizedBox(
                            width: isWide ? 260 : double.infinity,
                            child: DropdownButtonFormField<String>(
                              value: selectedBook,
                              decoration: const InputDecoration(labelText: "Select Book"),
                              items: bookList.map((b) {
                                return DropdownMenuItem(
                                  value: b.bookId,
                                  child: Text("${b.bookId}: ${b.title.length > 20 ? '${b.title.substring(0, 20)}...' : b.title}"),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => selectedBook = val);
                              },
                            ),
                          ),

                          // Max Limit
                          SizedBox(
                            width: isWide ? 130 : double.infinity,
                            child: DropdownButtonFormField<int>(
                              value: maxLimit,
                              decoration: const InputDecoration(labelText: "Borrow Limit"),
                              items: [2, 3, 4, 5].map((l) {
                                return DropdownMenuItem(value: l, child: Text("$l books"));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => maxLimit = val);
                              },
                            ),
                          ),

                          // Evaluate Button
                          ElevatedButton.icon(
                            onPressed: prov.isLoadingUnit1 ? null : _runEvaluation,
                            icon: prov.isLoadingUnit1
                                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                : const Icon(Icons.play_arrow),
                            label: const Text("Evaluate Logic"),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          if (prov.isLoadingUnit1) ...[
            const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator())),
          ] else if (prov.unit1Error != null) ...[
            Center(child: Text("Error: ${prov.unit1Error}", style: const TextStyle(color: AppTheme.error))),
          ] else if (res != null) ...[
            // Decision Badge Banner
            _buildDecisionBanner(res),
            const SizedBox(height: 24),

            // Propositions State Cards
            const SectionHeader(
              title: "Atomic Propositions Evaluation",
              subtitle: "Individual truth assignments evaluated from real-time database rows",
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: isWide ? 1.8 : 1.4,
                  children: [
                    _buildPropCard("P", res.propositions["P"]),
                    _buildPropCard("Q", res.propositions["Q"]),
                    _buildPropCard("R", res.propositions["R"]),
                    _buildPropCard("S", res.propositions["S"]),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // SymPy Boolean Simplification Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.functions, color: AppTheme.primary),
                        const SizedBox(width: 10),
                        const Text(
                          "SymPy Boolean Formula Simplification",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildFormulaRow("Issue Rule (DNF / CNF)", res.simplifiedExpressions["issue_rule_dnf"] ?? "P ∧ Q ∧ R ∧ S"),
                    _buildFormulaRow("Reserve Rule (Simplified)", res.simplifiedExpressions["reserve_rule_simplified"] ?? "P ∧ ¬Q ∧ R ∧ S"),
                    _buildFormulaRow("General Eligibility Coverage", res.simplifiedExpressions["eligibility_coverage"] ?? "P ∧ R ∧ S"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Rules of Inference Trace (Modus Ponens)
            const SectionHeader(
              title: "Step-by-Step Rules of Inference Trace",
              subtitle: "Formal logical deduction using Modus Ponens [(A → B) ∧ A] ⊢ B",
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: res.inferenceTrace.map((step) {
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: AppTheme.primary,
                            child: Text("${step.step}", style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.rule,
                                  style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(height: 4),
                                Text(step.statement, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13)),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Color(0xFFE2E8F0),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    step.symbolic,
                                    style: const TextStyle(fontFamily: 'monospace', color: AppTheme.secondary, fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 16-Row Truth Table
            const SectionHeader(
              title: "Full 16-Row Truth Table (Highlighted Current State)",
              subtitle: "All permutations of (P, Q, R, S) showing deterministic policy outputs",
            ),
            Card(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                  columns: const [
                    DataColumn(label: Text("Row #", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("P (Active)", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("Q (Stock)", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("R (No Fine)", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("S (Limit)", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("P∧Q∧R∧S", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("P∧¬Q∧R∧S", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("System Decision", style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: res.truthTable.map((row) {
                    final isCurrent = row.isCurrentState;
                    final rowColor = isCurrent
                        ? WidgetStateProperty.all(AppTheme.primary.withOpacity(0.18))
                        : null;

                    return DataRow(
                      color: rowColor,
                      cells: [
                        DataCell(
                          Row(
                            children: [
                              Text("${row.rowId}", style: TextStyle(fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal)),
                              if (isCurrent) ...[
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_right_alt, color: AppTheme.primary, size: 18),
                                const Text(" Current", style: TextStyle(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ],
                          ),
                        ),
                        DataCell(Text("${row.P}", style: TextStyle(color: row.P == 1 ? AppTheme.secondary : AppTheme.error))),
                        DataCell(Text("${row.Q}", style: TextStyle(color: row.Q == 1 ? AppTheme.secondary : AppTheme.error))),
                        DataCell(Text("${row.R}", style: TextStyle(color: row.R == 1 ? AppTheme.secondary : AppTheme.error))),
                        DataCell(Text("${row.S}", style: TextStyle(color: row.S == 1 ? AppTheme.secondary : AppTheme.error))),
                        DataCell(Text("${row.issue}", style: TextStyle(fontWeight: row.issue == 1 ? FontWeight.bold : FontWeight.normal))),
                        DataCell(Text("${row.reserve}", style: TextStyle(fontWeight: row.reserve == 1 ? FontWeight.bold : FontWeight.normal))),
                        DataCell(
                          Text(
                            row.decision,
                            style: TextStyle(
                              color: row.decision == "APPROVED_FOR_ISSUE"
                                  ? AppTheme.secondary
                                  : (row.decision == "ELIGIBLE_FOR_RESERVATION" ? AppTheme.warning : const Color(0xFF94A3B8)),
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDecisionBanner(res) {
    Color bannerColor;
    IconData icon;
    if (res.decision == "APPROVED_FOR_ISSUE") {
      bannerColor = AppTheme.secondary;
      icon = Icons.check_circle_outline;
    } else if (res.decision == "ELIGIBLE_FOR_RESERVATION") {
      bannerColor = AppTheme.warning;
      icon = Icons.schedule;
    } else {
      bannerColor = AppTheme.error;
      icon = Icons.cancel_outlined;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bannerColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: bannerColor, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: bannerColor, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  res.decision.replaceAll('_', ' '),
                  style: TextStyle(
                    color: bannerColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  res.reason,
                  style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPropCard(String symbol, prop) {
    final bool val = prop?.value ?? false;
    final color = val ? AppTheme.secondary : AppTheme.error;

    return Card(
      color: const Color(0xFFF8FAFC),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Proposition $symbol",
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: color),
                  ),
                  child: Text(
                    val ? "TRUE (1)" : "FALSE (0)",
                    style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            Text(
              prop?.name ?? "",
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.w600),
            ),
            Text(
              prop?.fact ?? "",
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 10, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaRow(String label, String formula) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                formula,
                style: const TextStyle(color: AppTheme.primary, fontFamily: 'monospace', fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
