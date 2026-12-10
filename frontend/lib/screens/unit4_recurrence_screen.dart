// lib/screens/unit4_recurrence_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/library_provider.dart';
import '../widgets/section_header.dart';
import '../theme/app_theme.dart';

class Unit4RecurrenceScreen extends StatefulWidget {
  const Unit4RecurrenceScreen({super.key});

  @override
  State<Unit4RecurrenceScreen> createState() => _Unit4RecurrenceScreenState();
}

class _Unit4RecurrenceScreenState extends State<Unit4RecurrenceScreen> {
  // 1st order params
  final TextEditingController rCtrl = TextEditingController(text: "1.05");
  final TextEditingController cCtrl = TextEditingController(text: "5.0");
  final TextEditingController a0Ctrl = TextEditingController(text: "20.0");
  final TextEditingController nCtrl = TextEditingController(text: "12");

  // 2nd order params
  final TextEditingController c1Ctrl = TextEditingController(text: "1.0");
  final TextEditingController c2Ctrl = TextEditingController(text: "2.0");
  final TextEditingController a0_2Ctrl = TextEditingController(text: "2.0");
  final TextEditingController a1_2Ctrl = TextEditingController(text: "5.0");

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (prov.unit4Result == null) {
        _runForecast();
      }
    });
  }

  void _runForecast() {
    final prov = Provider.of<LibraryProvider>(context, listen: false);
    prov.forecastUnit4(
      firstOrder: {
        'r': double.tryParse(rCtrl.text) ?? 1.05,
        'c': double.tryParse(cCtrl.text) ?? 5.0,
        'a0': double.tryParse(a0Ctrl.text) ?? 20.0,
        'n_periods': int.tryParse(nCtrl.text) ?? 12,
      },
      secondOrder: {
        'c1': double.tryParse(c1Ctrl.text) ?? 1.0,
        'c2': double.tryParse(c2Ctrl.text) ?? 2.0,
        'a0': double.tryParse(a0_2Ctrl.text) ?? 2.0,
        'a1': double.tryParse(a1_2Ctrl.text) ?? 5.0,
        'n_periods': int.tryParse(nCtrl.text) ?? 12,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);
    final res = prov.unit4Result;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const SectionHeader(
            title: "Unit 4: Recurrence Relations & Circulation Forecasting",
            subtitle: "Solving 1st-Order Linear & 2nd-Order Homogeneous Characteristic Equations for Inventory Dynamics",
          ),

          // Parameter Inputs Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Recurrence Relation Parameters",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      return Column(
                        children: [
                          // 1st order inputs
                          const Text("1st-Order Model: a_n = r · a_{n-1} + c (Inventory / Influx)", style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: rCtrl, decoration: const InputDecoration(labelText: "Multiplier r"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: cCtrl, decoration: const InputDecoration(labelText: "Constant Influx c"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: a0Ctrl, decoration: const InputDecoration(labelText: "Initial a_0"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: nCtrl, decoration: const InputDecoration(labelText: "Periods n"))),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // 2nd order inputs
                          const Text("2nd-Order Model: a_n = c₁ · a_{n-1} + c₂ · a_{n-2} (Circulation Velocity)", style: TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: TextField(controller: c1Ctrl, decoration: const InputDecoration(labelText: "c₁ coefficient"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: c2Ctrl, decoration: const InputDecoration(labelText: "c₂ coefficient"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: a0_2Ctrl, decoration: const InputDecoration(labelText: "Initial a_0"))),
                              const SizedBox(width: 12),
                              Expanded(child: TextField(controller: a1_2Ctrl, decoration: const InputDecoration(labelText: "Initial a_1"))),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              ElevatedButton.icon(
                                onPressed: prov.isLoadingUnit4 ? null : _runForecast,
                                icon: prov.isLoadingUnit4
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                                    : const Icon(Icons.show_chart),
                                label: const Text("Solve & Forecast Recurrences"),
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

          if (prov.isLoadingUnit4) ...[
            const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator())),
          ] else if (prov.unit4Error != null) ...[
            Center(child: Text("Error: ${prov.unit4Error}", style: const TextStyle(color: AppTheme.error))),
          ] else if (res != null) ...[
            // Closed-Form Formulas Side-by-Side
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildFormulaCard("1st-Order Solution", res.firstOrderResult.recurrenceEquation, res.firstOrderResult.closedFormFormula, res.firstOrderResult.derivationSteps, AppTheme.primary)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildFormulaCard("2nd-Order Characteristic Solution (${res.secondOrderResult.rootsType})", res.secondOrderResult.recurrenceEquation, res.secondOrderResult.closedFormFormula, res.secondOrderResult.derivationSteps, AppTheme.secondary)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildFormulaCard("1st-Order Solution", res.firstOrderResult.recurrenceEquation, res.firstOrderResult.closedFormFormula, res.firstOrderResult.derivationSteps, AppTheme.primary),
                          const SizedBox(height: 16),
                          _buildFormulaCard("2nd-Order Characteristic Solution (${res.secondOrderResult.rootsType})", res.secondOrderResult.recurrenceEquation, res.secondOrderResult.closedFormFormula, res.secondOrderResult.derivationSteps, AppTheme.secondary),
                        ],
                      );
              },
            ),
            const SizedBox(height: 24),

            // Interactive fl_chart Line Chart
            SectionHeader(
              title: "Recurrence Trajectory Comparison (fl_chart)",
              subtitle: "Visualizing inventory accumulation and oscillatory/exponential circulation velocities",
              trailing: Row(
                children: [
                  _buildLegend("1st-Order Influx", AppTheme.primary),
                  const SizedBox(width: 12),
                  _buildLegend("2nd-Order Homogeneous", AppTheme.secondary),
                ],
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 24, 16),
                child: SizedBox(
                  height: 320,
                  child: _buildLineChart(res),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Time Series Table
            const SectionHeader(
              title: "Numerical Forecast Series (Periods n = 0 ... N)",
              subtitle: "Period-by-period values generated by exact characteristic closed forms",
            ),
            Card(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(const Color(0xFFF1F5F9)),
                  columns: const [
                    DataColumn(label: Text("Period (n)", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("1st-Order Forecast a_n", style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text("2nd-Order Forecast a_n", style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: List.generate(res.firstOrderResult.forecastSeries.length, (idx) {
                    final p1 = res.firstOrderResult.forecastSeries[idx];
                    final p2 = idx < res.secondOrderResult.forecastSeries.length
                        ? res.secondOrderResult.forecastSeries[idx]
                        : null;

                    return DataRow(
                      cells: [
                        DataCell(Text("Period ${p1.period}", style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Text("${p1.value}", style: const TextStyle(color: AppTheme.primary, fontFamily: 'monospace'))),
                        DataCell(Text("${p2?.value ?? '-'}", style: const TextStyle(color: AppTheme.secondary, fontFamily: 'monospace'))),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormulaCard(String title, String recurrence, String formula, List<String> steps, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 6),
            Text(recurrence, style: const TextStyle(color: Color(0xFF94A3B8), fontFamily: 'monospace', fontSize: 12)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: color.withOpacity(0.3)),
              ),
              child: Text(
                formula,
                style: TextStyle(color: color, fontFamily: 'monospace', fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            const Text("Derivation Steps:", style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            ...steps.map((st) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("• ", style: TextStyle(color: Color(0xFF94A3B8))),
                      Expanded(child: Text(st, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 11))),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: Color(0xFF475569), fontSize: 12)),
      ],
    );
  }

  Widget _buildLineChart(res) {
    final List<FlSpot> spots1 = res.firstOrderResult.forecastSeries
        .map<FlSpot>((p) => FlSpot(p.period.toDouble(), p.value))
        .toList();

    final List<FlSpot> spots2 = res.secondOrderResult.forecastSeries
        .map<FlSpot>((p) => FlSpot(p.period.toDouble(), p.value))
        .toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          getDrawingHorizontalLine: (value) => const FlLine(color: Color(0xFFE2E8F0), strokeWidth: 0.8),
          getDrawingVerticalLine: (value) => const FlLine(color: Color(0xFFE2E8F0), strokeWidth: 0.8),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 2,
              getTitlesWidget: (val, meta) => Text("n=${val.toInt()}", style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10)),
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
            spots: spots1,
            isCurved: true,
            color: AppTheme.primary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
          LineChartBarData(
            spots: spots2,
            isCurved: true,
            color: AppTheme.secondary,
            barWidth: 3,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }
}
