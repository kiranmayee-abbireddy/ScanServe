import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/role_selection/role_selection_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/customer/scanner/qr_scanner_screen.dart';
import '../features/customer/menu/customer_menu_screen.dart';
import '../features/customer/cart/cart_checkout_screen.dart';
import '../features/customer/tracking/order_tracking_screen.dart';
import '../features/owner/auth/owner_login_screen.dart';
import '../features/owner/auth/owner_signup_screen.dart';
import '../features/owner/shell/owner_shell_screen.dart';

CustomTransitionPage<void> _buildTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const RoleSelectionScreen(),
        ),
      ),
      GoRoute(
        path: '/scanner',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const QrScannerScreen(),
        ),
      ),
      GoRoute(
        path: '/menu',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const CustomerMenuScreen(),
        ),
      ),
      GoRoute(
        path: '/cart',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const CartCheckoutScreen(),
        ),
      ),
      GoRoute(
        path: '/tracking',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const OrderTrackingScreen(),
        ),
      ),
      GoRoute(
        path: '/owner-login',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const OwnerLoginScreen(),
        ),
      ),
      GoRoute(
        path: '/owner-signup',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const OwnerSignupScreen(),
        ),
      ),
      GoRoute(
        path: '/owner',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: const OwnerShellScreen(),
        ),
      ),
    ],
  );
});
