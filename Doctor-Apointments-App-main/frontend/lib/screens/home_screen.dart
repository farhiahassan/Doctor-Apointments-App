import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../providers/auth_provider.dart';
import '../models/doctor.dart';
import '../models/user.dart';
import '../widgets/category_item.dart';
import '../widgets/doctor_card.dart';
import '../widgets/appointment_card.dart';
import '../providers/doctor_provider.dart';
import '../providers/appointment_provider.dart';
import '../core/theme.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final role = auth.user?.role;
    final token = auth.token;

    if (token == null) return;

    final doctorProvider = Provider.of<DoctorProvider>(context, listen: false);
    await doctorProvider.fetchDoctors(token);

    if (role == 'patient') {
      Provider.of<AppointmentProvider>(context, listen: false)
          .fetchMyAppointments(auth.token!);
    } else if (role == 'doctor') {
      final doctorId = auth.user?.id;
      if (doctorId != null && doctorId.isNotEmpty) {
        Provider.of<AppointmentProvider>(context, listen: false)
            .fetchDoctorAppointments(auth.token!, doctorId);
      }
    } else if (role == 'admin') {
      Provider.of<AppointmentProvider>(context, listen: false)
          .fetchAllAppointments(auth.token!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final doctorProvider = Provider.of<DoctorProvider>(context);
    final appointmentProvider = Provider.of<AppointmentProvider>(context);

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
          child: _buildRoleDashboard(
            context,
            user,
            appointmentProvider,
            doctorProvider,
          ),
        ),
      ),
    );
  }

  Widget _buildRoleDashboard(
    BuildContext context,
    User? user,
    AppointmentProvider appointments,
    DoctorProvider doctors,
  ) {
    if (user?.role == 'doctor') {
      return _buildDoctorDashboard(context, user, appointments);
    } else if (user?.role == 'admin') {
      return _buildAdminDashboard(context, user, appointments, doctors);
    } else {
      return _buildPatientDashboard(context, user, appointments, doctors);
    }
  }

  Widget _buildPatientDashboard(
    BuildContext context,
    User? user,
    AppointmentProvider appointmentProvider,
    DoctorProvider doctorProvider,
  ) {
    final upcomingAppointment = appointmentProvider.appointments.isNotEmpty
        ? appointmentProvider.appointments.first
        : null;

    final topDoctors = doctorProvider.doctors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _menuRow(context),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello,',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  Text(
                    user?.fullName ?? 'Guest',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              CircleAvatar(
                backgroundColor: AppTheme.accentColor,
                radius: 22,
                child: const Icon(Icons.person, color: AppTheme.primaryColor),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (upcomingAppointment != null)
            AppointmentCard(
              appointment: upcomingAppointment,
              onTap: () => context.push('/appointments'),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.calendar_today, color: AppTheme.primaryColor),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('No upcoming appointments'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              _ActionCard(
                title: 'Book Appointment',
                icon: Icons.calendar_month,
                onTap: () => context.push('/doctors'),
              ),
              const SizedBox(width: 12),
              _ActionCard(
                title: 'My Appointments',
                icon: Icons.receipt_long,
                onTap: () => context.push('/appointments'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Doctor Speciality',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                'General',
                'Cardiology',
                'Dentist',
                'Ophthalmology',
                'Neurologist',
                'Dermatologist'
              ].map((specialty) {
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: CategoryItem(
                    icon: _getIconForSpecialty(specialty),
                    label: specialty,
                    isSelected: specialty == 'General',
                    onTap: () {},
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Top Doctors',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => context.push('/doctors'),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (doctorProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (topDoctors.isEmpty)
            const Text('No doctors found')
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: topDoctors
                    .take(6)
                    .map((doctor) => DoctorCard(
                          doctor: doctor,
                          onTap: () => context.push('/doctor', extra: doctor),
                        ))
                    .toList(),
              ),
            ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Provider.of<AuthProvider>(context, listen: false).logout();
                context.go('/login');
              },
              child: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForSpecialty(String specialty) {
    switch (specialty) {
      case 'Cardiology':
        return Icons.favorite;
      case 'Dentist':
        return Icons.medical_services;
      case 'Ophthalmology':
        return Icons.visibility;
      case 'Neurologist':
        return Icons.psychology;
      case 'Dermatologist':
        return Icons.face;
      default:
        return Icons.person;
    }
  }

  Widget _buildDoctorDashboard(
    BuildContext context,
    User? user,
    AppointmentProvider appointmentProvider,
  ) {
    final appointments = appointmentProvider.appointments;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _menuRow(context),
          Text(
            'Hello, Dr ${user?.fullName ?? ''}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'You have ${appointments.length} appointments',
            style: const TextStyle(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 18),
          const Text(
            'Your Appointments',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (appointmentProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (appointments.isEmpty)
            const Text('No appointments found')
          else
            Expanded(
              child: ListView.builder(
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appointment = appointments[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(appointment.patient?.fullName ?? 'Unknown Patient'),
                      subtitle: Text(
                        '${DateFormat('MMM d').format(appointment.appointmentDate)}  ${appointment.timeSlot}  ${appointment.status}',
                      ),
                      trailing: appointment.status == 'pending'
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check, color: Colors.green),
                                  onPressed: () {
                                    final auth = Provider.of<AuthProvider>(context, listen: false);
                                    appointmentProvider.updateStatus(auth.token!, appointment.id, 'approved');
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, color: Colors.red),
                                  onPressed: () {
                                    final auth = Provider.of<AuthProvider>(context, listen: false);
                                    appointmentProvider.updateStatus(auth.token!, appointment.id, 'rejected');
                                  },
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAdminDashboard(
    BuildContext context,
    User? user,
    AppointmentProvider appointmentProvider,
    DoctorProvider doctorProvider,
  ) {
    final appointments = appointmentProvider.appointments;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _menuRow(context),
          const Text(
            'Admin Panel',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            'Manage ${appointments.length} appointments',
            style: const TextStyle(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _ActionCard(
                title: 'Manage Doctors',
                icon: Icons.badge,
                onTap: () => context.push('/admin/doctors'),
              ),
              const SizedBox(width: 12),
              _ActionCard(
                title: 'Manage Users',
                icon: Icons.people,
                onTap: () => context.push('/admin/users'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'All Appointments',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (appointmentProvider.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (appointments.isEmpty)
            const Text('No appointments found')
          else
            Expanded(
              child: ListView.builder(
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final appointment = appointments[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text('Patient: ${appointment.patient?.fullName ?? 'Unknown'}'),
                      subtitle: Text(
                        'Doctor: ${appointment.doctor?.name ?? 'Unknown'}\nStatus: ${appointment.status}',
                      ),
                      isThreeLine: true,
                      trailing: appointment.status == 'pending'
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.check, color: Colors.green),
                                  onPressed: () {
                                    final auth = Provider.of<AuthProvider>(context, listen: false);
                                    appointmentProvider.updateStatus(auth.token!, appointment.id, 'approved');
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, color: Colors.red),
                                  onPressed: () {
                                    final auth = Provider.of<AuthProvider>(context, listen: false);
                                    appointmentProvider.updateStatus(auth.token!, appointment.id, 'cancelled');
                                  },
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _menuRow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu, color: AppTheme.primaryColor),
            ),
          ),
          const SizedBox(width: 4),
          const Text(
            'Dashboard',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppTheme.primaryColor),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
