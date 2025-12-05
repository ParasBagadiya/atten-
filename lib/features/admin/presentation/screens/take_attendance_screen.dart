import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({super.key});

  @override
  State<TakeAttendanceScreen> createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  String? selectedClass;
  DateTime selectedDate = DateTime.now();
  final TextEditingController _searchCtrl = TextEditingController();
  final ConfettiController _confettiCtrl = ConfettiController(duration: const Duration(seconds: 3));

  final List<String> classes = ['Grade 10-A', 'Grade 10-B', 'Grade 11 Science', 'Grade 12 Commerce', 'Grade 9-A'];

  late List<Map<String, dynamic>> students;


  int get present => students.where((s) => s['status'] == 'present').length;
  int get late => students.where((s) => s['status'] == 'late').length;
  int get absent => students.where((s) => s['status'] == 'absent').length;

  List<Map<String, dynamic>> get filteredStudents {
    if (_searchCtrl.text.isEmpty) return students;
    final query = _searchCtrl.text.toLowerCase();
    return students.where((s) => s['name'].toLowerCase().contains(query)).toList();
  }

  void _saveAttendance() {
    _confettiCtrl.play();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.green,
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Text('Attendance saved successfully!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: selectedClass,
                        hint: const Text('Select Class', style: TextStyle(fontWeight: FontWeight.w600)),
                        decoration: const InputDecoration(labelText: 'Class', prefixIcon: Icon(Icons.class_)),
                        items: classes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                        onChanged: (v){
                          setState(() {
                            selectedClass = v;
                            students = List.generate(30, (i) => {
                              'id': i + 1,
                              'name': 'Student ${i + 1}',
                              'previous%': 70 + (i % 30),
                              'status': 'none',
                            });
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2024),
                            lastDate: DateTime.now().add(const Duration(days: 30)),
                          );
                          if (date != null) setState(() => selectedDate = date);
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Date', prefixIcon: Icon(Icons.calendar_today)),
                          child: Text(DateFormat('EEEE, dd MMMM yyyy').format(selectedDate), style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (selectedClass == null)
                const SliverFillRemaining(child: Center(child: Text('Please select a class', style: TextStyle(fontSize: 18))))
              else ...[
                // Counters
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _bigCounter('Present', present, Colors.green),
                        _bigCounter('Late', late, Colors.orange),
                        _bigCounter('Absent', absent, Colors.red),
                      ],
                    ),
                  ),
                ),

                // Search
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search student...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surfaceVariant.withValues(alpha: 0.3),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                ),

                // Students List - Vertical, Full Width, Beautiful Cards
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), // Space for Save button
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, i) {
                        final student = filteredStudents[i];
                        final status = student['status'] as String;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 4,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                                  child: Text(
                                    student['name'][8], // First letter after "Student "
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(student['name'], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text('Previous: ${student['previous%']}%', style: TextStyle(color: Colors.grey[600])),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    _mobileStatusBtn('P', Colors.green, status == 'present', () => setState(() => student['status'] = 'present')),
                                    const SizedBox(width: 8),
                                    _mobileStatusBtn('L', Colors.orange, status == 'late', () => setState(() => student['status'] = 'late')),
                                    const SizedBox(width: 8),
                                    _mobileStatusBtn('A', Colors.red, status == 'absent', () => setState(() => student['status'] = 'absent')),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: filteredStudents.length,
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Floating Save Button
          if (selectedClass != null && (present + late + absent) > 0)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: ElevatedButton.icon(
                onPressed: _saveAttendance,
                icon: const Icon(Icons.save, size: 28),
                label: const Text('Save Attendance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: const StadiumBorder()),
              ),
            ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiCtrl,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [Colors.green, Colors.blue, Colors.orange, Colors.red],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bigCounter(String label, int count, Color color) {
    return Column(
      children: [
        Text('$count', style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }

  Widget _mobileStatusBtn(String text, Color color, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: selected ? color : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(text, style: TextStyle(color: selected ? Colors.white : Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}