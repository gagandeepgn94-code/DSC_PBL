// lib/screens/unit5_graph_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/section_header.dart';
import '../widgets/base64_image_viewer.dart';
import '../theme/app_theme.dart';

class Unit5GraphScreen extends StatefulWidget {
  const Unit5GraphScreen({super.key});

  @override
  State<Unit5GraphScreen> createState() => _Unit5GraphScreenState();
}

class _Unit5GraphScreenState extends State<Unit5GraphScreen> {
  int selectedGraphView = 0; // 0: Network, 1: Blocks, 2: Cut-Points & Bridges

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (prov.unit5Result == null) {
        prov.fetchUnit5Network();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);
    final res = prov.unit5Result;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          SectionHeader(
            title: "Unit 5: Graph Theory, Network Resilience & Huffman Coding",
            subtitle: "NetworkX Topology Analysis, Articulation Points, Bridges, Biconnected Blocks & Optimal Prefix Coding",
            trailing: IconButton(
              onPressed: () => prov.fetchUnit5Network(),
              icon: const Icon(Icons.refresh, color: AppTheme.primary),
              tooltip: "Refresh Graph Network",
            ),
          ),

          if (prov.isLoadingUnit5) ...[
            const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator())),
          ] else if (prov.unit5Error != null) ...[
            Center(child: Text("Error: ${prov.unit5Error}", style: const TextStyle(color: AppTheme.error))),
          ] else if (res != null) ...[
            // Segmented Button Toggle for 3 Graph Views
            Center(
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text("Library Network"), icon: Icon(Icons.hub)),
                  ButtonSegment(value: 1, label: Text("Block Graph"), icon: Icon(Icons.category)),
                  ButtonSegment(value: 2, label: Text("Cut-Points & Bridges"), icon: Icon(Icons.warning)),
                ],
                selected: {selectedGraphView},
                onSelectionChanged: (val) => setState(() => selectedGraphView = val.first),
              ),
            ),
            const SizedBox(height: 16),

            // Active Graph Plot Viewer
            if (selectedGraphView == 0)
              Base64ImageViewer(
                base64String: res.networkPlotBase64,
                title: "Network Topology: Students, Books, Authors & Sections (${res.totalNodes} Nodes, ${res.totalEdges} Edges)",
                height: 380,
              )
            else if (selectedGraphView == 1)
              Base64ImageViewer(
                base64String: res.blockPlotBase64,
                title: "Block Decomposition: ${res.biconnectedComponentsCount} Biconnected Components (Internally 2-Connected)",
                height: 380,
              )
            else
              Base64ImageViewer(
                base64String: res.cutPointPlotBase64,
                title: "Vulnerability Topology: ${res.cutPoints.length} Articulation Points & ${res.bridges.length} Critical Bridges",
                height: 380,
              ),
            const SizedBox(height: 24),

            // Graph Metrics Summary Cards
            const SectionHeader(
              title: "Network Topology & Vulnerability Metrics",
              subtitle: "Connectedness, Degree Distributions, Articulation Cut-Points & Critical Edge Bridges",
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
                  childAspectRatio: isWide ? 2.0 : 1.5,
                  children: [
                    _buildMetricCard("Connectedness", res.isConnected ? "Fully Connected" : "${res.numConnectedComponents} Components", AppTheme.secondary),
                    _buildMetricCard("Avg Degree", "${res.averageDegree}", AppTheme.primary),
                    _buildMetricCard("Articulation Points", "${res.cutPoints.length} Bottlenecks", AppTheme.error),
                    _buildMetricCard("Critical Bridges", "${res.bridges.length} Bridges", AppTheme.warning),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Articulation Points & Bridges Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, color: AppTheme.error),
                        const SizedBox(width: 8),
                        const Text("Vulnerability Analysis: Articulation Points & Bridges", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text("Cut-Points (Nodes whose removal disconnects the network):", style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: res.cutPoints.map((cp) {
                        return Chip(
                          label: Text(cp, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          backgroundColor: AppTheme.error.withOpacity(0.15),
                          side: const BorderSide(color: AppTheme.error),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text("Bridges (Edges whose deletion disconnects the graph):", style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: res.bridges.map((br) {
                        return Chip(
                          label: Text("${br[0]} ↔ ${br[1]}", style: const TextStyle(fontSize: 11, fontFamily: 'monospace')),
                          backgroundColor: AppTheme.warning.withOpacity(0.15),
                          side: const BorderSide(color: AppTheme.warning),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Huffman Prefix Code Table
            const SectionHeader(
              title: "Huffman Binary Prefix Code Generator",
              subtitle: "Optimal conflict-free prefix codes weighted by book demand scores",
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Shannon Entropy H(X): ${res.huffmanEncoding.entropy} bits",
                              style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            Text(
                              "Average Codeword Length L_avg: ${res.huffmanEncoding.averageCodeLength} bits",
                              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppTheme.secondary.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.secondary),
                          ),
                          child: Text(
                            "Efficiency: ${res.huffmanEncoding.compressionEfficiencyPercent}%",
                            style: const TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                        columns: const [
                          DataColumn(label: Text("Book ID", style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text("Title", style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text("Demand Score", style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text("Probability p_i", style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text("Prefix Code", style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text("Bits Length", style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: res.huffmanEncoding.codes.map((item) {
                          return DataRow(cells: [
                            DataCell(Text(item.bookId, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold))),
                            DataCell(Text(item.title)),
                            DataCell(Text("${item.demandScore}")),
                            DataCell(Text("${item.probability}")),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: AppTheme.secondary),
                                ),
                                child: Text(
                                  item.prefixCode,
                                  style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.bold, color: AppTheme.secondary),
                                ),
                              ),
                            ),
                            DataCell(Text("${item.codeLength} bits")),
                          ]);
                        }).toList(),
                      ),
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

  Widget _buildMetricCard(String title, String val, Color color) {
    return Card(
      color: const Color(0xFFF8FAFC),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w600)),
            Text(val, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
