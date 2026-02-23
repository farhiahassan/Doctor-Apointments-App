import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'core/theme.dart';
import 'providers/auth_provider.dart';
import 'providers/doctor_provider.dart';
import 'providers/appointment_provider.dart';
import 'models/doctor.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/doctors_screen.dart';
import 'screens/doctor_detail_screen.dart';
import 'screens/appointments_screen.dart';
import 'screens/admin_doctors_screen.dart';
import 'screens/admin_users_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider<DoctorProvider>(
          create: (_) => DoctorProvider(),
        ),
        ChangeNotifierProvider<AppointmentProvider>(
          create: (_) => AppointmentProvider(),
        ),
      ],
      child: const AppRouter(),
    );
  }
}

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();

    final GoRouter router = GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/booking',
          builder: (context, state) {
            final doctor = state.extra as Doctor;
            return BookingScreen(doctor: doctor);
          },
        ),
        GoRoute(
          path: '/doctors',
          builder: (context, state) => const DoctorsScreen(),
        ),
        GoRoute(
          path: '/doctor',
          builder: (context, state) {
            final doctor = state.extra as Doctor;
            return DoctorDetailScreen(doctor: doctor);
          },
        ),
        GoRoute(
          path: '/appointments',
          builder: (context, state) => const AppointmentsScreen(),
        ),
        GoRoute(
          path: '/admin/doctors',
          builder: (context, state) => const AdminDoctorsScreen(),
        ),
        GoRoute(
          path: '/admin/users',
          builder: (context, state) => const AdminUsersScreen(),
        ),
      ],
      redirect: (context, state) {
        final loggedIn = authProvider.isAuthenticated;
        final goingToLogin = state.matchedLocation == '/login' ||
            state.matchedLocation == '/register';

        if (!loggedIn && !goingToLogin && state.matchedLocation != '/') {
          return '/login';
        }

        if (loggedIn && goingToLogin) {
          return '/home';
        }

        return null;
      },
    );

    return MaterialApp.router(
      title: 'Doctor Appointment System',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
