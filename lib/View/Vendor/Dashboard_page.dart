// ignore_for_file: file_names, deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with TickerProviderStateMixin {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  List<Map<String, dynamic>> orders = [];
  List<Map<String, dynamic>> customers = [];
  bool isLoading = true;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _loadData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      User? user = firebaseAuth.currentUser;
      if (user == null) {
        print("⚠️ No user logged in");
        setState(() => isLoading = false);
        return;
      }

      print("🔍 Fetching orders for: ${user.email}");

      // ✅ You can remove 'where' to test if filtering is wrong
      QuerySnapshot orderSnapshot = await firestore
          .collection("orders")
          .where("productShopEmail", isEqualTo: user.email)
          .get();

      print("✅ Found ${orderSnapshot.docs.length} orders");

      List<Map<String, dynamic>> fetchedOrders = [];
      Set<String> uniqueCustomers = {};

      for (var doc in orderSnapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;
        print("📦 Order: ${doc.id} → $data");

        double priceValue = 0.0;
        if (data["productTotalPrice"] != null) {
          if (data["productTotalPrice"] is num) {
            priceValue = (data["productTotalPrice"] as num).toDouble();
          } else {
            priceValue = double.tryParse(data["productTotalPrice"].toString()) ?? 0.0;
          }
        }

        Map<String, dynamic> orderData = {
          "ProductName": data["productName"] ?? "Unknown Product",
          "productTotalPrice": priceValue.toString(),
          "UserName": data["buyerName"] ?? "Unknown User",
          "UserEmail": data["buyerEmail"] ?? "No Email",
          "status": data["status"] ?? "Processing",
          "orderId": doc.id,
        };

        fetchedOrders.add(orderData);

        // Build customers list
        String customerKey = "${data["buyerEmail"]}_${data["buyerName"]}";
        if (!uniqueCustomers.contains(customerKey)) {
          uniqueCustomers.add(customerKey);
          customers.add({
            "customerName": data["buyerName"] ?? "Unknown",
            "customerEmail": data["buyerEmail"] ?? "No Email",
            "totalSpent": priceValue.toString(),
          });
        }
      }

      setState(() {
        orders = fetchedOrders;
        isLoading = false;
      });
    } catch (e, st) {
      print("❌ Error fetching data: $e");
      print(st);
      setState(() => isLoading = false);
    }
  }

  double get totalRevenue => orders.fold(
        0.0,
        (sum, order) => sum + (double.tryParse(order["productTotalPrice"] ?? "0") ?? 0.0),
      );

  int get totalOrders => orders.length;
  int get totalCustomers => customers.length;
  double get avgOrderValue => totalOrders > 0 ? totalRevenue / totalOrders : 0;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeTransition(
            opacity: _controller,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, -0.5),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _controller,
                curve: Curves.easeOutCubic,
              )),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Medical Dashboard",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade600, Colors.blue.shade400],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Live Data",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),

          // 📊 Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  "Total Revenue",
                  "₹${totalRevenue.toStringAsFixed(0)}",
                  Icons.currency_rupee,
                  const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  "Total Orders",
                  totalOrders.toString(),
                  Icons.medical_services,
                  const Color(0xFF2196F3),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  "Customers",
                  totalCustomers.toString(),
                  Icons.people,
                  const Color(0xFF9C27B0),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  "Avg Order Value",
                  "₹${avgOrderValue.toStringAsFixed(0)}",
                  Icons.trending_up,
                  const Color(0xFFFF9800),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),

          // 📈 Revenue Chart
          SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
            )),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, Colors.blue.shade50.withOpacity(0.3)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Revenue Analytics",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 280,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: true, drawVerticalLine: false),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 50,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '₹${(value / 1000).toStringAsFixed(0)}K',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 11),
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
                                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                  );
                                }
                                return const Text('');
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: _generateRevenueSpots(),
                            isCurved: true,
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade600, Colors.purple.shade400],
                            ),
                            barWidth: 4,
                            dotData: FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  Colors.blue.shade400.withOpacity(0.3),
                                  Colors.blue.shade100.withOpacity(0.1),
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1.0).animate(
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
          ],
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 16),
            Text(value,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  List<FlSpot> _generateRevenueSpots() {
    if (totalRevenue == 0) {
      return List.generate(7, (index) => FlSpot(index.toDouble(), 0));
    }

    return [
      FlSpot(0, totalRevenue * 0.3),
      FlSpot(1, totalRevenue * 0.5),
      FlSpot(2, totalRevenue * 0.4),
      FlSpot(3, totalRevenue * 0.7),
      FlSpot(4, totalRevenue * 0.6),
      FlSpot(5, totalRevenue * 0.9),
      FlSpot(6, totalRevenue),
    ];
  }
}
