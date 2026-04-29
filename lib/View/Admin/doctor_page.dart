import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DoctorPage extends StatefulWidget {
  const DoctorPage({super.key});

  @override
  State<DoctorPage> createState() => _DoctorPageState();
}

class _DoctorPageState extends State<DoctorPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _rotationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _rotationAnimation;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> doctorsList = [];
  bool isLoading = true;

  void getDocInfo() async {
    try {
      QuerySnapshot docData = await _firestore.collection('doctors').get();

      doctorsList.clear();
      for (var doc in docData.docs) {
        Map<String, dynamic> data = {
          'id': doc.id,
          'name': doc.data().toString().contains('username') ? doc['username'] : 'Unknown Doctor',
          'email': doc.data().toString().contains('email') ? doc['email'] : 'No Email',
          'phone': doc.data().toString().contains('phone') ? doc['phone'] : 'No Phone',
          'qualification': doc.data().toString().contains('qualification') ? doc['qualification'] : 'N/A',
          'work_experience': doc.data().toString().contains('work_experience') ? doc['work_experience'] : 'Not specified',
          'ProfilePic': doc.data().toString().contains('ProfilePic') ? doc['ProfilePic'] : '',
          'fees': doc.data().toString().contains('fees') ? doc['fees'].toString() : '0',
          'status': 'Active',
          'joinDate': DateTime.now().toString().split(' ')[0],
        };
        doctorsList.add(data);
      }

      setState(() => isLoading = false);
    } catch (e) {
      print('❌ Error fetching doctors: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    getDocInfo();

    _fadeController =
        AnimationController(duration: const Duration(milliseconds: 1000), vsync: this);
    _rotationController =
        AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.elasticOut),
    );

    _fadeController.forward();
    _rotationController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF2D3748),
        title: const Text('Doctor Management', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(),
                    const SizedBox(height: 32),
                    doctorsList.isNotEmpty
                        ? Column(
                            children: doctorsList
                                .map((doctor) => Padding(
                                      padding: const EdgeInsets.only(bottom: 24),
                                      child: _buildDoctorProfile(doctor),
                                    ))
                                .toList(),
                          )
                        : const Center(child: Text('No doctors found')),
                  ],
                ),
              ),
            ),
      // floatingActionButton: RotationTransition(
      //   turns: _rotationAnimation,
      //   child: FloatingActionButton.extended(
      //     onPressed: () {},
      //     backgroundColor: const Color(0xFF4299E1),
      //     icon: const Icon(Icons.person_add, color: Colors.white),
      //     label: const Text('Add Doctor', style: TextStyle(color: Colors.white)),
      //   ),
      // ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4299E1), Color(0xFF3182CE), Color(0xFF2B6CB0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4299E1).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Doctor Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Detailed overview of doctor credentials and experience',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 1500),
                  tween: Tween(begin: 0.0, end: 1.0),
                  builder: (context, animation, child) {
                    return Transform.scale(
                      scale: animation,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.medical_services, color: Colors.white, size: 60),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorProfile(Map<String, dynamic> doctor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: doctor["ProfilePic"] != ''
                ? NetworkImage(doctor["ProfilePic"])
                : const AssetImage('assets/avatar.png') as ImageProvider,
          ),
          const SizedBox(height: 16),
          Text(
            "Dr. ${doctor['name']}",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            doctor["qualification"],
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.grey[300], thickness: 1),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.email, "Email", doctor["email"]),
          _buildInfoRow(Icons.phone, "Phone", doctor["phone"]),
          _buildInfoRow(Icons.access_time, "Experience", doctor["work_experience"]),
          _buildInfoRow(Icons.attach_money, "Consultation Fee", "\$${doctor['fees']}"),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildStatusChip(doctor["status"]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildActionButton("View Profile", Icons.visibility, () {}),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF4299E1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF4299E1), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF2D3748),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color statusColor = status == "Active" ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String text, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4299E1),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}