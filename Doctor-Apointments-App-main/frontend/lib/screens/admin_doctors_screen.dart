import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/doctor.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_drawer.dart';

class AdminDoctorsScreen extends StatefulWidget {
  const AdminDoctorsScreen({super.key});

  @override
  State<AdminDoctorsScreen> createState() => _AdminDoctorsScreenState();
}

class _AdminDoctorsScreenState extends State<AdminDoctorsScreen> {
  bool _loading = false;
  List<Doctor> _doctors = [];

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.token == null) return;

    setState(() => _loading = true);
    try {
      final resp = await http.get(
        Uri.parse('${AppConstants.baseUrl}/api/doctors'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${auth.token}',
        },
      );
      final data = jsonDecode(resp.body);
      if (resp.statusCode == 200 && data['doctors'] is List) {
        setState(() {
          _doctors = (data['doctors'] as List)
              .map((e) => Doctor.fromJson(e))
              .toList();
        });
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createDoctor() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.token == null) return;

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final specialization = TextEditingController();
    final experience = TextEditingController();
    final description = TextEditingController();
    final availableDays = TextEditingController();
    final timeSlots = TextEditingController();
    final email = TextEditingController();
    final password = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Doctor'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: specialization,
                  decoration: const InputDecoration(labelText: 'Specialization'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: experience,
                  decoration: const InputDecoration(labelText: 'Experience Years'),
                  keyboardType: TextInputType.number,
                ),
                TextFormField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextFormField(
                  controller: availableDays,
                  decoration: const InputDecoration(labelText: 'Available Days (Mon,Wed,Fri)'),
                ),
                TextFormField(
                  controller: timeSlots,
                  decoration: const InputDecoration(labelText: 'Time Slots (09:00 AM,11:00 AM)'),
                ),
                TextFormField(
                  controller: email,
                  decoration: const InputDecoration(labelText: 'Login Email'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: password,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => context.pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                context.pop(true);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final body = {
      'name': name.text.trim(),
      'specialization': specialization.text.trim(),
      'experienceYears': int.tryParse(experience.text.trim()) ?? 0,
      'description': description.text.trim(),
      'availableDays': _parseList(availableDays.text),
      'timeSlots': _parseList(timeSlots.text),
      'email': email.text.trim(),
      'password': password.text.trim(),
    };

    await http.post(
      Uri.parse('${AppConstants.baseUrl}/api/doctors'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
      body: jsonEncode(body),
    );

    await _fetchDoctors();
  }

  Future<void> _editDoctor(Doctor doctor) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.token == null) return;

    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: doctor.name);
    final specialization = TextEditingController(text: doctor.specialization ?? '');
    final experience = TextEditingController(text: doctor.experienceYears.toString());
    final description = TextEditingController(text: doctor.description);
    final availableDays = TextEditingController(text: doctor.availableDays.join(','));
    final timeSlots = TextEditingController(text: doctor.timeSlots.join(','));

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Doctor'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: specialization,
                  decoration: const InputDecoration(labelText: 'Specialization'),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: experience,
                  decoration: const InputDecoration(labelText: 'Experience Years'),
                  keyboardType: TextInputType.number,
                ),
                TextFormField(
                  controller: description,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextFormField(
                  controller: availableDays,
                  decoration: const InputDecoration(labelText: 'Available Days (Mon,Wed,Fri)'),
                ),
                TextFormField(
                  controller: timeSlots,
                  decoration: const InputDecoration(labelText: 'Time Slots (09:00 AM,11:00 AM)'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => context.pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                context.pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    final body = {
      'name': name.text.trim(),
      'specialization': specialization.text.trim(),
      'experienceYears': int.tryParse(experience.text.trim()) ?? 0,
      'description': description.text.trim(),
      'availableDays': _parseList(availableDays.text),
      'timeSlots': _parseList(timeSlots.text),
    };

    await http.put(
      Uri.parse('${AppConstants.baseUrl}/api/doctors/${doctor.id}'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
      body: jsonEncode(body),
    );

    await _fetchDoctors();
  }

  Future<void> _deleteDoctor(Doctor doctor) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    if (auth.token == null) return;

    await http.delete(
      Uri.parse('${AppConstants.baseUrl}/api/doctors/${doctor.id}'),
      headers: {
        'Authorization': 'Bearer ${auth.token}',
      },
    );

    await _fetchDoctors();
  }

  List<String> _parseList(String input) {
    return input
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.pageTop, AppTheme.pageBottom],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back_ios_new),
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Manage Doctors',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const Center(child: CircularProgressIndicator())
                else if (_doctors.isEmpty)
                  const Text('No doctors found')
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: _doctors.length,
                      itemBuilder: (context, index) {
                        final doctor = _doctors[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: AppTheme.accentColor,
                                child: Icon(Icons.person, color: AppTheme.primaryColor),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor.name,
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    Text(
                                      doctor.specialization ?? 'General',
                                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit, color: AppTheme.primaryColor),
                                onPressed: () => _editDoctor(doctor),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: AppTheme.dangerColor),
                                onPressed: () => _deleteDoctor(doctor),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        onPressed: _createDoctor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
