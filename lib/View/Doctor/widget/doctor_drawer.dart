import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commers_admin/View/Doctor/View/analetics.dart';
import 'package:e_commers_admin/View/Doctor/View/appoinment.dart';
import 'package:e_commers_admin/View/Doctor/View/doctor_dashboard.dart';
import 'package:e_commers_admin/View/Doctor/View/medical_records.dart';
import 'package:e_commers_admin/View/Doctor/View/communication.dart';
import 'package:e_commers_admin/View/Doctor/View/patient.dart';
import 'package:e_commers_admin/View/pathalogy/setting.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DoctorDrawer extends StatefulWidget {
  final String? currentPage;
  const DoctorDrawer({super.key, this.currentPage});

  @override
  State<DoctorDrawer> createState() => _DoctorDrawerState();
}

class _DoctorDrawerState extends State<DoctorDrawer> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String? hoveredItem;
  
  // Firebase instances
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  
  // User data variables
  bool isLoading = false;
  String? name;
  String? imageUrl;
  String? profilePicUrl;
  String? qualification;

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
        qualification = data['qualification'];
        
        // Fetch ProfilePic from Firebase
        profilePicUrl = data['ProfilePic'];
        if (profilePicUrl != null && profilePicUrl!.isNotEmpty) {
          imageUrl = profilePicUrl;
          log('Profile image loaded: $imageUrl');
        } else {
          imageUrl = null;
          log('No profile image found in database');
        }
      }
      setState(() => isLoading = false);
    } catch (e) {
      log('Error loading user data: $e');
      setState(() => isLoading = false);
    }
  }

  final List<Map<String, dynamic>> menuItems = [
    {
      'title': 'Dashboard',
      'icon': Icons.dashboard_rounded,
      'page': const DoctorDashboard(),
      'category': 'main'
    },
    {
      'title': 'Patients',
      'icon': Icons.people_rounded,
      'page': const Patient(),
      'category': 'main'
    },
    {
      'title': 'Appointments',
      'icon': Icons.calendar_today_rounded,
      'page': const Appoinment(),
      'category': 'main'
    },
    {
      'title': 'Medical Records',
      'icon': Icons.folder_shared_rounded,
      'page': const MedicalRecords(),
      'category': 'main'
    },
    {
      'title': 'Communication',
      'icon': Icons.chat_rounded,
      'page': const Message(),
      'category': 'communication'
    },
    // {
    //   'title': 'Health Monitor',
    //   'icon': Icons.monitor_heart_rounded,
    //   'page': const HealthMonitor(),
    //   'category': 'communication'
    // },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    getUserData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  bool _isSelected(String title) {
    return widget.currentPage == title;
  }

  Widget _buildMenuItem(Map<String, dynamic> item, int index) {
    final bool isSelected = _isSelected(item['title']);
    final bool isHovered = hoveredItem == item['title'];
    
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 200 + (index * 50)),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(-20 * (1 - value), 0),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: MouseRegion(
                onEnter: (_) => setState(() => hoveredItem = item['title']),
                onExit: (_) => setState(() => hoveredItem = null),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            colors: [Colors.blue.shade600, Colors.blue.shade400],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          )
                        : null,
                    color: isSelected
                        ? null
                        : isHovered
                            ? Colors.blue.shade50
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (context) => item['page']),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withOpacity(0.2)
                                : isHovered
                                    ? Colors.blue.shade100
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            item['icon'],
                            color: isSelected
                                ? Colors.white
                                : isHovered
                                    ? Colors.blue.shade600
                                    : Colors.grey[600],
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item['title'],
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : isHovered
                                      ? Colors.blue.shade600
                                      : Colors.grey[700],
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: Colors.grey[600],
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            // Header
            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade600, Colors.blue.shade400],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.local_hospital_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'BayMax',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Doctor Portal',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // Main Menu Section
                  _buildSectionHeader('Main Menu', Icons.apps_rounded),
                  ...menuItems
                      .where((item) => item['category'] == 'main')
                      .toList()
                      .asMap()
                      .entries
                      .map((entry) => _buildMenuItem(entry.value, entry.key)),
                  
                  // Communication Section
                  _buildSectionHeader('Communication', Icons.forum_rounded),
                  ...menuItems
                      .where((item) => item['category'] == 'communication')
                      .toList()
                      .asMap()
                      .entries
                      .map((entry) => _buildMenuItem(entry.value, entry.key + 5)),
                  
                  // Settings
                  _buildSectionHeader('System', Icons.settings_rounded),
                  TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 700),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(-20 * (1 - value), 0),
                        child: Opacity(
                          opacity: value,
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            child: MouseRegion(
                              onEnter: (_) => setState(() => hoveredItem = 'Settings'),
                              onExit: (_) => setState(() => hoveredItem = null),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: hoveredItem == 'Settings'
                                      ? Colors.blue.shade50
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (context) => SettingsPage()),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: hoveredItem == 'Settings'
                                              ? Colors.blue.shade100
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(
                                          Icons.settings_rounded,
                                          color: hoveredItem == 'Settings'
                                              ? Colors.blue.shade600
                                              : Colors.grey[600],
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Settings',
                                          style: TextStyle(
                                            color: hoveredItem == 'Settings'
                                                ? Colors.blue.shade600
                                                : Colors.grey[700],
                                            fontWeight: FontWeight.w500,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.blue.shade100,
                    child: profilePicUrl != null && profilePicUrl!.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              profilePicUrl!,
                              height: 32,
                              width: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                Icons.person_rounded,
                                size: 18,
                                color: Colors.blue.shade600,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.person_rounded,
                            size: 18,
                            color: Colors.blue.shade600,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name ?? 'unkwon',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          qualification ?? 'Cardiologist',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: Icon(
                      Icons.logout_rounded,
                      color: Colors.grey[600],
                      size: 20,
                    ),
                    tooltip: 'Logout',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}