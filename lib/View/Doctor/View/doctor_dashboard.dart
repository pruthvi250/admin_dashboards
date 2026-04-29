// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification.dart';
import 'profile.dart';
import '../widget/doctor_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> with TickerProviderStateMixin {
  late AnimationController _animationController;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  List<Map<String, dynamic>> patients = [];

   void getPatient() async {
  patients.clear();

  User? user = firebaseAuth.currentUser;
  QuerySnapshot query = await firestore
      .collection('Appointment')
      .where('DoctorEmail', isEqualTo: user?.email)
      .get();

  for (int i = 0; i < query.docs.length; i++) {
    var data = query.docs[i].data() as Map<String, dynamic>;

    var newPatient = {
      "patientPhoto": data['patientPic'] ?? '',
      "patientName": data['username'] ?? 'Unknown',
      "patientphoneno": data['PhoneNo'] ?? 'N/A',
      "Age": data['Age'] ?? 'N/A',
    };

    // ✅ Add only if not already in list (compare by name + phone)
    bool alreadyExists = patients.any((p) =>
        p['patientName'] == newPatient['patientName'] &&
        p['patientphoneno'] == newPatient['patientphoneno']);

    if (!alreadyExists) {
      patients.add(newPatient);
    }
  }

  setState(() {});
}


  String? name;
  String? profilePicUrl;
  String? imageUrl;
  bool isLoading = false;
  
  // Real-time data from patient.dart
  // final List<Map<String, dynamic>> patients = [
  //   {'id': 'P001', 'name': 'John Smith', 'phoneNo': '+1 (555) 123-4567', 'age': 45, 'status': 'Active'},
  //   {'id': 'P002', 'name': 'Sarah Johnson', 'phoneNo': '+1 (555) 234-5678', 'age': 32, 'status': 'Active'},
  //   {'id': 'P003', 'name': 'Mike Wilson', 'phoneNo': '+1 (555) 345-6789', 'age': 28, 'status': 'Inactive'},
  //   {'id': 'P004', 'name': 'Emma Davis', 'phoneNo': '+1 (555) 456-7890', 'age': 55, 'status': 'Active'},
  //   {'id': 'P005', 'name': 'Robert Brown', 'phoneNo': '+1 (555) 567-8901', 'age': 67, 'status': 'Active'},
  //   {'id': 'P006', 'name': 'Lisa Anderson', 'phoneNo': '+1 (555) 678-9012', 'age': 29, 'status': 'Active'},
  //   {'id': 'P007', 'name': 'David Miller', 'phoneNo': '+1 (555) 789-0123', 'age': 41, 'status': 'Inactive'},
  //   {'id': 'P008', 'name': 'Jennifer Taylor', 'phoneNo': '+1 (555) 890-1234', 'age': 38, 'status': 'Active'},
  // ];
  
  int totalAppointments = 0;
  int pendingAppointments = 0;

  Future<void> getUserData() async {
    try {
      setState(() => isLoading = true);
      final user = firebaseAuth.currentUser;
      if (user == null) {
        setState(() => isLoading = false);
        return;
      }

      final snapshot = await firestore
          .collection('doctors')
          .where('email', isEqualTo: user.email)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        name = data['username'];
        
        profilePicUrl = data['ProfilePic'];
        if (profilePicUrl != null && profilePicUrl!.isNotEmpty) {
          imageUrl = profilePicUrl;
          log('Profile image loaded: $imageUrl');
        } else {
          imageUrl = null;
          log('No profile image found in database');
        }
      }
      
      await getAppointmentData();
      setState(() => isLoading = false);
    } catch (e) {
      log('Error loading user data: $e');
      setState(() => isLoading = false);
    }
  }
  
  Future<void> getAppointmentData() async {
    try {
      User? user = firebaseAuth.currentUser;
      QuerySnapshot query = await firestore
          .collection('Appointment')
          .where('DoctorEmail', isEqualTo: user?.email)
          .get();
      
      totalAppointments = query.docs.length;
      pendingAppointments = query.docs.where((doc) {
        var data = doc.data() as Map<String, dynamic>;
        return data['status'] == 'Pending' || data['status'] == 'Awaiting';
      }).length;
    } catch (e) {
      log('Error loading appointment data: $e');
    }
  }
  
  // int get totalPatients => patients.length;

  @override
  void initState() {
    getPatient();
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..forward();
    getUserData();
    
    Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) {
        getAppointmentData();
        setState(() {});
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Medical Dashboard",
          style: TextStyle(
            color: Color(0xFF2D3748),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF2196F3)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => NotificationPage(),
                ));
              },
              icon: Stack(
                children: [
                  const Icon(Icons.notifications_outlined, size: 24),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => Profile(),
                ));
              },
              icon: const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF2196F3),
                child: Icon(Icons.person, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
      drawer: const DoctorDrawer(currentPage: 'Dashboard'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            FadeTransition(
              opacity: _animationController,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2196F3), Color(0xFF1976D2)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Welcome, Dr. ${name ?? 'Unknown'}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "You have $pendingAppointments pending appointments today",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.medical_services,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Stats Cards
            Row(
              children: [
                Expanded(
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _animationController,
                      curve: const Interval(0.3, 0.5, curve: Curves.easeOutCubic),
                    )),
                    child: _buildStatCard(
                      "Total Patients",
                      patients.length.toString(),
                      Icons.person_add_outlined,
                      const Color(0xFF2196F3),
                      "+8%",
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 1),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _animationController,
                      curve: const Interval(0.4, 0.6, curve: Curves.easeOutCubic),
                    )),
                    child: _buildStatCard(
                      "Appointments",
                      totalAppointments.toString(),
                      Icons.calendar_today_outlined,
                      const Color(0xFFFF9800),
                      "+5%",
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Weekly Patients Chart
            FadeTransition(
              opacity: CurvedAnimation(
                parent: _animationController,
                curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
              ),
              child: _buildWeeklyChart(),
            ),
            const SizedBox(height: 24),


          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String change) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: change.startsWith('+') ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  change,
                  style: TextStyle(
                    color: change.startsWith('+') ? Colors.green : Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Weekly Patients",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.grey[100]!,
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 35,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        if (value.toInt() < days.length) {
                          return Text(
                            days[value.toInt()],
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      7,
                      (index) => FlSpot(index.toDouble(), (10 + (index * 2) + (patients.length / 7)).toDouble()),
                    ),
                    isCurved: true,
                    color: const Color(0xFF2196F3),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 6,
                          color: Colors.white,
                          strokeWidth: 3,
                          strokeColor: const Color(0xFF2196F3),
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF2196F3).withOpacity(0.3),
                          const Color(0xFF2196F3).withOpacity(0.05),
                        ],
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
  }


}