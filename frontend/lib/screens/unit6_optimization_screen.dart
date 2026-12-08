// lib/screens/unit6_optimization_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/library_provider.dart';
import '../widgets/section_header.dart';
import '../widgets/base64_image_viewer.dart';
import '../theme/app_theme.dart';

class Unit6OptimizationScreen extends StatefulWidget {
  const Unit6OptimizationScreen({super.key});

  @override
  State<Unit6OptimizationScreen> createState() => _Unit6OptimizationScreenState();
}

class _Unit6OptimizationScreenState extends State<Unit6OptimizationScreen> {
  double learningRate = 0.08;
  double iterations = 35;
  final TextEditingController budgetCtrl = TextEditingController(text: "28.0");
  final TextEditingController d1Ctrl = TextEditingController(text: "16.0");
  final TextEditingController d2Ctrl = TextEditingController(text: "12.0");

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (prov.unit6Result == null) {
        _runOptimization();
      }
    });
  }

  void _runOptimization() {
    final prov = Provider.of<LibraryProvider>(context, listen: false);
    prov.optimizeUnit6(
      learningRate: learningRate,
      iterations: iterations.toInt(),
      budgetConstraint: double.tryParse(budgetCtrl.text) ?? 28.0,
      targetD1: double.tryParse(d1Ctrl.text) ?? 16.0,
      targetD2: double.tryParse(d2Ctrl.text) ?? 12.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);
    final res = prov.unit6Result;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const SectionHeader(
            title: "Unit 6: Math for AI & Constrained Optimization",
            subtitle: "Multivariable Calculus, Symbolic Gradients, Hessian Convexity, Lagrange Multipliers & Gradient Descent",
          ),

          // Parameter Sliders & Inputs Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Optimizer Hyperparameters & Budget Constraints",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;
                      return Column(
                        children: [
                          isWide
                              ? Row(
                                  children: [
                                    Expanded(child: _buildSlider("Learning Rate α", learningRate, 0.01, 0.20, (v) => setState(() => learningRate = v), isDecimal: true)),
                                    const SizedBox(width: 24),
                                    Expanded(child: _buildSlider("Iterations T", iterations, 10, 100, (v) => setState(() => iterations = v))),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildSlider("Learning Rate α", learningRate, 0.01, 0.20, (v) => setState(() => learningRate = v), isDecimal: true),
                                    _buildSlider("Iterations T", iterations, 10, 100, (v) => setState(() => iterations = v)),
                                  ],
                                ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: budgetCtrl, decoration: const InputDecoration(labelText: "Budget B (x₁ + x₂ = B)"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: d1Ctrl, decoration: const InputDecoration(labelText: "AI Target d₁"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: d2Ctrl, decoration: const InputDecoration(labelText: "Math Target d₂"))),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                onPressed: prov.isLoadingUnit6 ? null : _runOptimization,
                                icon: prov.isLoadingUnit6
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                    : const Icon(Icons.bolt),
                                label: const Text("Run AI Optimization"),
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

          if (prov.isLoadingUnit6) ...[
            const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator())),
          ] else if (prov.unit6Error != null) ...[
            Center(child: Text("Error: ${prov.unit6Error}", style: const TextStyle(color: AppTheme.error))),
          ] else if (res != null) ...[
            // Symbolic Calculus & Convexity Card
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
                          "SymPy Symbolic Calculus Analysis",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: res.symbolicAnalysis.isStrictlyConvex ? AppTheme.secondary.withOpacity(0.15) : AppTheme.error.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: res.symbolicAnalysis.isStrictlyConvex ? AppTheme.secondary : AppTheme.error),
                          ),
                          child: Text(
                            res.symbolicAnalysis.isStrictlyConvex ? "Strictly Convex: YES" : "Convex: NO",
                            style: TextStyle(
                              color: res.symbolicAnalysis.isStrictlyConvex ? AppTheme.secondary : AppTheme.error,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _buildFormulaRow("Cost Function f(x₁, x₂)", res.symbolicAnalysis.costFunctionStr),
                    _buildFormulaRow("Gradient ∇f(x)", res.symbolicAnalysis.gradientVectorLatex),
                    _buildFormulaRow("Hessian Matrix H", res.symbolicAnalysis.hessianMatrixLatex),
                    const SizedBox(height: 10),
                    Text(
                      "Hessian Eigenvalues: λ = ${res.symbolicAnalysis.hessianEigenvalues.join(', ')}",
                      style: const TextStyle(color: AppTheme.primary, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      res.symbolicAnalysis.convexityInterpretation,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Lagrange Multipliers Constrained Solution
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1B4B),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF818CF8), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Constrained Optimization (Lagrange Multipliers)",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "Constraint: ${res.lagrangeMultipliers.constraintEquation}",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildLagrangeMetric("Optimal AI/CS x₁*", "${res.lagrangeMultipliers.optimalX1}", AppTheme.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildLagrangeMetric("Optimal Math x₂*", "${res.lagrangeMultipliers.optimalX2}", AppTheme.secondary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildLagrangeMetric("Shadow Price λ*", "${res.lagrangeMultipliers.lambdaShadowPrice}", AppTheme.tertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ...res.lagrangeMultipliers.derivationSteps.map((st) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2.0),
                        child: Text(st, style: const TextStyle(color: Color(0xFFC7D2FE), fontSize: 11)),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Base64 Contour & GD Trajectory Plot
            Base64ImageViewer(
              base64String: res.convergenceContourPlotBase64,
              title: "Loss Landscape Contour & Gradient Descent Trajectory (Overlaid on Budget Constraint Line)",
              height: 380,
            ),
            const SizedBox(height: 24),

            // fl_chart Loss Convergence Curve
            SectionHeader(
              title: "Gradient Descent Loss History (fl_chart)",
              subtitle: "Initial Loss: ${res.gradientDescent['initial_loss']} → Final Loss: ${res.gradientDescent['final_loss']} (Converged: ${res.gradientDescent['converged']})",
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 24, 16),
                child: SizedBox(
                  height: 300,
                  child: _buildLossChart(res.gradientDescent['loss_history'] as List? ?? []),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlider(String label, double val, double min, double max, ValueChanged<double> onChanged, {bool isDecimal = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600)),
            Text(isDecimal ? val.toStringAsFixed(3) : "${val.toInt()}", style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        Slider(
          value: val,
          min: min,
          max: max,
          divisions: isDecimal ? 20 : (max - min).toInt(),
          activeColor: AppTheme.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildFormulaRow(String label, String formula) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(
              formula,
              style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLagrangeMetric(String title, String val, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
          const SizedBox(height: 4),
          Text(val, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildLossChart(List rawLoss) {
    final spots = <FlSpot>[];
    for (int i = 0; i < rawLoss.length; i++) {
      spots.add(FlSpot(i.toDouble(), (rawLoss[i] as num).toDouble()));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (value) => const FlLine(color: Color(0xFF334155), strokeWidth: 0.8),
          getDrawingVerticalLine: (value) => const FlLine(color: Color(0xFF334155), strokeWidth: 0.8),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 5,
              getTitlesWidget: (val, meta) => Text("t=${val.toInt()}", style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 45,
              getTitlesWidget: (val, meta) => Text("${val.toInt()}", style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppTheme.primary,
            barWidth: 3,
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.primary.withOpacity(0.15),
            ),
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
