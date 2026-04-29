// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// class AnalyticsPage extends StatefulWidget {
//   const AnalyticsPage({super.key});

//   @override
//   State<AnalyticsPage> createState() => _AnalyticsPageState();
// }

// class _AnalyticsPageState extends State<AnalyticsPage> with TickerProviderStateMixin {
//   late AnimationController _controller;
  
//   // Real-time data based on other pages
//   final Map<String, dynamic> analyticsData = {
//     "totalRevenue": 53510.0,
//     "totalOrders": 5,
//     "totalCustomers": 5,
//     "activeCustomers": 3,
//     "avgOrderValue": 10702.0,
//     "conversionRate": 68.5,
//     "ordersByStatus": {
//       "Delivered": 2,
//       "Processing": 1,
//       "Shipped": 1,
//       "Pending": 1,
//     },
//     "revenueByMonth": [12000, 18500, 25300, 31200, 28900, 35600, 42100],
//     "topProducts": [
//       {"name": "Vitamin D3 Tablets", "sales": 3200, "orders": 8},
//       {"name": "Paracetamol 500mg", "sales": 1850, "orders": 12},
//       {"name": "Amoxicillin 250mg", "sales": 2150, "orders": 6},
//     ],
//   };

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1000),
//     )..forward();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           FadeTransition(
//             opacity: _controller,
//             child: SlideTransition(
//               position: Tween<Offset>(
//                 begin: const Offset(0, -0.5),
//                 end: Offset.zero,
//               ).animate(CurvedAnimation(
//                 parent: _controller,
//                 curve: Curves.easeOutCubic,
//               )),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "Analytics Dashboard",
//                     style: TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [Colors.blue.shade600, Colors.blue.shade400],
//                       ),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: const Text(
//                       "Live Data",
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 30),

//           // KPI Cards
//           SlideTransition(
//             position: Tween<Offset>(
//               begin: const Offset(-1, 0),
//               end: Offset.zero,
//             ).animate(CurvedAnimation(
//               parent: _controller,
//               curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
//             )),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _buildKPICard(
//                     "Total Revenue",
//                     "₹${analyticsData['totalRevenue'].toStringAsFixed(0)}",
//                     "+12.5%",
//                     Icons.trending_up,
//                     const Color(0xFF4CAF50),
//                     true,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _buildKPICard(
//                     "Orders",
//                     analyticsData['totalOrders'].toString(),
//                     "+8.3%",
//                     Icons.shopping_cart,
//                     const Color(0xFF2196F3),
//                     true,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _buildKPICard(
//                     "Customers",
//                     analyticsData['totalCustomers'].toString(),
//                     "+15.2%",
//                     Icons.people,
//                     const Color(0xFFFF9800),
//                     true,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _buildKPICard(
//                     "Conversion",
//                     "${analyticsData['conversionRate']}%",
//                     "+2.1%",
//                     Icons.percent,
//                     const Color(0xFF9C27B0),
//                     true,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 30),

//           // Charts Row
//           Row(
//             children: [
//               // Revenue Chart
//               Expanded(
//                 flex: 2,
//                 child: FadeTransition(
//                   opacity: CurvedAnimation(
//                     parent: _controller,
//                     curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
//                   ),
//                   child: _buildRevenueChart(),
//                 ),
//               ),
//               const SizedBox(width: 20),
//               // Order Status Pie Chart
//               Expanded(
//                 child: FadeTransition(
//                   opacity: CurvedAnimation(
//                     parent: _controller,
//                     curve: const Interval(0.6, 1.0, curve: Curves.easeIn),
//                   ),
//                   child: _buildOrderStatusChart(),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 30),

