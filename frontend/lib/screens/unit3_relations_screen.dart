// lib/screens/unit3_relations_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/section_header.dart';
import '../widgets/base64_image_viewer.dart';
import '../theme/app_theme.dart';

class Unit3RelationsScreen extends StatefulWidget {
  const Unit3RelationsScreen({super.key});

  @override
  State<Unit3RelationsScreen> createState() => _Unit3RelationsScreenState();
}

class _Unit3RelationsScreenState extends State<Unit3RelationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (prov.unit3Result == null) {
        prov.analyzeUnit3();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);
    final res = prov.unit3Result;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          SectionHeader(
            title: "Unit 3: Relations, Functions & Order Theory",
            subtitle: "Zero-One Matrices, Equivalence Partitions, Bijective Functions, Pigeon-Hole Principle & Poset Hasse Diagrams",
            trailing: IconButton(
              onPressed: () => prov.analyzeUnit3(),
              icon: const Icon(Icons.refresh, color: AppTheme.primary),
              tooltip: "Refresh Relations Analysis",
            ),
          ),

          if (prov.isLoadingUnit3) ...[
            const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator())),
          ] else if (prov.unit3Error != null) ...[
            Center(child: Text("Error: ${prov.unit3Error}", style: const TextStyle(color: AppTheme.error))),
          ] else if (res != null) ...[
            // Pigeon-Hole Principle Alert Banners
            ...res.pigeonHoleAnalysis.map((php) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.error.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.error, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                "Pigeon-Hole Principle Contention Alert",
                                style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.error,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  "${php.pigeonsReservations} Res : ${php.pigeonholesAvailableCopies} Stock",
                                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(php.alertMessage, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),

            // Relation Properties & Equivalence Partitions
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
                          "Same-Semester Relation R = {(s₁, s₂) | sem(s₁) = sem(s₂)}",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: res.isEquivalenceRelation
                                ? AppTheme.secondary.withOpacity(0.15)
                                : AppTheme.error.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: res.isEquivalenceRelation ? AppTheme.secondary : AppTheme.error,
                            ),
                          ),
                          child: Text(
                            res.isEquivalenceRelation ? "Equivalence Relation: YES" : "Equivalence Relation: NO",
                            style: TextStyle(
                              color: res.isEquivalenceRelation ? AppTheme.secondary : AppTheme.error,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Property Chips
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: res.relationProperties.map((prop) {
                        return Tooltip(
                          message: "${prop.formalDefinition}\n${prop.explanation}",
                          child: Chip(
                            avatar: Icon(
                              prop.holds ? Icons.check_circle : Icons.cancel,
                              color: prop.holds ? AppTheme.secondary : AppTheme.error,
                              size: 18,
                            ),
                            label: Text("${prop.name}: ${prop.holds ? 'Holds' : 'Violated'}"),
                            backgroundColor: prop.holds
                                ? AppTheme.secondary.withOpacity(0.08)
                                : AppTheme.error.withOpacity(0.08),
                            side: BorderSide(
                              color: prop.holds ? AppTheme.secondary.withOpacity(0.4) : AppTheme.error.withOpacity(0.4),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Equivalence Partitions
                    const Text("Equivalence Partitions / Quotient Classes S/R:", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: res.equivalencePartitions.map((eq) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(eq.partitionLabel, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                              const SizedBox(height: 2),
                              Text(eq.students.join(", "), style: const TextStyle(color: Color(0xFF0F172A), fontSize: 12)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Zoomable Hasse Diagram of POSet
            Base64ImageViewer(
              base64String: res.hasseDiagramBase64,
              title: "Category Poset Hasse Diagram (NetworkX Transitive Reduction)",
              height: 380,
            ),
            const SizedBox(height: 24),

            // Student × Book Zero-One Matrix
            const SectionHeader(
              title: "Student × Book Zero-One Matrix M_R",
              subtitle: "M[i][j] = 1 if Student i has an active borrowing or reservation relation with Book j",
            ),
            Card(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                  columns: [
                    const DataColumn(label: Text("Student / Book", style: TextStyle(fontWeight: FontWeight.bold))),
                    ...res.zeroOneMatrix.colBooks.map((b) => DataColumn(
                          label: Text(b, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        )),
                  ],
                  rows: List.generate(res.zeroOneMatrix.rowStudents.length, (rowIndex) {
                    final studentName = res.zeroOneMatrix.rowStudents[rowIndex];
                    final rowData = res.zeroOneMatrix.matrix[rowIndex];

                    return DataRow(
                      cells: [
                        DataCell(Text(studentName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary))),
                        ...rowData.map((val) => DataCell(
                              Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: val == 1 ? AppTheme.secondary.withOpacity(0.2) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  "$val",
                                  style: TextStyle(
                                    fontWeight: val == 1 ? FontWeight.bold : FontWeight.normal,
                                    color: val == 1 ? AppTheme.secondary : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            )),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Bijective Function Card (Student ID <-> Card ID)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.swap_horiz, color: AppTheme.primary),
                        const SizedBox(width: 10),
                        const Text(
                          "Function Analysis: f: StudentID → CardID (Bijective Mapping)",
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      res.cardFunctionAnalysis.formalProof,
                      style: const TextStyle(color: Color(0xFF475569), fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      children: [
                        _buildBadge("Injective (1-to-1)", res.cardFunctionAnalysis.isInjective),
                        _buildBadge("Surjective (Onto)", res.cardFunctionAnalysis.isSurjective),
                        _buildBadge("Bijective (Invertible)", res.cardFunctionAnalysis.isBijective),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge(String label, bool value) {
    final color = value ? AppTheme.secondary : AppTheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(value ? Icons.check : Icons.close, color: color, size: 16),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}
