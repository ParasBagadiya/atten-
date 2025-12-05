import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  // Mock Data (will replace with Supabase later)
  static final List<Map<String, dynamic>> monthlyData = List.generate(30, (i) {
    final date = DateTime.now().subtract(Duration(days: 29 - i));
    final base = 85 + (i % 8) * 1.5; // realistic fluctuation
    return {
      'date': date,
      'percentage': base + (i % 5), // 85–98% range
    };
  });

  static final todayStats = {'present': 288, 'late': 18, 'absent': 14};
  static final totalStudents = 320;

  static final List<Map<String, String>> classPerformance = [
    {'class': 'Grade 10-A', 'percent': '96.8'},
    {'class': 'Grade 11 Science', 'percent': '94.2'},
    {'class': 'Grade 12 Commerce', 'percent': '93.5'},
    {'class': 'Grade 10-B', 'percent': '91.7'},
    {'class': 'Grade 9-A', 'percent': '89.4'},
  ];

  static final List<Map<String, dynamic>> topStudents = [
    {'name': 'Priya Sharma', 'percent': 99.2, 'streak': 52},
    {'name': 'Arjun Verma', 'percent': 98.7, 'streak': 41},
    {'name': 'Neha Singh', 'percent': 98.1, 'streak': 38},
    {'name': 'Rohan Mehta', 'percent': 97.5, 'streak': 35},
    {'name': 'Aisha Khan', 'percent': 97.0, 'streak': 30},
  ];

  static final List<Map<String, dynamic>> mostAbsent = [
    {'name': 'Vikram Yadav', 'days': 11},
    {'name': 'Suresh Raina', 'days': 9},
    {'name': 'Karan Joshi', 'days': 8},
    {'name': 'Deepak Sharma', 'days': 7},
    {'name': 'Manoj Kumar', 'days': 6},
  ];

  @override
  Widget build(BuildContext context) {
    final todayPercent = ((todayStats['present']! + todayStats['late']! / 2) / totalStudents * 100).toStringAsFixed(1);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Summary Cards
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildListDelegate([
                _summaryCard("Total Students", totalStudents.toString(), Icons.people, Colors.indigo),
                _summaryCard("Today's Attendance", "$todayPercent%", Icons.trending_up, Colors.green),
                _summaryCard("Total Classes", "5", Icons.class_, Colors.orange),
                _summaryCard("This Month Avg", "94.2%", Icons.bar_chart, Colors.purple),
              ]),
            ),
          ),

          // Date Range (Static for now)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.date_range, color: Colors.indigo),
                  title: Text("Date Range", style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Last 30 Days (Dec 2025)"),
                  trailing: Icon(Icons.keyboard_arrow_down),
                ),
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.all(8)),

          // Monthly Trend Line Chart
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Monthly Attendance Trend", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: LineChart(
                          LineChartData(
                            gridData: const FlGridData(show: true),
                            titlesData: FlTitlesData(
                              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: true),
                            lineBarsData: [
                              LineChartBarData(
                                spots: monthlyData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value['percentage'])).toList(),
                                isCurved: true,
                                color: Colors.green,
                                barWidth: 4,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(show: true, color: Colors.green.withValues(alpha: 0.2)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.all(8)),

          // Pie Chart + Class Bars
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text("Today's Breakdown", style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 140,
                              child: PieChart(
                                PieChartData(
                                  sections: [
                                    PieChartSectionData(
                                      value: (todayStats['present'] as int).toDouble(),
                                      color: Colors.green,
                                      title: 'Present',
                                      titleStyle: const TextStyle(fontSize:10,color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                    PieChartSectionData(
                                      value: (todayStats['late'] as int).toDouble(),
                                      color: Colors.orange,
                                      title: 'Late',
                                      titleStyle: const TextStyle(fontSize: 9,color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                    PieChartSectionData(
                                      value: (todayStats['absent'] as int).toDouble(),
                                      color: Colors.red,
                                      title: 'Absent',
                                      titleStyle: const TextStyle(fontSize: 9,color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                  sectionsSpace: 2,
                                  centerSpaceRadius: 30,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Class Performance", style: TextStyle(fontWeight: FontWeight.bold)),
                            ...classPerformance.take(5).map((c) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(child: Text(c['class']!, style: const TextStyle(fontSize: 12))),
                                  Text(c['percent']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.all(12)),

          // Top 5 Best & Worst
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0.1),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.9,
                      child: _rankingCard("Top 5 Best Students", topStudents, Colors.green),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.9,
                      child: _rankingCard("Most Absent", mostAbsent, Colors.red, isAbsent: true),
                    ),
                  ],
                ),
              ),
            ),
          ),


          // Export Button
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Report exported as CSV! (Mock)")),
                ),
                icon: const Icon(Icons.download),
                label: const Text("Export Full Report to CSV", style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(title, textAlign: TextAlign.center, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _rankingCard(String title, List<Map<String, dynamic>> data, Color color, {bool isAbsent = false}) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 12),
            ...data.asMap().entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  CircleAvatar(radius: 10, backgroundColor: color, child: Text("${e.key + 1}", style: const TextStyle(fontSize: 10, color: Colors.white))),
                  const SizedBox(width: 12),
                  Expanded(child: Text(e.value['name'], style: const TextStyle(fontWeight: FontWeight.w600))),
                  Text(isAbsent ? "${e.value['days']} days" : "${e.value['percent'] ?? e.value['streak']} ${isAbsent ? '' : e.value['streak'] != null ? '🔥' : '%'}",
                      style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}