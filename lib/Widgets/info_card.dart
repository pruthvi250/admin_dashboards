import 'package:flutter/material.dart';

class InfoCards extends StatelessWidget {
  const InfoCards({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return Row(
            children: [
              _buildInfoCard("Active Patients", "1,204", "+15%", Icons.personal_injury, Colors.blue),
              const SizedBox(width: 8),
              _buildInfoCard("Doctors Online", "86", "+5", Icons.medical_services, Colors.orange),
              const SizedBox(width: 8),
              _buildInfoCard("New Lab Reports", "312", "+8%", Icons.biotech, Colors.pink),
              const SizedBox(width: 8),
              _buildInfoCard("Pharmacy Orders", "45", "-10%", Icons.local_pharmacy, Colors.green),
            ],
          );
        } else {
          return Column(
            children: [
              Row(
                children: [
                  _buildInfoCard("Active Patients", "1,204", "+15%", Icons.personal_injury, Colors.blue),
                  const SizedBox(width: 8),
                  _buildInfoCard("Doctors Online", "86", "+5", Icons.medical_services, Colors.orange),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildInfoCard("New Lab Reports", "312", "+8%", Icons.biotech, Colors.pink),
                  const SizedBox(width: 8),
                  _buildInfoCard("Pharmacy Orders", "45", "-10%", Icons.local_pharmacy, Colors.green),
                ],
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildInfoCard(String title, String value, String change, IconData icon, Color iconColor) {
    bool isPositive = !change.startsWith('-');
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF17193D),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.white54, fontFamily: 'Poppins', fontSize: 11),
                children: [
                  TextSpan(
                    text: change,
                    style: TextStyle(
                      color: isPositive ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const TextSpan(text: " in 24h"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}