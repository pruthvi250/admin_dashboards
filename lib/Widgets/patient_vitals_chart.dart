import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PatientVitalsChart extends StatelessWidget {
  const PatientVitalsChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17193D),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Patient Vitals", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Text("Real-time monitoring", style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 120), FlSpot(1, 118), FlSpot(2, 125), FlSpot(3, 122),
                      FlSpot(4, 119), FlSpot(5, 121), FlSpot(6, 123), FlSpot(7, 120),
                    ],
                    isCurved: true,
                    color: Colors.redAccent,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          Colors.redAccent.withValues(alpha: 0.3),
                          Colors.redAccent.withValues(alpha: 0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _VitalStat(label: "Heart Rate", value: "72 BPM", color: Colors.redAccent),
              _VitalStat(label: "Blood Pressure", value: "120/80", color: Colors.blueAccent),
              _VitalStat(label: "Temperature", value: "98.6°F", color: Colors.orangeAccent),
            ],
          ),
        ],
      ),
    );
  }
}

class _VitalStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _VitalStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}