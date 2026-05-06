// lib/app/widgets/main_scaffold.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScaffold({super.key, required this.navigationShell});

  void _onItemTapped(int index) {
    HapticFeedback.selectionClick();
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onItemTapped,
        backgroundColor: AppColors.surfaceVariant,
        indicatorColor: AppColors.primary.withValues(alpha: 0.15),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 70,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined, size: 22),
            selectedIcon: Icon(Icons.grid_view_rounded, color: AppColors.primary, size: 22),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined, size: 22),
            selectedIcon: Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary, size: 22),
            label: 'Check-in',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined, size: 22),
            selectedIcon: Icon(Icons.assignment_rounded, color: AppColors.primary, size: 22),
            label: 'Logs',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined, size: 22),
            selectedIcon: Icon(Icons.settings_rounded, color: AppColors.primary, size: 22),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
