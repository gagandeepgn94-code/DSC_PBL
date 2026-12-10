// lib/screens/unit2_combinatorics_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/section_header.dart';
import '../theme/app_theme.dart';

class Unit2CombinatoricsScreen extends StatefulWidget {
  const Unit2CombinatoricsScreen({super.key});

  @override
  State<Unit2CombinatoricsScreen> createState() => _Unit2CombinatoricsScreenState();
}

class _Unit2CombinatoricsScreenState extends State<Unit2CombinatoricsScreen> {
  double nBooks = 8;
  double kSelect = 3;
  double inductionN = 10;
  List<int> bookedSlots = [1, 2, 3, 5, 6, 8];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (prov.unit2Result == null) {
        prov.analyzeUnit2(
          nBooks: nBooks.toInt(),
          kSelect: kSelect.toInt(),
          inductionN: inductionN.toInt(),
          bookedSlots: bookedSlots,
        );
      }
    });
  }

  void _triggerAnalysis() {
    final prov = Provider.of<LibraryProvider>(context, listen: false);
    prov.analyzeUnit2(
      nBooks: nBooks.toInt(),
      kSelect: kSelect.toInt(),
      inductionN: inductionN.toInt(),
      bookedSlots: bookedSlots,
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);
    final res = prov.unit2Result;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const SectionHeader(
            title: "Unit 2: Counting, Combinatorics & Formal Induction",
            subtitle: "Sum & Product Rules, Binomial Theorem, Mathematical Induction Verifier & Well Ordering Principle",
          ),

          // Interactive Sliders Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Combinatorial Parameters & Allocation Config",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;
                      return Column(
                        children: [
                          // Sliders Row
                          isWide
                              ? Row(
                                  children: [
                                    Expanded(child: _buildSlider("Pool Size n (Books)", nBooks, 1, 25, (val) => setState(() => nBooks = val))),
                                    const SizedBox(width: 24),
                                    Expanded(child: _buildSlider("Selection Batch k", kSelect, 1, 10, (val) => setState(() => kSelect = val))),
                                    const SizedBox(width: 24),
                                    Expanded(child: _buildSlider("Induction Test n", inductionN, 1, 30, (val) => setState(() => inductionN = val))),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildSlider("Pool Size n (Books)", nBooks, 1, 25, (val) => setState(() => nBooks = val)),
                                    _buildSlider("Selection Batch k", kSelect, 1, 10, (val) => setState(() => kSelect = val)),
                                    _buildSlider("Induction Test n", inductionN, 1, 30, (val) => setState(() => inductionN = val)),
                                  ],
                                ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                onPressed: prov.isLoadingUnit2 ? null : _triggerAnalysis,
                                icon: prov.isLoadingUnit2
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                    : const Icon(Icons.calculate),
                                label: const Text("Recalculate Combinatorics"),
                              ),
                            ],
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

          if (prov.isLoadingUnit2) ...[
            const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator())),
          ] else if (prov.unit2Error != null) ...[
            Center(child: Text("Error: ${prov.unit2Error}", style: const TextStyle(color: AppTheme.error))),
          ] else if (res != null) ...[
            // Counting & Permutations / Combinations Cards Grid
            const SectionHeader(
              title: "Counting Rules & Selection Metrics",
              subtitle: "P(n, k), C(n, k), and Multi-set Combinations with Repetition",
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return GridView.count(
                  crossAxisCount: isWide ? 3 : 1,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: isWide ? 1.5 : 2.0,
                  children: [
                    _buildFormulaCard(
                      title: "Permutations P(n, k)",
                      formula: "P(n, k) = n! / (n - k)!",
                      result: "${res.permutations['result'] ?? 0}",
                      detail: "Distinct sequences of ordering $kSelect books from $nBooks options.",
                      color: AppTheme.primary,
                    ),
                    _buildFormulaCard(
                      title: "Combinations C(n, k)",
                      formula: "C(n, k) = n! / (k! · (n - k)!)",
                      result: "${res.combinations['result'] ?? 0}",
                      detail: "Unordered batches of $kSelect books selected from $nBooks options.",
                      color: AppTheme.secondary,
                    ),
                    _buildFormulaCard(
                      title: "Combinations with Repetition",
                      formula: "C(n + k - 1, k)",
                      result: "${res.combinationsWithRepetition['result'] ?? 0}",
                      detail: "Selection of $kSelect items across $nBooks categories with replacement allowed.",
                      color: AppTheme.tertiary,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // Sum and Product Rules Row
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Disjoint Sum Rule", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text("${res.sumRule['explanation'] ?? ''}", style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13)),
                          const SizedBox(height: 8),
                          Text("Total Choices = ${res.sumRule['result']}", style: const TextStyle(color: AppTheme.secondary, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Curriculum Product Rule", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text("${res.productRule['explanation'] ?? ''}", style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13)),
                          const SizedBox(height: 8),
                          Text("Total Bundles = ${res.productRule['result']}", style: const TextStyle(color: AppTheme.secondary, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Well Ordering Principle Demonstration (Prominent Earliest Slot Badge)
            _buildWopCard(res.wellOrderingPrinciple),
            const SizedBox(height: 24),

            // SymPy Binomial Expansion Card
            const SectionHeader(
              title: "SymPy Binomial Theorem Expansion: (x + y)^k",
              subtitle: "Exact symbolic polynomial coefficients generated via SymPy",
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_stories, color: AppTheme.primary, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Expansion: ${res.binomialExpansion['symbolic_expansion'] ?? ''}",
                              style: const TextStyle(fontFamily: 'monospace', color: Color(0xFF0F172A), fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ((res.binomialExpansion['terms'] as List? ?? [])).map<Widget>((term) {
                          return Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              children: [
                                Text("Term #${term['index']}", style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                                const SizedBox(height: 4),
                                Text(
                                  "${term['coeff']}",
                                  style: const TextStyle(color: AppTheme.secondary, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "${term['term_str']}",
                                  style: const TextStyle(color: Color(0xFF0F172A), fontFamily: 'monospace', fontSize: 12),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Mathematical Induction Verifier Card
            const SectionHeader(
              title: "Mathematical Induction Verifier: ∑_{i=1}^n i = n(n+1)/2",
              subtitle: "Automated verification of base step, inductive step & empirical check",
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Induction Proof Steps",
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.secondary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.secondary),
                          ),
                          child: const Text("Verified for all n ∈ ℤ⁺", style: TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...((res.mathematicalInduction['proof_steps'] as List? ?? [])).map<Widget>((step) {
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle, color: AppTheme.secondary, size: 18),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(step['phase'] ?? '', style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 2),
                                  Text(step['description'] ?? '', style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Text(step['algebraic_form'] ?? '', style: const TextStyle(color: AppTheme.warning, fontFamily: 'monospace', fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlider(String label, double val, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600)),
            Text("${val.toInt()}", style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
        Slider(
          value: val,
          min: min,
          max: max,
          divisions: (max - min).toInt(),
          activeColor: AppTheme.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildFormulaCard({
    required String title,
    required String formula,
    required String result,
    required String detail,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)),
            Text(formula, style: const TextStyle(color: Color(0xFF94A3B8), fontFamily: 'monospace', fontSize: 12)),
            Text(result, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 26, fontWeight: FontWeight.bold)),
            Text(detail, style: const TextStyle(color: Color(0xFF64748B), fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildWopCard(Map<String, dynamic> wop) {
    final earliest = wop['earliest_available_slot'];
    final booked = wop['booked_slots'] ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6366F1), width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF4F46E5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Text("Earliest Slot", style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text("#$earliest", style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Well Ordering Principle (WOP) Scheduler",
                  style: TextStyle(color: Color(0xFF0F172A), fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  wop['wop_application'] ?? '',
                  style: const TextStyle(color: Color(0xFF3730A3), fontSize: 13),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [
                    const Text("Reserved Slots: ", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12)),
                    ...booked.map<Widget>((b) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text("Slot #$b", style: const TextStyle(color: Colors.redAccent, fontSize: 11)),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
