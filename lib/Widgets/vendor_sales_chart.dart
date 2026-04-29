import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class VendorSalesChart extends StatelessWidget {
  const VendorSalesChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double containerHeight = constraints.maxWidth > 400 ? 320 : 280;
        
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
              const Text("E-Commerce Sales", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text("(+12%) more in 2025", style: TextStyle(color: Colors.green, fontSize: 12)),
              const SizedBox(height: 16),
              Expanded(
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(sideTitles: _bottomTitles),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: const [
                          FlSpot(0, 400), FlSpot(1, 350), FlSpot(2, 450), FlSpot(3, 300),
                          FlSpot(4, 380), FlSpot(5, 420), FlSpot(6, 500), FlSpot(7, 450),
                          FlSpot(8, 480), FlSpot(9, 420), FlSpot(10, 480), FlSpot(11, 550),
                        ],
                        isCurved: true,
                        color: Colors.blue,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              Colors.blue.withValues(alpha: 0.5),
                              Colors.blue.withValues(alpha: 0.0),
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
            ],
          ),
        );
      },
    );
  }

  SideTitles get _bottomTitles => SideTitles(
    showTitles: true,
    getTitlesWidget: (value, meta) {
      String text = '';
      switch (value.toInt()) {
        case 0: text = 'Jan'; break; case 1: text = 'Feb'; break;
        case 2: text = 'Mar'; break; case 3: text = 'Apr'; break;
        case 4: text = 'May'; break; case 5: text = 'Jun'; break;
        case 6: text = 'Jul'; break; case 7: text = 'Aug'; break;
        case 8: text = 'Sep'; break; case 9: text = 'Oct'; break;
        case 10: text = 'Nov'; break; case 11: text = 'Dec'; break;
      }
      return Padding(
        padding: const EdgeInsets.only(top: 6.0),
        child: Text(text, style: const TextStyle(color: Colors.white54, fontSize: 10)),
      );
    },
  );
}