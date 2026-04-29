// ignore_for_file: deprecated_member_use, unnecessary_to_list_in_spreads, undefined_hidden_name

import 'package:e_commers_admin/View/pathalogy/add_test.dart';
import 'package:e_commers_admin/View/pathalogy/report.dart';
import 'package:e_commers_admin/View/pathalogy/setting.dart';
import 'package:e_commers_admin/View/pathalogy/upcomingTest.dart' hide SettingsPage, ReportsPage;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DashboardWrapper extends StatefulWidget {
  const DashboardWrapper({super.key});

  @override
  State<DashboardWrapper> createState() => _DashboardWrapperState();
}

class _DashboardWrapperState extends State<DashboardWrapper> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  AnimationController? _fadeController;
  Animation<double>? _fadeAnimation;

  final List<String> _titles = [
    'Dashboard',
    'Upcoming Tests',
    'Add Tests',
    'Reports',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _fadeController!, curve: Curves.easeInOut));
    _fadeController!.forward();
  }

  @override
  void dispose() {
    _fadeController?.dispose();
    super.dispose();
  }

  Widget _buildBodyForIndex(int idx) {
    switch (idx) {
      case 0:
        return const DashboardPage(key: ValueKey('dashboard'));
      case 1:
        return UpcomingTestsPage();
      case 2:
        return const AddTestPage();
      case 3:
        return ReportsPage();
      case 4:
        return SettingsPage();
      default:
        return const SizedBox.shrink();
    }
  }

  void _onNavSelect(int idx) {
    setState(() => _selectedIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 900;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            if (!isWide)
              Builder(
                builder: (ctx) {
                  return IconButton(
                    icon: const Icon(Icons.menu, color: Colors.white),
                    onPressed: () => Scaffold.of(ctx).openDrawer(),
                  );
                },
              ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Pathology - ${_titles[_selectedIndex]}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            if (isWide) ...[
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.white24, Colors.white12]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Color(0xFF667EEA)),
                ),
              ),
              const SizedBox(width: 12),
            ],
          ],
        ),
      ),
      drawer: isWide ? null : Drawer(child: SideMenu(selected: _selectedIndex, onSelect: (i) {
        _onNavSelect(i);
        Navigator.pop(context);
      })),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          children: [
            if (isWide) SideMenu(selected: _selectedIndex, onSelect: _onNavSelect),
            Expanded(
              child: _fadeAnimation != null ? FadeTransition(
                opacity: _fadeAnimation!,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _buildBodyForIndex(_selectedIndex),
                ),
              ) : _buildBodyForIndex(_selectedIndex),
            ),
          ],
        ),
      ),
    );
  }
}

