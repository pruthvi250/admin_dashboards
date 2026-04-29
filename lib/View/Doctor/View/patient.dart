// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/View/Doctor/View/doctor_dashboard.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widget/doctor_drawer.dart';
import 'package:flutter/material.dart';

class Patient extends StatefulWidget {
  const Patient({super.key});

  @override
  State<Patient> createState() => _PatientState();
}

class _PatientState extends State<Patient> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _headerController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

   List<Map<String, dynamic>> patients = [];
  //  Set<Map<String , dynamic> >patients = {};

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


  bool _isMounted = true; // 👈 track if widget is still mounted

  @override
  void initState() {
    super.initState();
    getPatient();
    _animationController =
        AnimationController(duration: const Duration(milliseconds: 1200), vsync: this);
    _headerController =
        AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _headerController.forward();

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_isMounted) _animationController.forward();
    });
  }

  @override
  void dispose() {
    _isMounted = false;
    _animationController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPatients = patients.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        title: AnimatedBuilder(
          animation: _headerController,
          builder: (context, child) {
            return Transform.scale(
              scale: _headerController.value,
              child: const Text(
                'Patients',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 22),
              ),
            );
          },
        ),
        actions: [
          IconButton(
            onPressed: () {
              if (_isMounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => const DoctorDashboard()),
                );
              }
            },
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      drawer: const DoctorDrawer(currentPage: 'Patients'),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              children: [
                // 🔹 Header section
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF667EEA).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: const Icon(Icons.people_rounded,
                              color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Patient Directory',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ' $totalPatients total patients',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 🔹 Patient List
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ListView.builder(
                      itemCount: patients.length,
                      itemBuilder: (context, index) {
                        final patient = patients[index];
                        return TweenAnimationBuilder<double>(
                          duration: Duration(milliseconds: 400 + (index * 100)),
                          tween: Tween(begin: 0.0, end: 1.0),
                          curve: Curves.easeOutBack,
                          builder: (context, value, child) {
                            final safeOpacity = value.clamp(0.0, 1.0);
                            return Transform.translate(
                              offset: Offset(30 * (1 - safeOpacity), 0),
                              child: Opacity(
                                opacity: safeOpacity,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(16),
                                    leading: _buildProfile(patient),
                                    title: Text(
                                      patient['patientName'],
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1A202C)),
                                    ),
                                    subtitle: _buildPatientInfo(patient),
                                    // trailing: _buildStatus(patient),
                                    onTap: () => _showPatientDetails(patient),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfile(Map<String, dynamic> patient) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
              height: 200,
              width: 100,
              child: (patient['patientPhoto'] != null && patient['patientPhoto'] != '')
                  ? Image.network(
                      patient['patientPhoto'],
                      height: 200,
                      width: 100,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.teal,
                          alignment: Alignment.center,
                          child: Text(
                            patient['patientName'] != null && patient['patientName'] != ''
                                ? patient['patientName'][0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      color: Colors.teal,
                      alignment: Alignment.center,
                      child: Text(
                        patient['patientName'] != null && patient['patientName'] != ''
                            ? patient['patientName'][0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
            ),
      ),

    );
  }

  Widget _buildPatientInfo(Map<String, dynamic> patient) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.phone_rounded, size: 14, color: Colors.grey[500]),
            const SizedBox(width: 4),
            Text(patient['patientphoneno'],
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(Icons.cake_rounded, size: 14, color: Colors.grey[500]),
            const SizedBox(width: 4),
            Text('${patient['Age']} years old',
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ],
        ),
      ],
    );
  }

  // Color _getStatusColor(String status) {
  //   switch (status) {
  //     case 'Active':
  //       return const Color(0xFF66BB6A);
  //     case 'Inactive':
  //       return const Color(0xFFFF8A65);
  //     default:
  //       return Colors.grey;
  //   }
  // }

  void _showPatientDetails(Map<String, dynamic> patient) {
    if (!_isMounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildPatientDetailsSheet(patient),
    );
  }

  Widget _buildPatientDetailsSheet(Map<String, dynamic> patient) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          _buildProfile(patient),
          const SizedBox(height: 16),
          Text(patient['patientName'],
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C))),
          const SizedBox(height: 20),
          _buildDetailRow('Patient ID', patient['id']),
          _buildDetailRow('Phone Number', patient['patientphoneno']),
          _buildDetailRow('Age', '${patient['Age']} years'),
          // _buildDetailRow('Status', patient['status']),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667EEA),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Close',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF1A202C))),
        ],
      ),
    );
  }
}
