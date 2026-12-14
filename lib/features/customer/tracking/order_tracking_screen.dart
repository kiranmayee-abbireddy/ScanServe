import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/scanserve_badge.dart';
import '../../../core/widgets/scanserve_button.dart';
import '../../../core/widgets/scanserve_empty_state.dart';
import '../../../core/widgets/scanserve_error_state.dart';
import '../../../core/widgets/scanserve_shimmer.dart';
import '../../../models/order_model.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/order_providers.dart';
import '../../../services/bill_pdf_service.dart';

class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(tableOrdersProvider);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        title: const Text('Live Order Status'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/menu'),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('Switch Role'),
          ),
        ],
      ),
      body: ordersAsync.when(
        loading: () => const Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              ScanServeShimmer(height: 140),
              SizedBox(height: AppSpacing.md),
              ScanServeShimmer(height: 220),
            ],
          ),
        ),
        error: (err, _) => ScanServeErrorState(
          message: err.toString(),
          onRetry: () => ref.invalidate(tableOrdersProvider),
        ),
        data: (orders) {
          if (orders.isEmpty) {
            return ScanServeEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No active orders',
              subtitle: 'Place an order from the menu to track it live here.',
              actionLabel: 'Back to Menu',
              onAction: () => context.go('/menu'),
            );
          }

          final activeOrders = orders
              .where((o) =>
                  o.status != OrderStatus.completed &&
                  o.status != OrderStatus.cancelled)
              .toList();
          final displayOrders =
              activeOrders.isNotEmpty ? activeOrders : [orders.first];

          return ListView(
            padding: AppSpacing.screenPadding,
            children: [
              for (int i = 0; i < displayOrders.length; i++) ...[
                _buildOrderCard(context, displayOrders[i]),
                if (i < displayOrders.length - 1)
                  const SizedBox(height: AppSpacing.xl),
              ],
              const SizedBox(height: AppSpacing.lg),
              ScanServeButton(
                label: 'Order More Items',
                isOutlined: true,
                onPressed: () => context.go('/menu'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
              // Order Header Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.burgundy,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.orderNumber,
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(color: AppColors.ivory),
                        ),
                        ScanServeBadge(
                          label: 'TABLE ${order.tableNumber}',
                          backgroundColor: AppColors.burgundyLight,
                          textColor: AppColors.goldLight,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _statusHeadline(order.status),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.ivory.withValues(alpha: 0.9),
                          ),
                    ),
                    if (order.status == OrderStatus.cancelled &&
                        order.cancellationReason != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.errorLight,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        child: Text(
                          'Reason: ${order.cancellationReason}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.error),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Live Progress Stepper
              if (order.status != OrderStatus.cancelled)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWhite,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kitchen Progress',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _StatusStep(
                        title: 'Order Placed',
                        subtitle: 'Waiting for kitchen confirmation',
                        isDone: order.status.index >= OrderStatus.pending.index,
                        isCurrent: order.status == OrderStatus.pending,
                      ),
                      _StatusStep(
                        title: 'Accepted',
                        subtitle: 'Kitchen has received your order',
                        isDone: order.status.index >= OrderStatus.accepted.index,
                        isCurrent: order.status == OrderStatus.accepted,
                      ),
                      _StatusStep(
                        title: 'Preparing',
                        subtitle: 'Freshly cooking your tiffins',
                        isDone:
                            order.status.index >= OrderStatus.preparing.index,
                        isCurrent: order.status == OrderStatus.preparing,
                      ),
                      _StatusStep(
                        title: 'Ready to Serve',
                        subtitle: 'On its way to Table ${order.tableNumber}',
                        isDone: order.status.index >= OrderStatus.ready.index,
                        isCurrent: order.status == OrderStatus.ready,
                      ),
                      _StatusStep(
                        title: 'Completed',
                        subtitle: 'Enjoy your meal!',
                        isDone:
                            order.status.index >= OrderStatus.completed.index,
                        isCurrent: order.status == OrderStatus.completed,
                        isLast: true,
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: AppSpacing.lg),

              // Order Items Summary
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity}x ${item.name}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ),
                              Text(
                                CurrencyFormatter.format(item.totalPrice),
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        )),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total (${order.paymentMethod.name.toUpperCase()})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          CurrencyFormatter.format(order.totalAmount),
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.burgundy),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Consumer(
                      builder: (ctx, ref, _) {
                        final cafeName =
                            ref.watch(cafeConfigProvider).value?.name ??
                                'ScanServe Cafe';
                        return SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => BillPdfService.printOrDownloadBill(
                              cafeName: cafeName,
                              order: order,
                            ),
                            icon: const Icon(Icons.picture_as_pdf_rounded,
                                size: 18),
                            label: const Text('Download / Print Bill (PDF)'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
  }

  String _statusHeadline(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Sent to kitchen • Awaiting confirmation';
      case OrderStatus.accepted:
        return 'Order accepted by the kitchen';
      case OrderStatus.preparing:
        return 'Your food is being freshly prepared';
      case OrderStatus.ready:
        return 'Ready! Being served to your table';
      case OrderStatus.completed:
        return 'Order completed • Thank you for dining!';
      case OrderStatus.cancelled:
        return 'Order was cancelled';
    }
  }
}

class _StatusStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  const _StatusStep({
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.isCurrent,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? AppColors.burgundy : AppColors.cream,
                border: Border.all(
                  color: isCurrent
                      ? AppColors.gold
                      : (isDone ? AppColors.burgundy : AppColors.border),
                  width: isCurrent ? 2.5 : 1.5,
                ),
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withValues(alpha: 0.45),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: isDone
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: AppColors.ivory)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isDone ? AppColors.burgundy : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: isDone
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