class SideMenu extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  const SideMenu({super.key, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.dashboard, 'label': 'Dashboard'},
      {'icon': Icons.schedule, 'label': 'Upcoming Tests'},
      {'icon': Icons.add, 'label': 'Add Tests'},
      {'icon': Icons.insert_drive_file, 'label': 'Reports'},
      {'icon': Icons.settings, 'label': 'Settings'},
    ];

    return Container(
      width: 240,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: const Row(
              children: [
                Icon(Icons.medical_services, color: Colors.white, size: 36),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Pathology Admin',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: items.length,
              itemBuilder: (context, i) {
                final it = items[i];
                final isSel = i == selected;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    gradient: isSel ? const LinearGradient(
                      colors: [Colors.white24, Colors.white12],
                    ) : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      it['icon'] as IconData,
                      color: Colors.white,
                    ),
                    title: Text(
                      it['label'] as String,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    onTap: () => onSelect(i),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isWide = mq.size.width > 900;

    final List<Map<String, dynamic>> summaryCards = [
      {'title': 'Waiting', 'percent': 0.7, 'amount': '120', 'colors': [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)]},
      {'title': 'Pending', 'percent': 0.45, 'amount': '37', 'colors': [const Color(0xFF4ECDC4), const Color(0xFF44A08D)]},
      {'title': 'Completed', 'percent': 0.9, 'amount': '890', 'colors': [const Color(0xFF667EEA), const Color(0xFF764BA2)]},
    ];

    final List<Map<String, String>> updates = [
      {'name': 'Riley Thomas', 'text': 'approved CBC test', 'ago': '1 min ago'},
      {'name': 'Leonard McEvoy', 'text': 'uploaded report', 'ago': '30 mins ago'},
      {'name': 'Mikasa Ackerman', 'text': 'scheduled test', 'ago': '1 hour ago'},
    ];

    return SingleChildScrollView(
      padding: EdgeInsets.all(isWide ? 24.0 : 12.0),
      child: Column(
        children: [
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Row(
                        children: summaryCards.map((card) {
                          return Expanded(
                            child: Padding(
                              padding: summaryCards.last == card ? EdgeInsets.zero : const EdgeInsets.only(right: 12),
                              child: SummaryCard(
                                title: card['title'],
                                percent: card['percent'],
                                amount: card['amount'],
                                colors: card['colors'],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 300,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Colors.white, Color(0xFFF8FAFC)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(colors: [Color(0xFF667EEA), Color(0xFF764BA2)]),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.trending_up, color: Colors.white, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        const Text(
                                          'Tests Over Time',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    const Expanded(child: SimpleLineChart()),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Container(
                              height: 300,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.notifications, color: Colors.white, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Recent Updates',
                                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Expanded(
                                    child: ListView(
                                      children: updates.map((u) => Padding(
                                        padding: const EdgeInsets.only(bottom: 12),
                                        child: UpdateItem(
                                          name: u['name']!,
                                          text: u['text']!,
                                          ago: u['ago']!,
                                        ),
                                      )).toList(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: Container(
                    height: 500,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.white, Color(0xFFF8FAFC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)]),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.list_alt, color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Recent Orders',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Expanded(child: RecentTestsList()),
                      ],
                    ),
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                ...summaryCards.map((card) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SummaryCard(
                    title: card['title'],
                    percent: card['percent'],
                    amount: card['amount'],
                    colors: card['colors'],
                  ),
                )).toList(),
              ],
            ),
        ],
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final String title;
  final double percent;
  final String amount;
  final List<Color> colors;
  const SummaryCard({
    super.key,
    required this.title,
    required this.percent,
    required this.amount,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (percent * 100).toInt();
    return Container(
      height: 110,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors[0], colors[1]],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  strokeWidth: 3,
                  value: percent,
                  color: Colors.white,
                  backgroundColor: Colors.white.withOpacity(0.3),
                ),
                Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Last 24h',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SimpleLineChart extends StatelessWidget {
  const SimpleLineChart({super.key});

  @override
  Widget build(BuildContext context) {
    final spots = [
      const FlSpot(0, 3),
      const FlSpot(1, 2.8),
      const FlSpot(2, 3.5),
      const FlSpot(3, 4.5),
      const FlSpot(4, 3.8),
      const FlSpot(5, 5),
      const FlSpot(6, 4.2),
    ];

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 1),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                return Text(value.toInt().toString(), style: const TextStyle(fontSize: 10));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final labels = ['01', '02', '03', '04', '05', '06', '07'];
                final idx = value.toInt();
                if (idx >= 0 && idx < labels.length) {
                  return Text(labels[idx], style: const TextStyle(fontSize: 10));
                }
                return const Text('');
              },
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.withOpacity(0.15))),
        minX: 0, maxX: 6, minY: 0, maxY: 6,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [const Color(0xFF667EEA).withOpacity(0.3), const Color(0xFF667EEA).withOpacity(0.0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            color: const Color(0xFF667EEA),
          ),
        ],
      ),
    );
  }
}

class RecentTestsList extends StatelessWidget {
  const RecentTestsList({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> tests = [
      {'testName': 'Complete Blood Count', 'patientId': 'PT-1001', 'date': '10 Oct', 'status': 'Approved'},
      {'testName': 'Liver Function Test', 'patientId': 'PT-1002', 'date': '10 Oct', 'status': 'Pending'},
      {'testName': 'Thyroid Panel', 'patientId': 'PT-1003', 'date': '09 Oct', 'status': 'Approved'},
      {'testName': 'Urine Analysis', 'patientId': 'PT-1004', 'date': '08 Oct', 'status': 'Delivered'},
    ];

    return ListView.separated(
      itemCount: tests.length,
      separatorBuilder: (_, __) => const Divider(height: 8),
      itemBuilder: (context, i) {
        final t = tests[i];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  t['testName']!,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  t['patientId']!,
                  style: const TextStyle(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  t['date']!,
                  style: const TextStyle(fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(flex: 2, child: StatusChip(status: t['status']!)),
            ],
          ),
        );
      },
    );
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  Color _colorForStatus() {
    switch (status.toLowerCase()) {
      case 'approved':
      case 'delivered':
      case 'completed':
        return const Color(0xFF4ECDC4);
      case 'pending':
        return const Color(0xFFFF6B6B);
      default:
        return const Color(0xFF667EEA);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForStatus();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withOpacity(0.2), color.withOpacity(0.1)]),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 9),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class UpdateItem extends StatelessWidget {
  final String name;
  final String text;
  final String ago;
  const UpdateItem({super.key, required this.name, required this.text, required this.ago});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  text,
                  style: TextStyle(fontSize: 9, color: Colors.white.withOpacity(0.8)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Text(
            ago,
            style: TextStyle(fontSize: 8, color: Colors.white.withOpacity(0.7)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}