import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PatientSatisfaction extends StatelessWidget {
  const PatientSatisfaction({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17193D),
        borderRadius: BorderRadius.circular(15),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          double chartSize = constraints.maxWidth > 200 ? 140 : 120;
          double centerRadius = constraints.maxWidth > 200 ? 45 : 35;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Patient Satisfaction", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const Text("Based on post-consultation surveys", style: TextStyle(color: Colors.white54, fontSize: 12)),
              const SizedBox(height: 16),
              Center(
                child: SizedBox(
                  height: chartSize,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          startDegreeOffset: -90,
                          sectionsSpace: 0,
                          centerSpaceRadius: centerRadius,
                          sections: [
                            PieChartSectionData(
                              value: 92,
                              color: Colors.tealAccent,
                              radius: 20,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 8,
                              color: Colors.grey.shade800,
                              radius: 20,
                              showTitle: false,
                            ),
                          ],
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.tealAccent.withValues(alpha: 0.2)
                              ),
                              child: const Icon(Icons.thumb_up_alt_outlined, color: Colors.tealAccent, size: 16)
                            ),
                            const SizedBox(height: 6),
                            Text("92%", style: TextStyle(fontSize: constraints.maxWidth > 200 ? 20 : 16, fontWeight: FontWeight.bold)),
                            Text("Positive Feedback", style: TextStyle(color: Colors.white54, fontSize: constraints.maxWidth > 200 ? 12 : 10)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          );
        },
      ),
    );
  }
}