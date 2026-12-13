import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/scanserve_empty_state.dart';
import '../../../core/widgets/scanserve_error_state.dart';
import '../../../core/widgets/scanserve_shimmer.dart';
import '../../../models/cafe_config.dart';
import '../../../models/order_model.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/order_providers.dart';

class OwnerAnalyticsScreen extends ConsumerWidget {
  const OwnerAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersProvider);
    final config =
        ref.watch(cafeConfigProvider).value ?? CafeConfig.defaultDemo();

    return ordersAsync.when(
      loading: () => const Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          children: [
            ScanServeShimmer(height: 110),
            SizedBox(height: AppSpacing.md),
            ScanServeShimmer(height: 220),
          ],
        ),
      ),
      error: (err, _) => ScanServeErrorState(
        message: err.toString(),
        onRetry: () => ref.invalidate(ordersProvider),
      ),
      data: (orders) {
        final revenueOrders = orders.where((o) {
          if (config.revenuePolicy == RevenuePolicy.completedOnly) {
            return o.status == OrderStatus.completed;
          }
          return o.status == OrderStatus.completed ||
              o.paymentStatus == PaymentStatus.paid;
        }).toList();

        final totalRevenue =
            revenueOrders.fold(0.0, (sum, o) => sum + o.totalAmount);
        final avgOrderValue = revenueOrders.isEmpty
            ? 0.0
            : totalRevenue / revenueOrders.length;

        // Top selling items
        final Map<String, int> itemCounts = {};
        for (final order in revenueOrders) {
          for (final item in order.items) {
            itemCounts[item.name] =
                (itemCounts[item.name] ?? 0) + item.quantity;
          }
        }
        final topItems = itemCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final displayTop = topItems.take(5).toList();

        return ListView(
          padding: AppSpacing.screenPadding,
          children: [
            Text(
              'Policy: ${config.revenuePolicy == RevenuePolicy.completedOnly ? 'Completed Orders Only' : 'Paid & Completed Orders'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _KpiCard(
                    label: 'Total Revenue',
                    value: CurrencyFormatter.format(totalRevenue),
                    icon: Icons.currency_rupee_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _KpiCard(
                    label: 'Orders Count',
                    value: '${revenueOrders.length}',
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _KpiCard(
              label: 'Average Order Value',
              value: CurrencyFormatter.format(avgOrderValue),
              icon: Icons.trending_up_rounded,
            ),
            const SizedBox(height: AppSpacing.lg),

            if (displayTop.isEmpty)
              const ScanServeEmptyState(
                icon: Icons.bar_chart_rounded,
                title: 'No sales data yet',
                subtitle:
                    'Complete an order to see revenue and top-selling dishes.',
              )
            else ...[
              Text(
                'Top Selling Dishes',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                height: 220,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceWhite,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.border),
                ),
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= displayTop.length) {
                              return const SizedBox.shrink();
                            }
                            final name = displayTop[idx].key;
                            final short = name.length > 8
                                ? '${name.substring(0, 7)}…'
                                : name;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                short,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(displayTop.length, (i) {
                      return BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: displayTop[i].value.toDouble(),
                            color: AppColors.burgundy,
                            width: 22,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.burgundyTint,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(icon, color: AppColors.burgundy, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.burgundyDark,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
