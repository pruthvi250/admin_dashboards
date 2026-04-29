import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class UserEngagementChart extends StatelessWidget {
  const UserEngagementChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double containerHeight = constraints.maxWidth > 300 ? 320 : 280;
        
        return Container(
          height: containerHeight,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF17193D),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Active Users", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text("(+23%) than last week", style: TextStyle(color: Colors.green, fontSize: 12)),
              const SizedBox(height: 16),
              Expanded(
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    barGroups: [
                      _makeGroupData(0, 100), _makeGroupData(1, 200),
                      _makeGroupData(2, 150), _makeGroupData(3, 400),
                      _makeGroupData(4, 300), _makeGroupData(5, 500),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              constraints.maxWidth > 250
                  ? const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Legend(color: Colors.blue, title: "Web", value: "32,984"),
                        _Legend(color: Colors.pink, title: "iOS", value: "2,421"),
                        _Legend(color: Colors.orange, title: "Android", value: "2,400"),
                      ],
                    )
                  : const Column(
                      children: [
                        _Legend(color: Colors.blue, title: "Web", value: "32,984"),
                        SizedBox(height: 4),
                        _Legend(color: Colors.pink, title: "iOS", value: "2,421"),
                        SizedBox(height: 4),
                        _Legend(color: Colors.orange, title: "Android", value: "2,400"),
                      ],
                    ),
            ],
          ),
        );
      },
    );
  }

  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: Colors.white,
          width: 20,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String title;
  final String value;
  const _Legend({required this.color, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 6, height: 6, color: color),
            const SizedBox(width: 4),
            Text(title, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }
}