import 'package:e_commers_admin/Model/lab_test_model.dart';
import 'package:flutter/material.dart';

class RecentLabTests extends StatelessWidget {
  final List<LabTest> labTests;
  const RecentLabTests({super.key, required this.labTests});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF17193D),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Recent Lab Tests", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Text("+30% this month", style: TextStyle(color: Colors.green, fontSize: 12)),
          const SizedBox(height: 16),
          ...labTests.map((test) => _buildTestItem(test)),
        ],
      ),
    );
  }

  Widget _buildTestItem(LabTest test) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(test.icon, color: test.iconColor, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  test.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
                const SizedBox(height: 2),
                Text(
                  test.date,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}