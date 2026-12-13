import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';
import '../analytics/owner_analytics_screen.dart';
import '../menu/owner_menu_screen.dart';
import '../orders/owner_orders_screen.dart';
import '../settings/owner_settings_screen.dart';
import '../tables/owner_tables_screen.dart';

class OwnerShellScreen extends ConsumerStatefulWidget {
  const OwnerShellScreen({super.key});

  @override
  ConsumerState<OwnerShellScreen> createState() => _OwnerShellScreenState();
}

class _OwnerShellScreenState extends ConsumerState<OwnerShellScreen> {
  int _currentIndex = 0;

  static const _screens = [
    OwnerOrdersScreen(),
    OwnerMenuScreen(),
    OwnerAnalyticsScreen(),
    OwnerTablesScreen(),
    OwnerSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: Text(_titleForIndex(_currentIndex)),
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(ownerAuthProvider.notifier).logout();
              context.go('/');
            },
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: const Text('Customer'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        backgroundColor: AppColors.surfaceWhite,
        indicatorColor: AppColors.burgundyTint,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.burgundy),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu_rounded, color: AppColors.burgundy),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded, color: AppColors.burgundy),
            label: 'Sales',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_2_outlined),
            selectedIcon: Icon(Icons.qr_code_2_rounded, color: AppColors.burgundy),
            label: 'Tables',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded, color: AppColors.burgundy),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  String _titleForIndex(int index) {
    switch (index) {
      case 0:
        return 'Live Orders';
      case 1:
        return 'Menu & Stock';
      case 2:
        return 'Sales & Analytics';
      case 3:
        return 'Tables & QR Codes';
      case 4:
        return 'Cafe Settings';
      default:
        return 'ScanServe';
    }
  }
}
