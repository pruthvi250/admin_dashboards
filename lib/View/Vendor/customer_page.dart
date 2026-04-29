import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> with TickerProviderStateMixin {
  late AnimationController _controller;

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final List<Map<String, dynamic>> customers = [];

  Future<void> listofcustomer() async {
    try {
      User? user = firebaseAuth.currentUser;
      if (user == null) return;

      QuerySnapshot snapshot = await firestore
          .collection("orders")
          .where("productShopEmail", isEqualTo: user.email!.trim())
          .get();

      // Temporary map to aggregate per customer
      Map<String, Map<String, dynamic>> customerMap = {};

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        final email = (data['buyerEmail'] ?? '').toString().trim();
        if (email.isEmpty) continue;

        double priceValue = 0.0;
        if (data["productTotalPrice"] != null) {
          if (data["productTotalPrice"] is num) {
            priceValue = (data["productTotalPrice"] as num).toDouble();
          } else {
            priceValue = double.tryParse(data["productTotalPrice"].toString()) ?? 0.0;
          }
        }

        if (!customerMap.containsKey(email)) {
          customerMap[email] = {
            "customerEmail": email,
            "customerPhone": data['buyerPhoneNo'] ?? "",
            "customerpic": data['buyerPhoto'] ?? "",
            "customerName": data['buyerName'] ?? "Unknown",
            "customerID": data['buyerID'] ?? "",
            "totalSpend": priceValue,
            "orderCount": 1,
            "status": data['status'] ?? "Active",
          };
        } else {
          // Already exists → increment totals
          customerMap[email]!["orderCount"] =
              (customerMap[email]!["orderCount"] as int) + 1;
          customerMap[email]!["totalSpend"] =
              (customerMap[email]!["totalSpend"] as double) + priceValue;
        }
      }

      customers
        ..clear()
        ..addAll(customerMap.values);

      setState(() {});
    } catch (e) {
      debugPrint("Error loading customers: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    listofcustomer();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get totalRevenue =>
      customers.fold(0.0, (sum, c) => sum + (c["totalSpend"] ?? 0.0));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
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
                    "Customers",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2196F3).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${customers.length} Customers",
                      style: const TextStyle(
                        color: Color(0xFF2196F3),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),

          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  "Total Customers",
                  customers.length.toString(),
                  Icons.people,
                  const Color(0xFF2196F3),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  "Active Customers",
                  customers
                      .where((c) => c["status"] == "Active")
                      .length
                      .toString(),
                  Icons.person,
                  const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  "Total Revenue",
                  "₹${totalRevenue.toStringAsFixed(0)}",
                  Icons.currency_rupee,
                  const Color(0xFFFF9800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),

          // Customer List
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // List Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                            flex: 3,
                            child: Text("Customer",
                                style:
                                    TextStyle(fontWeight: FontWeight.w600))),
                        Expanded(
                            flex: 2,
                            child: Text("Contact",
                                style:
                                    TextStyle(fontWeight: FontWeight.w600))),
                        Expanded(
                            flex: 2,
                            child: Text("Orders",
                                style:
                                    TextStyle(fontWeight: FontWeight.w600))),
                        Expanded(
                            flex: 2,
                            child: Text("Spent",
                                style:
                                    TextStyle(fontWeight: FontWeight.w600))),
                      ],
                    ),
                  ),
                  // Customer List
                  Expanded(
                    child: ListView.builder(
                      itemCount: customers.length,
                      itemBuilder: (context, index) {
                        final customer = customers[index];
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: _controller,
                            curve: Interval(
                              0.5 + (index * 0.1),
                              1.0,
                              curve: Curves.easeOutCubic,
                            ),
                          )),
                          child: _buildCustomerRow(customer, index),
                        );
                      },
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.1),
            color.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerRow(Map<String, dynamic> customer, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: index.isEven ? Colors.white : Colors.grey[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Customer Info
          Expanded(
            flex: 3,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 80,
                    width: 80,
                    color: Colors.grey[200],
                    child: customer["customerpic"] != ""
                        ? Image.network(
                            customer["customerpic"],
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.person, size: 40, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customer["customerName"] ?? "Unknown",
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      "ID: ${customer["customerID"] ?? "N/A"}",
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
          // Contact
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer["customerEmail"] ?? "",
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  customer["customerPhone"] ?? "",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Orders Count
          Expanded(
            flex: 2,
            child: Text(
              "${customer["orderCount"] ?? 0} orders",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          // Total Spent
          Expanded(
            flex: 2,
            child: Text(
              "₹${(customer["totalSpend"] ?? 0).toStringAsFixed(0)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
