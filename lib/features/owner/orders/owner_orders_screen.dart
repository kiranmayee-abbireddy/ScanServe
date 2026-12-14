import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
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
import '../../../providers/firebase_providers.dart';
import '../../../providers/order_providers.dart';
import '../../../services/bill_pdf_service.dart';

class OwnerOrdersScreen extends ConsumerStatefulWidget {
  const OwnerOrdersScreen({super.key});

  @override
  ConsumerState<OwnerOrdersScreen> createState() => _OwnerOrdersScreenState();
}

class _OwnerOrdersScreenState extends ConsumerState<OwnerOrdersScreen> {
  String _filter = 'active';

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);

    return Column(
      children: [
        // Filter Chips
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            children: [
              _filterChip('active', 'Active'),
              const SizedBox(width: 8),
              _filterChip('pending', 'Pending'),
              const SizedBox(width: 8),
              _filterChip('preparing', 'Preparing'),
              const SizedBox(width: 8),
              _filterChip('ready', 'Ready'),
              const SizedBox(width: 8),
              _filterChip('completed', 'Completed'),
              const SizedBox(width: 8),
              _filterChip('cancelled', 'Cancelled'),
            ],
          ),
        ),

        Expanded(
          child: ordersAsync.when(
            loading: () => ListView.separated(
              padding: AppSpacing.screenPadding,
              itemCount: 4,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, _) => const ScanServeShimmer(height: 160),
            ),
            error: (err, _) => ScanServeErrorState(
              message: err.toString(),
              onRetry: () => ref.invalidate(ordersProvider),
            ),
            data: (orders) {
              final filtered = orders.where((o) {
                switch (_filter) {
                  case 'active':
                    return o.status != OrderStatus.completed &&
                        o.status != OrderStatus.cancelled;
                  case 'pending':
                    return o.status == OrderStatus.pending;
                  case 'preparing':
                    return o.status == OrderStatus.accepted ||
                        o.status == OrderStatus.preparing;
                  case 'ready':
                    return o.status == OrderStatus.ready;
                  case 'completed':
                    return o.status == OrderStatus.completed;
                  case 'cancelled':
                    return o.status == OrderStatus.cancelled;
                  default:
                    return true;
                }
              }).toList();

              if (filtered.isEmpty) {
                return const ScanServeEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No orders here',
                  subtitle:
                      'New customer orders will appear here automatically in real time.',
                );
              }

              return ListView.separated(
                padding: AppSpacing.screenPadding,
                itemCount: filtered.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  return _OwnerOrderCard(order: filtered[index]);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String key, String label) {
    final selected = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.burgundy,
      checkmarkColor: AppColors.ivory,
      labelStyle: TextStyle(
        color: selected ? AppColors.ivory : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) => setState(() => _filter = key),
    );
  }
}

class _OwnerOrderCard extends ConsumerWidget {
  final OrderModel order;

  const _OwnerOrderCard({required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeStr = DateFormat('hh:mm a').format(order.createdAt);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: order.status == OrderStatus.pending
              ? AppColors.gold
              : AppColors.border,
          width: order.status == OrderStatus.pending ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.orderNumber,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(width: 8),
              ScanServeBadge(
                label: 'TABLE ${order.tableNumber}',
                backgroundColor: AppColors.burgundyTint,
                textColor: AppColors.burgundy,
              ),
              const Spacer(),
              _statusBadge(order.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${order.customerName} • $timeStr • ${order.paymentMethod.name.toUpperCase()}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Divider(height: 20),

          // Items
          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.quantity}x',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.burgundy,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          if (item.addons.isNotEmpty)
                            Text(
                              item.addons.map((a) => '+ ${a.name}').join(', '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          if (item.specialInstructions.isNotEmpty)
                            Text(
                              'Note: ${item.specialInstructions}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(fontStyle: FontStyle.italic),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(item.totalPrice),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              )),

          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total (incl. GST) • ${order.paymentStatus.name.toUpperCase()}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (order.transactionId != null &&
                      order.transactionId!.isNotEmpty)
                    Text(
                      'Txn: ${order.transactionId}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Download Bill PDF',
                    icon: const Icon(Icons.picture_as_pdf_outlined,
                        color: AppColors.burgundy, size: 20),
                    onPressed: () {
                      final cafeName =
                          ref.read(cafeConfigProvider).value?.name ??
                              'ScanServe Cafe';
                      BillPdfService.printOrDownloadBill(
                        cafeName: cafeName,
                        order: order,
                      );
                    },
                  ),
                  Text(
                    CurrencyFormatter.format(order.totalAmount),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppColors.burgundy),
                  ),
                ],
              ),
            ],
          ),

          if (order.paymentMethod == PaymentMethod.cash &&
              order.paymentStatus == PaymentStatus.unpaid &&
              order.status != OrderStatus.cancelled) ...[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () =>
                    ref.read(firebaseServiceProvider).markCashPaid(order.id),
                icon: const Icon(Icons.payments_outlined, size: 18),
                label: const Text('Accept Cash Payment'),
              ),
            ),
          ],

          if (order.status != OrderStatus.completed &&
              order.status != OrderStatus.cancelled) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (order.status == OrderStatus.pending) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _showCancelDialog(context, ref),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  flex: 2,
                  child: ScanServeButton(
                    label: _nextActionLabel(order.status),
                    onPressed: () {
                      final next = _nextStatus(order.status);
                      ref.read(firebaseServiceProvider).updateOrderStatus(
                            orderId: order.id,
                            status: next,
                          );
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusBadge(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return const ScanServeBadge(
          label: 'PENDING',
          backgroundColor: AppColors.warningLight,
          textColor: AppColors.warning,
        );
      case OrderStatus.accepted:
        return const ScanServeBadge(
          label: 'ACCEPTED',
          backgroundColor: AppColors.infoLight,
          textColor: AppColors.info,
        );
      case OrderStatus.preparing:
        return const ScanServeBadge(
          label: 'PREPARING',
          backgroundColor: AppColors.goldLight,
          textColor: AppColors.textPrimary,
        );
      case OrderStatus.ready:
        return const ScanServeBadge(
          label: 'READY',
          backgroundColor: AppColors.successLight,
          textColor: AppColors.success,
        );
      case OrderStatus.completed:
        return const ScanServeBadge(
          label: 'COMPLETED',
          backgroundColor: AppColors.cream,
          textColor: AppColors.textSecondary,
        );
      case OrderStatus.cancelled:
        return const ScanServeBadge(
          label: 'CANCELLED',
          backgroundColor: AppColors.errorLight,
          textColor: AppColors.error,
        );
    }
  }

  String _nextActionLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Accept Order';
      case OrderStatus.accepted:
        return 'Start Preparing';
      case OrderStatus.preparing:
        return 'Mark Ready';
      case OrderStatus.ready:
        return 'Complete Order';
      default:
        return '';
    }
  }

  OrderStatus _nextStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return OrderStatus.accepted;
      case OrderStatus.accepted:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.ready;
      case OrderStatus.ready:
        return OrderStatus.completed;
      default:
        return status;
    }
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Order'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason for cancellation',
            hintText: 'e.g. Item out of stock',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              ref.read(firebaseServiceProvider).updateOrderStatus(
                    orderId: order.id,
                    status: OrderStatus.cancelled,
                    cancellationReason: reasonController.text.trim().isEmpty
                        ? 'Cancelled by kitchen'
                        : reasonController.text.trim(),
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Confirm Cancel'),
          ),
        ],
      ),
    );
  }
}
