import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/scanserve_badge.dart';
import '../../core/widgets/staggered_fade_slide.dart';
import '../../providers/cafe_providers.dart';

class RoleSelectionScreen extends ConsumerWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cafeAsync = ref.watch(cafeConfigProvider);
    final cafeName = cafeAsync.value?.name ?? 'Sri Sai Tiffin Center';
    final tagline = cafeAsync.value?.tagline ??
        'Authentic South Indian Filter Coffee & Tiffins';

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - AppSpacing.xl * 2,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Brand
                    StaggeredFadeSlide(
                      index: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.burgundy,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.restaurant_menu_rounded,
                                  color: AppColors.goldLight,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ScanServe',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(color: AppColors.burgundy),
                                  ),
                                  Text(
                                    'TABLE-SIDE DINING',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.goldDark,
                                          letterSpacing: 1.6,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          const ScanServeBadge(
                            label: 'LIVE DEMO CAFE',
                            backgroundColor: AppColors.burgundyTint,
                            textColor: AppColors.burgundy,
                            icon: Icons.verified_rounded,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            cafeName,
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            tagline,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xxl),

                    // Role Cards
                    Column(
                      children: [
                        StaggeredFadeSlide(
                          index: 1,
                          child: _RoleCard(
                            title: 'Demo Customer',
                            subtitle:
                                'Scan a table QR or enter Demo Table 5 to browse the menu and place an order.',
                            icon: Icons.qr_code_scanner_rounded,
                            isPrimary: true,
                            onTap: () => context.push('/scanner'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        StaggeredFadeSlide(
                          index: 2,
                          child: _RoleCard(
                            title: 'Owner & Kitchen Portal',
                            subtitle:
                                'Manage live orders, update menu availability, view analytics & table QRs.',
                            icon: Icons.storefront_rounded,
                            isPrimary: false,
                            onTap: () => context.push('/owner-login'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Footer note
                    StaggeredFadeSlide(
                      index: 3,
                      child: Center(
                        child: Text(
                          'Powered by ScanServe • Real-time Firebase Sync',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isPrimary;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: widget.isPrimary ? AppColors.burgundy : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: widget.isPrimary ? AppColors.burgundyDark : AppColors.border,
              width: 1.2,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: widget.isPrimary
                      ? AppColors.burgundyLight
                      : AppColors.cream,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  widget.icon,
                  color: widget.isPrimary
                      ? AppColors.goldLight
                      : AppColors.burgundy,
                  size: 26,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: widget.isPrimary
                                ? AppColors.ivory
                                : AppColors.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: widget.isPrimary
                                ? AppColors.ivory.withValues(alpha: 0.82)
                                : AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: widget.isPrimary
                    ? AppColors.goldLight
                    : AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
