import 'package:flutter/material.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Map<String, dynamic>> _allClasses = [];
  bool _isLoading = true;

  // For adding class
  final TextEditingController _classNameCtrl = TextEditingController();
  final TextEditingController _scheduleCtrl = TextEditingController();
  String? _selectedTeacherId;
  List<Map<String, dynamic>> _teachers = [];

  @override
  void initState() {
    super.initState();
    _fetchClassesAndTeachers();
  }

  Future<void> _fetchClassesAndTeachers() async {
    setState(() => _isLoading = true);

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock teachers data
    final mockTeachers = [
      {'id': '1', 'name': 'Teacher 1'},
      {'id': '2', 'name': 'Teacher 2'},
      {'id': '3', 'name': 'Teacher 3'},
      {'id': '4', 'name': 'Teacher 4'},
      {'id': '5', 'name': 'Teacher 5'},
    ];

    // Mock classes data
    final mockClasses = [
      {
        'id': 1,
        'name': 'Mathematics 101',
        'teacher_id': '1',
        'schedule': 'Mon, Wed, Fri 9:00-10:30',
        'student_ids': [1, 2, 3, 4, 5],
      },
      {
        'id': 2,
        'name': 'Physics 201',
        'teacher_id': '2',
        'schedule': 'Tue, Thu 10:00-11:30',
        'student_ids': [6, 7, 8, 9, 10],
      },
      {
        'id': 3,
        'name': 'Chemistry 101',
        'teacher_id': '3',
        'schedule': 'Mon, Wed 2:00-3:30',
        'student_ids': [11, 12, 13, 14],
      },
      {
        'id': 4,
        'name': 'Biology 201',
        'teacher_id': '4',
        'schedule': 'Tue, Thu, Sat 1:00-2:30',
        'student_ids': [15, 16, 17, 18, 19, 20],
      },
      {
        'id': 5,
        'name': 'Computer Science 301',
        'teacher_id': '5',
        'schedule': 'Wed, Fri 3:00-4:30',
        'student_ids': [21, 22, 23, 24],
      },
    ];

    // Create teacher map for lookup
    final Map<String, String> teacherMap = {
      for (var t in mockTeachers) t['id'] as String: t['name'] as String
    };

    // Add teacher name to each class
    final List<Map<String, dynamic>> enrichedClasses = [];
    for (var cls in mockClasses) {
      final teacherId = cls['teacher_id'] as String?;
      final teacherName = teacherId != null ? teacherMap[teacherId] ?? 'Unknown' : 'No Teacher';
      enrichedClasses.add({
        ...cls,
        'teacher_name': teacherName,
      });
    }

    setState(() {
      _allClasses = enrichedClasses;
      _teachers = mockTeachers;
      _isLoading = false;
    });
  }

  Future<void> _addClass() async {
    final name = _classNameCtrl.text.trim();
    final schedule = _scheduleCtrl.text.trim();

    if (name.isEmpty || _selectedTeacherId == null || _selectedTeacherId!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill Class Name and select a Teacher')),
      );
      return;
    }

    // Check if class name already exists
    final existingClass = _allClasses.any((cls) => cls['name'] == name);
    if (existingClass) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Class name already exists. Please choose a different name.')),
      );
      return;
    }

    // Simulate adding class to database
    await Future.delayed(const Duration(milliseconds: 300));

    // Get teacher name
    final teacher = _teachers.firstWhere(
      (t) => t['id'] == _selectedTeacherId,
      orElse: () => {'name': 'Unknown'},
    );

    // Add new class to mock data
    final newClass = {
      'id': _allClasses.length + 1,
      'name': name,
      'teacher_id': _selectedTeacherId,
      'schedule': schedule.isEmpty ? null : schedule,
      'student_ids': <int>[],
      'teacher_name': teacher['name'],
    };

    setState(() {
      _allClasses.add(newClass);
    });

    Navigator.pop(context);
    _classNameCtrl.clear();
    _scheduleCtrl.clear();
    setState(() => _selectedTeacherId = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Class created successfully!')),
    );
  }

  List<Map<String, dynamic>> get _filteredClasses {
    if (_searchQuery.isEmpty) return _allClasses;
    return _allClasses.where((c) =>
        c['name'].toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddClassSheet,
        child: const Icon(Icons.class_),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search classes...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchClassesAndTeachers,
              child: ListView.builder(
                itemCount: _filteredClasses.length,
                itemBuilder: (context, i) {
                  final cls = _filteredClasses[i];
                  final teacherName = cls['teacher_name'] ?? 'No Teacher';
                  final studentCount = (cls['student_ids'] as List?)?.length ?? 0;

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.shade100,
                        child: Text(cls['name'].substring(0, 2).toUpperCase(),
                            style: TextStyle(color: Colors.teal.shade900, fontWeight: FontWeight.bold)),
                      ),
                      title: Text(cls['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Teacher: $teacherName'),
                          Text(cls['schedule'] ?? 'No schedule'),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$studentCount', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const Text('Students'),
                        ],
                      ),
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

  void _showAddClassSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, left: 24, right: 24, top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Create New Class', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: _classNameCtrl, decoration: const InputDecoration(labelText: 'Class Name', prefixIcon: Icon(Icons.class_))),
            const SizedBox(height: 12),
            DropdownButtonFormField<dynamic>(
              value: _selectedTeacherId,
              hint: const Text('Select Teacher'),
              items: _teachers.map((t) => DropdownMenuItem(value: t['id'], child: Text(t['name']))).toList(),
              onChanged: (v){
                print('Selected teacher id: $v');
                setState(() => _selectedTeacherId = v);
              },
            ),
            const SizedBox(height: 12),
            TextField(controller: _scheduleCtrl, decoration: const InputDecoration(labelText: 'Schedule', prefixIcon: Icon(Icons.schedule))),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(onPressed: _addClass, child: const Text('Create Class')),
            ),
          ],
        ),
      ),
    );
  }
}