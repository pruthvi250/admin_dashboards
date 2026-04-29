import 'package:e_commers_admin/Model/doctor_model.dart';
import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class DoctorRoster extends StatelessWidget {
  final List<Doctor> doctors;
  const DoctorRoster({super.key, required this.doctors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF17193D),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Doctor Roster", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text("86 active today", style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 600) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      columnSpacing: 16,
                      horizontalMargin: 0,
                      columns: const [
                        DataColumn(label: Text("DOCTOR", style: TextStyle(color: Colors.white54, fontSize: 12))),
                        DataColumn(label: Text("SPECIALTY", style: TextStyle(color: Colors.white54, fontSize: 12))),
                        DataColumn(label: Text("LOAD", style: TextStyle(color: Colors.white54, fontSize: 12))),
                        DataColumn(label: Text("AVAILABILITY", style: TextStyle(color: Colors.white54, fontSize: 12))),
                      ],
                      rows: doctors.map((doctor) {
                        return DataRow(cells: [
                          DataCell(Text(doctor.name, style: const TextStyle(fontSize: 13))),
                          DataCell(Text(doctor.specialty, style: const TextStyle(fontSize: 13))),
                          DataCell(Text(doctor.patientLoad, style: const TextStyle(fontSize: 13))),
                          DataCell(
                            SizedBox(
                              width: 80,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("${doctor.availability.toInt()}%", style: const TextStyle(color: Colors.blue, fontSize: 12)),
                                  const SizedBox(height: 4),
                                  LinearPercentIndicator(
                                    width: 70,
                                    lineHeight: 4.0,
                                    percent: doctor.availability / 100,
                                    barRadius: const Radius.circular(5),
                                    backgroundColor: Colors.grey.shade700,
                                    progressColor: Colors.blue,
                                  ),
                                ],
                              ),
                            )
                          ),
                        ]);
                      }).toList(),
                    ),
                  ),
                );
              } else {
                return Column(
                  children: doctors.map((doctor) => _buildDoctorCard(doctor)).toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade800.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(doctor.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(doctor.specialty, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(doctor.patientLoad, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 8),
          Row(
            children: [
              Text("${doctor.availability.toInt()}%", style: const TextStyle(color: Colors.blue)),
              const SizedBox(width: 8),
              Expanded(
                child: LinearPercentIndicator(
                  lineHeight: 4.0,
                  percent: doctor.availability / 100,
                  barRadius: const Radius.circular(5),
                  backgroundColor: Colors.grey.shade700,
                  progressColor: Colors.blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}