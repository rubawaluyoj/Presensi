import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../services/app_store.dart';
import 'activities_screen.dart';
import 'attendance_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({required this.store, super.key});
  final AppStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(store: widget.store, onOpenAttendance: () => setState(() => _selectedIndex = 1)),
      AttendanceScreen(store: widget.store),
      ActivitiesScreen(store: widget.store),
      ProfileScreen(store: widget.store),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) => setState(() => _selectedIndex = value),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.orange.withValues(alpha: .13),
        height: 72,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), selectedIcon: Icon(Icons.grid_view_rounded, color: AppColors.orange), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.fingerprint_rounded), selectedIcon: Icon(Icons.fingerprint_rounded, color: AppColors.orange), label: 'Presensi'),
          NavigationDestination(icon: Icon(Icons.apps_rounded), selectedIcon: Icon(Icons.apps_rounded, color: AppColors.orange), label: 'Layanan'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded, color: AppColors.orange), label: 'Profil'),
        ],
      ),
    );
  }
}
