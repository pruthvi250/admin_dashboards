// ignore_for_file: deprecated_member_use, use_build_context_synchronously
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/View/Doctor/View/doctor_dashboard.dart';
import 'package:e_commers_admin/View/Doctor/widget/doctor_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Appoinment extends StatefulWidget {
  const Appoinment({super.key});

  @override
  State<Appoinment> createState() => _AppoinmentState();
}

class _AppoinmentState extends State<Appoinment> with TickerProviderStateMixin {
  late AnimationController _animationController;
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> appointments = [];
  final List<String> _patientID = [];

  @override
  void initState() {
    super.initState();
    getUpcomingAppointment();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..forward();
  }

  void getUpcomingAppointment() async {
    appointments.clear();
    _patientID.clear();

    User? user = firebaseAuth.currentUser;
    QuerySnapshot query = await firestore
        .collection('Appointment')
        .where('DoctorEmail', isEqualTo: user?.email)
        .get();

    for (var doc in query.docs) {
      var data = doc.data() as Map<String, dynamic>;
      appointments.add({
        "patientPhoto": data['patientPic'] ?? '',
        "patientName": data['username'] ?? 'Unknown',
        "Time": data['Time'] ?? 'N/A',
        "date": data['date'] ?? 'N/A',
        "status": data['status'] ?? 'Pending',
        "patientphoneno": data['PhoneNo'] ?? 'N/A',
        "Age": data['Age'] ?? 'N/A',
      });
      _patientID.add(doc.id);
    }

    setState(() {});
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleAppointment(int index, String action) {
    setState(() {
      appointments[index]['status'] =
          action == 'accept' ? 'Accepted' : 'Rejected';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Appointment ${action == 'accept' ? 'accepted' : 'rejected'} for ${appointments[index]['patientName']}',
        ),
        backgroundColor: action == 'accept' ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Appointments",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
            color: Color(0xFF2D3748),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF2196F3)),
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const DoctorDashboard()),
              );
            },
          ),
        ],
      ),
      drawer: const DoctorDrawer(currentPage: 'Appointments'),
      body: Column(
        children: [
          FadeTransition(
            opacity: _animationController,
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem("Total", appointments.length.toString(),
                      Icons.calendar_today),
                  _buildStatItem(
                      "Pending",
                      appointments
                          .where((a) => a['status'] == 'Pending')
                          .length
                          .toString(),
                      Icons.schedule),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _animationController,
                    curve: Interval(0.2 + (index * 0.1), 1.0,
                        curve: Curves.easeOutCubic),
                  )),
                  child: _buildAppointmentCard(appointments[index], index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label,
            style:
                TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
      ],
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment, int index) {
    final isHandled = appointment['status'] != 'Awaiting';
    final String patientName = appointment['patientName'] ?? 'Unknown';
    final String avatarLetter =
        patientName.isNotEmpty ? patientName[0].toUpperCase() : '?';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: _getStatusColor(appointment['status']).withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getStatusColor(appointment['status']).withOpacity(0.8),
                        _getStatusColor(appointment['status']),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: SizedBox(
                      height: 100,
                      width: 100,
                      child: appointment['patientPhoto'] != null &&
                              appointment['patientPhoto'].isNotEmpty
                          ? Image.network(appointment['patientPhoto'],
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                          )
                          : CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Text(
                                avatarLetter,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3748),
                                ),
                              ),
                            ),
                  ),
                ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(patientName,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2D3748))),
                      const SizedBox(height: 4),
                      Text("Age: ${appointment['Age'] ?? 'N/A'}",
                          style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time,
                              size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            "${appointment['Time']} • ${appointment['date']}",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (!isHandled)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        try {
                          await firestore
                              .collection('Appointment')
                              .doc(_patientID[index])
                              .update({"status": "Accepted"});
                          _handleAppointment(index, 'accept');
                          getUpcomingAppointment();
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text("Error: $e"),
                                backgroundColor: Colors.red),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      child: const Text("Accept"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        await firestore
                            .collection('Appointment')
                            .doc(_patientID[index])
                            .update({"status": "Rejected"});
                        _handleAppointment(index, 'reject');
                        getUpcomingAppointment();
                      },
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red)),
                      child: const Text("Reject"),
                    ),
                  ),
                ],
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: appointment['status'] == 'Accepted'
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  appointment['status'],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: appointment['status'] == 'Accepted'
                        ? Colors.green
                        : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'Accepted':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      case 'Awaiting':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
