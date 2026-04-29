// ignore_for_file: file_names, deprecated_member_use

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// Upcoming Tests Page (approve/reject)
class UpcomingTestsPage extends StatefulWidget {
  const UpcomingTestsPage({super.key});

  @override
  State<UpcomingTestsPage> createState() => _UpcomingTestsPageState();
}

class _UpcomingTestsPageState extends State<UpcomingTestsPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> upcomingTests = [];
  final List<String> _testIds = []; 

  void getUpcpmingTest() async{
    _testIds.clear();
    upcomingTests.clear();
    User? user = firebaseAuth.currentUser;
    log("${user?.email}");
    QuerySnapshot query = await firestore.collection('BookTest').where('labEmail', isEqualTo: user?.email).get();
    for(int i = 0; i<query.docs.length; i++){
      Map<String , dynamic> tests = {
        "patientPhoto" : query.docs[i]['patientPic'],
        "patientName" : query.docs[i]['username'],
        "testName" : query.docs[i]['testName'],
        "date" : query.docs[i]['date'],
        "status" : query.docs[i]['status'],
        "patientphoneno":query.docs[i]['PhoneNo']
      };
      upcomingTests.add(tests);
      _testIds.add(query.docs[i].id); 
      log("$_testIds");
    } 
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getUpcpmingTest();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _approve(int index) {
    setState(() {
      upcomingTests[index]['status'] = 'Approved';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Text('Approved test for ${upcomingTests[index]['patientName']}'),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _reject(int index) {
    setState(() {
      upcomingTests[index]['status'] = 'Rejected';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.cancel, color: Colors.white),
            const SizedBox(width: 8),
            Text('Rejected test for ${upcomingTests[index]['patientName']}'),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final awaitingCount = upcomingTests.where((test) => test['status'] == 'Awaiting').length;
    final approvedCount = upcomingTests.where((test) => test['status'] == 'Approved').length;
    final rejectedCount = upcomingTests.where((test) => test['status'] == 'Rejected').length;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade600, Colors.blue.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.assignment_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Upcoming Tests',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Manage and approve laboratory tests',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _buildStatChip('Awaiting', awaitingCount, Colors.orange),
                          const SizedBox(width: 12),
                          _buildStatChip('Approved', approvedCount, Colors.green),
                          const SizedBox(width: 12),
                          _buildStatChip('Rejected', rejectedCount, Colors.red),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Tests List
                Expanded(
                  child: upcomingTests.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.assignment_outlined,
                                size: 80,
                                color: Colors.grey[300],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No upcoming tests',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: upcomingTests.length,
                          itemBuilder: (context, index) {
                            final test = upcomingTests[index];
                            
                            return TweenAnimationBuilder<double>(
                              duration: Duration(milliseconds: 300 + (index * 100)),
                              tween: Tween(begin: 0.0, end: 1.0),
                              builder: (context, value, child) {
                                return Transform.translate(
                                  offset: Offset(20 * (1 - value), 0),
                                  child: Opacity(
                                    opacity: value,
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 16),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.05),
                                            blurRadius: 10,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                // Test Icon
                                                Container(
                                                  width: 50,
                                                  height: 50,
                                                  decoration: BoxDecoration(
                                                    // color: _getPriorityColor().withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                  child: Image.network(upcomingTests[index]['patientPhoto'])
                                                ),
                                                const SizedBox(width: 16),
                                                
                                                // Test Info
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              test['patientName']!,
                                                              style: const TextStyle(
                                                                fontSize: 18,
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 4),
                                                      Text(
                                                        test['testName'],
                                                        style: TextStyle(
                                                          color: Colors.grey[600],
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.w500,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        children: [
                                                          Icon(
                                                            Icons.calendar_today_rounded,
                                                            size: 14,
                                                            color: Colors.grey[500],
                                                          ),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            '${test['date']}',
                                                            style: TextStyle(
                                                              color: Colors.grey[500],
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                          const SizedBox(width: 16),
                                                          Icon(
                                                            Icons.call,
                                                            size: 14,
                                                            color: Colors.grey[500],
                                                          ),
                                                          const SizedBox(width: 4),
                                                          Text(
                                                            test['patientphoneno'],
                                                            style: TextStyle(
                                                              color: Colors.grey[500],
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
                                            
                                            // Action Buttons or Status
                                            if (test['status'] == 'Awaiting')
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: ElevatedButton.icon(
                                                      onPressed: ()async {
                                                        User? user = firebaseAuth.currentUser;
                                                        QuerySnapshot query = await firestore.collection('BookTest')
                                                        .where('labEmail', isEqualTo: user?.email).get();
                                                        try {
                                                      await firestore.collection('BookTest').doc(_testIds[index]).update({
                                                       "patientPhoto" : query.docs[index]['patientPic'],
                                                          "patientName" : query.docs[index]['username'],
                                                          "testName" : query.docs[index]['testName'],
                                                          "date" : query.docs[index]['date'],
                                                          "status" : "Approve",
                                                                "patientphoneno":query.docs[index]['PhoneNo']
                                                          });
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text("✅ Test Updated Successfully!"),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          setState(() {
                                                            getUpcpmingTest();
                                                          });
                                                        } catch (e) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("❌ Failed to update: $e"),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      _approve(index);
                                                      },
                                                      icon: const Icon(Icons.check_circle_rounded),
                                                      label: const Text('Approve'),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.green,
                                                        foregroundColor: Colors.white,
                                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: OutlinedButton.icon(
                                                      onPressed: ()async { 
                                                        User? user = firebaseAuth.currentUser;
                                                        QuerySnapshot query = await firestore.collection('BookTest')
                                                        .where('labEmail', isEqualTo: user?.email).get();
                                                        try {
                                                        await firestore.collection('BookTest').doc(_testIds[index]).update({
                                                          "date" : query.docs[index]['date'],
                                                          "status" : "Reject",
                                                          });
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text("✅ Test Updated Successfully!"),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          setState(() {
                                                            getUpcpmingTest();
                                                          });
                                                          // Navigator.pop(context);
                                                        } catch (e) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("❌ Failed to update: $e"),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                        _reject(index);},
                                                      icon: const Icon(Icons.cancel_rounded),
                                                      label: const Text('Reject'),
                                                      style: OutlinedButton.styleFrom(
                                                        foregroundColor: Colors.red,
                                                        side: const BorderSide(color: Colors.red),
                                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            else
                                              Container(
                                                width: double.infinity,
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                decoration: BoxDecoration(
                                                  color: test['status'] == 'Approved'
                                                      ? Colors.green.withOpacity(0.1)
                                                      : Colors.red.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      test['status'] == 'Approved'
                                                          ? Icons.check_circle_rounded
                                                          : Icons.cancel_rounded,
                                                      color: test['status'] == 'Approved'
                                                          ? Colors.green
                                                          : Colors.red,
                                                      size: 20,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      test['status']!,
                                                      style: TextStyle(
                                                        color: test['status'] == 'Approved'
                                                            ? Colors.green
                                                            : Colors.red,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count $label',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Reports Page (upload/view reports)
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  final List<Map<String, String>> reports = const [
    {
      'patientName': 'Person 1',
      'testName': 'Blood Sugar',
      'date': '12 Sep 2025',
    },
    {
      'patientName': 'Person 2',
      'testName': 'Thyroid',
      'date': '13 Sep 2025',
    },
    {
      'patientName': 'Person 3',
      'testName': 'CBC',
      'date': '14 Sep 2025',
    },
    {
      'patientName': 'Person 4',
      'testName': 'Lipid Profile',
      'date': '15 Sep 2025',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Reports',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)
                ],
              ),
              child: ListView.separated(
                itemCount: reports.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, i) {
                  final report = reports[i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo.shade50,
                      child: const Icon(Icons.insert_drive_file, color: Colors.indigo),
                    ),
                    title: Text('${report['patientName']} • ${report['testName']}'),
                    subtitle: Text('Date: ${report['date']}'),
                    trailing: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Upload'),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Settings Page (placeholder)
// class SettingsPage extends StatelessWidget {
//   const SettingsPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const Center(
//       child: Text('Settings', style: TextStyle(fontSize: 18)),
//     );
//   }
// }