//           // Bottom Row
//           Row(
//             children: [
//               // Top Products
//               Expanded(
//                 child: SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(0, 1),
//                     end: Offset.zero,
//                   ).animate(CurvedAnimation(
//                     parent: _controller,
//                     curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
//                   )),
//                   child: _buildTopProducts(),
//                 ),
//               ),
//               const SizedBox(width: 20),
//               // Customer Insights
//               Expanded(
//                 child: SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(1, 0),
//                     end: Offset.zero,
//                   ).animate(CurvedAnimation(
//                     parent: _controller,
//                     curve: const Interval(0.8, 1.0, curve: Curves.easeOutCubic),
//                   )),
//                   child: _buildCustomerInsights(),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildKPICard(String title, String value, String change, IconData icon, Color color, bool isPositive) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Icon(icon, color: color, size: 20),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: isPositive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   change,
//                   style: TextStyle(
//                     color: isPositive ? Colors.green : Colors.red,
//                     fontSize: 10,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             title,
//             style: TextStyle(
//               fontSize: 12,
//               color: Colors.grey[600],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRevenueChart() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Revenue Trend (7 Days)",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 20),
//           SizedBox(
//             height: 200,
//             child: LineChart(
//               LineChartData(
//                 gridData: FlGridData(
//                   show: true,
//                   drawVerticalLine: false,
//                   horizontalInterval: 10000,
//                   getDrawingHorizontalLine: (value) {
//                     return FlLine(
//                       color: Colors.grey[200]!,
//                       strokeWidth: 1,
//                     );
//                   },
//                 ),
//                 titlesData: FlTitlesData(
//                   leftTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       reservedSize: 40,
//                       getTitlesWidget: (value, meta) {
//                         return Text(
//                           '₹${(value / 1000).toInt()}K',
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: 10,
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       getTitlesWidget: (value, meta) {
//                         const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
//                         if (value.toInt() < days.length) {
//                           return Text(
//                             days[value.toInt()],
//                             style: TextStyle(
//                               color: Colors.grey[600],
//                               fontSize: 10,
//                             ),
//                           );
//                         }
//                         return const Text('');
//                       },
//                     ),
//                   ),
//                   rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                   topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//                 ),
//                 borderData: FlBorderData(show: false),
//                 lineBarsData: [
//                   LineChartBarData(
//                     spots: List.generate(
//                       analyticsData['revenueByMonth'].length,
//                       (index) => FlSpot(index.toDouble(), analyticsData['revenueByMonth'][index].toDouble()),
//                     ),
//                     isCurved: true,
//                     color: const Color(0xFF2196F3),
//                     barWidth: 3,
//                     isStrokeCapRound: true,
//                     dotData: const FlDotData(show: false),
//                     belowBarData: BarAreaData(
//                       show: true,
//                       color: const Color(0xFF2196F3).withOpacity(0.1),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildOrderStatusChart() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Order Status",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 20),
//           SizedBox(
//             height: 200,
//             child: PieChart(
//               PieChartData(
//                 sections: _getPieChartSections(),
//                 centerSpaceRadius: 40,
//                 sectionsSpace: 2,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   List<PieChartSectionData> _getPieChartSections() {
//     final colors = [Colors.green, Colors.orange, Colors.blue, Colors.red];
//     final statuses = analyticsData['ordersByStatus'] as Map<String, int>;
//     int index = 0;
    
//     return statuses.entries.map((entry) {
//       final color = colors[index % colors.length];
//       index++;
//       return PieChartSectionData(
//         color: color,
//         value: entry.value.toDouble(),
//         title: '${entry.key}\n${entry.value}',
//         radius: 60,
//         titleStyle: const TextStyle(
//           fontSize: 10,
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       );
//     }).toList();
//   }

//   Widget _buildTopProducts() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Top Products",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 20),
//           ...analyticsData['topProducts'].map<Widget>((product) {
//             return Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.grey[50],
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 40,
//                     height: 40,
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF2196F3).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: const Icon(
//                       Icons.medical_services,
//                       color: Color(0xFF2196F3),
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           product['name'],
//                           style: const TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                         Text(
//                           '${product['orders']} orders',
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Text(
//                     '₹${product['sales']}',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }).toList(),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomerInsights() {
//     return Container(
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             "Customer Insights",
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[800],
//             ),
//           ),
//           const SizedBox(height: 20),
//           _buildInsightRow("Active Customers", "${analyticsData['activeCustomers']}", "60%", Colors.green),
//           _buildInsightRow("Avg Order Value", "₹${analyticsData['avgOrderValue'].toStringAsFixed(0)}", "+5.2%", Colors.blue),
//           _buildInsightRow("Customer Retention", "85%", "+12%", Colors.orange),
//           _buildInsightRow("New Customers", "2", "+25%", Colors.purple),
//         ],
//       ),
//     );
//   }

//   Widget _buildInsightRow(String title, String value, String change, Color color) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.05),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.2)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey[600],
//                 ),
//               ),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: color,
//                 ),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//             decoration: BoxDecoration(
//               color: Colors.green.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Text(
//               change,
//               style: const TextStyle(
//                 color: Colors.green,
//                 fontSize: 10,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
