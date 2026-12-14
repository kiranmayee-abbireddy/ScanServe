import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/order_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/order_providers.dart';
import '../../../services/notification_service.dart';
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
  final Set<String> _knownOrderIds = {};
  final Set<String> _alertedUnaccepted = {};
  final Set<String> _alertedPrep = {};
  bool _initialLoadDone = false;
  Timer? _slaTimer;

  @override
  void initState() {
    super.initState();
    _slaTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _checkOrderSlas();
    });
  }

  @override
  void dispose() {
    _slaTimer?.cancel();
    super.dispose();
  }

  void _checkOrderSlas() {
    final orders = ref.read(ordersProvider).value ?? [];
    final now = DateTime.now();
    for (final order in orders) {
      if (order.status == OrderStatus.pending &&
          now.difference(order.createdAt).inMinutes >= 2 &&
          !_alertedUnaccepted.contains(order.id)) {
        _alertedUnaccepted.add(order.id);
        _showAlert(
          'Order ${order.orderNumber} (Table ${order.tableNumber}) has been waiting > 2 mins to be accepted!',
          AppColors.warning,
        );
      } else if ((order.status == OrderStatus.accepted ||
              order.status == OrderStatus.preparing) &&
          now.difference(order.updatedAt).inMinutes >= 12 &&
          !_alertedPrep.contains(order.id)) {
        _alertedPrep.add(order.id);
        _showAlert(
          'Order ${order.orderNumber} (Table ${order.tableNumber}) prep time exceeded 12 mins!',
          AppColors.error,
        );
      }
    }
  }

  void _showAlert(String message, Color bgColor, {String title = 'ScanServe Kitchen Alert'}) {
    if (!mounted) return;
    HapticFeedback.heavyImpact();
    NotificationService.showOrderAlert(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: message,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bgColor,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'VIEW',
          textColor: AppColors.ivory,
          onPressed: () => setState(() => _currentIndex = 0),
        ),
      ),
    );
  }

  static const _screens = [
    OwnerOrdersScreen(),
    OwnerMenuScreen(),
    OwnerAnalyticsScreen(),
    OwnerTablesScreen(),
    OwnerSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<List<OrderModel>>>(ordersProvider, (_, next) {
      final orders = next.value;
      if (orders == null) return;
      if (!_initialLoadDone) {
        _knownOrderIds.addAll(orders.map((o) => o.id));
        _initialLoadDone = true;
        return;
      }
      for (final order in orders) {
        if (!_knownOrderIds.contains(order.id)) {
          _knownOrderIds.add(order.id);
          if (order.status == OrderStatus.pending) {
            _showAlert(
              'New Order ${order.orderNumber} • Table ${order.tableNumber}',
              AppColors.burgundy,
            );
          }
        }
      }
    });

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
