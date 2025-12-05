import 'package:flutter/material.dart';
import 'package:atten/core/utils/extensions.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Map<String, dynamic>> _allUsers = [];
  bool _isLoadingUsers = true;

  //controller for adding users
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String? _selectedRole;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async{
    setState(() => _isLoadingUsers = true);
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock data
    final mockUsers = List.generate(25, (i) {
      final bool isTeacher = i % 5 == 0;
      return {
        'id': i + 1,
        'name': isTeacher
            ? 'Teacher ${i + 1}'
            : 'Student ${i + 1}',
        'email': '${isTeacher ? 'teacher' : 'student'}${i + 1}@atten.com',
        'role': isTeacher ? 'Teacher' : 'Student',
        'status': i % 7 == 0 ? 'Inactive' : 'Active',
      };
    });

    setState(() {
      _allUsers = mockUsers;
      _isLoadingUsers = false;
    });
  }

  Future<void> _addUser() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty || email.isEmpty || _selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All fields required')),
      );
      return;
    }

    // Check if email already exists
    final existingUser = _allUsers.any((user) => user['email'] == email);
    if (existingUser) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email already exists. Please use a different email.')),
      );
      return;
    }

    // Simulate adding user to database
    await Future.delayed(const Duration(milliseconds: 300));

    // Add new user to mock data
    final newUser = {
      'id': _allUsers.length + 1,
      'name': name,
      'email': email,
      'role': _selectedRole,
      'status': 'Active',
    };

    setState(() {
      _allUsers.add(newUser);
    });

    Navigator.pop(context);
    _nameController.clear();
    _emailController.clear();
    setState(() => _selectedRole = null);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$name added successfully!')),
    );
  }


  List<Map<String, dynamic>> get _filteredUsers {
    if (_searchQuery.isEmpty) return _allUsers;
    return _allUsers.where((user) =>
    user['name'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
        user['email'].toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddUserSheet,
        child: const Icon(Icons.person_add),
      ),
      body: _isLoadingUsers ? const Center(
        child: CircularProgressIndicator()):Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: 'Search users...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetchUsers,
                child: ListView.builder(
                  itemCount: _filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    final bool isTeacher = user['role'] == 'Teacher';
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isTeacher ? Colors.orange.shade100 : Colors.indigo.shade100,
                          child: Text(
                            user['name'][0],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isTeacher ? Colors.orange.shade900 : Colors.indigo.shade900,
                            ),
                          ),
                        ),
                        title: Text(user['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(user['email']),
                        trailing: Chip(
                          backgroundColor: isTeacher ? Colors.orange.shade100 : Colors.indigo.shade100,
                          label: Text(
                            user['role'],
                            style: TextStyle(
                              color: isTeacher ? Colors.orange.shade900 : Colors.indigo.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

  void _showAddUserSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add New User', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(controller: _nameController, decoration: InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 12),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email))),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Role', prefixIcon: Icon(Icons.school)),
              items: ['Student', 'Teacher']
                  .map((role) => DropdownMenuItem(value: role, child: Text(role)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedRole = v),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _addUser,
                child: const Text('Add User'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}