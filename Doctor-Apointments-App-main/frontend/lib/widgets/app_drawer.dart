import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../providers/auth_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final role = auth.user?.role ?? 'patient';

    return Drawer(
      child: Container(
        color: AppTheme.sidebarColor,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, color: AppTheme.primaryColor),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      auth.user?.fullName ?? 'User',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      role.toUpperCase(),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white24),
              _DrawerItem(
                icon: Icons.home,
                label: 'Home',
                onTap: () => context.go('/home'),
              ),
              _DrawerItem(
                icon: Icons.medical_services,
                label: 'Doctors',
                onTap: () => context.push('/doctors'),
              ),
              _DrawerItem(
                icon: Icons.receipt_long,
                label: 'Appointments',
                onTap: () => context.push('/appointments'),
              ),
              if (role == 'admin') ...[
                const Divider(color: Colors.white24),
                _DrawerItem(
                  icon: Icons.badge,
                  label: 'Manage Doctors',
                  onTap: () => context.push('/admin/doctors'),
                ),
                _DrawerItem(
                  icon: Icons.people,
                  label: 'Manage Users',
                  onTap: () => context.push('/admin/users'),
                ),
              ],
              const Spacer(),
              const Divider(color: Colors.white24),
              _DrawerItem(
                icon: Icons.logout,
                label: 'Logout',
                onTap: () {
                  auth.logout();
                  context.go('/login');
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }
}
