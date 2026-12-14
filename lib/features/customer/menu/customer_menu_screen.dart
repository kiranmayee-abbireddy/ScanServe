import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/scanserve_badge.dart';
import '../../../core/widgets/scanserve_empty_state.dart';
import '../../../core/widgets/scanserve_error_state.dart';
import '../../../core/widgets/scanserve_shimmer.dart';
import '../../../core/widgets/staggered_fade_slide.dart';
import '../../../models/menu_item_model.dart';
import '../../../models/order_model.dart';
import '../../../providers/cafe_providers.dart';
import '../../../providers/cart_provider.dart';
import '../../../providers/order_providers.dart';
import 'widgets/cart_bottom_bar.dart';
import 'widgets/category_pill_bar.dart';
import 'widgets/item_detail_sheet.dart';
import 'widgets/menu_item_card.dart';

class CustomerMenuScreen extends ConsumerStatefulWidget {
  const CustomerMenuScreen({super.key});

  @override
  ConsumerState<CustomerMenuScreen> createState() => _CustomerMenuScreenState();
}

class _CustomerMenuScreenState extends ConsumerState<CustomerMenuScreen> {
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _bestsellersOnly = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cafeAsync = ref.watch(cafeConfigProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final menuAsync = ref.watch(menuItemsProvider);
    final tableNumber = ref.watch(activeTableProvider) ?? 5;
    final tableOrdersAsync = ref.watch(tableOrdersProvider);

    final cafeName = cafeAsync.value?.name ?? 'Sri Sai Tiffin Center';

    return Scaffold(
      backgroundColor: AppColors.ivory,
      body: SafeArea(
        child: Column(
          children: [
            // Editorial Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ScanServeBadge(
                              label: 'TABLE $tableNumber',
                              backgroundColor: AppColors.burgundyTint,
                              textColor: AppColors.burgundy,
                              icon: Icons.table_restaurant_rounded,
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => context.go('/'),
                              child: Text(
                                'Switch Role',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                      decoration: TextDecoration.underline,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cafeName,
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Change Table',
                    onPressed: () => context.push('/scanner'),
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    color: AppColors.burgundy,
                  ),
                ],
              ),
            ),

            // Active Orders Banner
            tableOrdersAsync.when(
              data: (orders) {
                final activeOrders = orders
                    .where((o) =>
                        o.status != OrderStatus.completed &&
                        o.status != OrderStatus.cancelled)
                    .toList();
                if (activeOrders.isEmpty) {
                  return const SizedBox.shrink();
                }
                final label = activeOrders.length == 1
                    ? 'Order ${activeOrders.first.orderNumber} • ${activeOrders.first.status.name.toUpperCase()}'
                    : '${activeOrders.length} Active Orders at Table $tableNumber';
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  child: GestureDetector(
                    onTap: () => context.push('/tracking'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldLight.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.gold),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.burgundy,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              label,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: AppColors.burgundyDark),
                            ),
                          ),
                          Text(
                            'Track',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: AppColors.burgundy,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.burgundy,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),

            // Search & Quick Filter
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: 'Search dosa, idli, filter coffee...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.close_rounded, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  FilterChip(
                    label: const Text('Bestsellers'),
                    selected: _bestsellersOnly,
                    selectedColor: AppColors.goldLight,
                    onSelected: (val) => setState(() => _bestsellersOnly = val),
                  ),
                ],
              ),
            ),

            // Categories
            categoriesAsync.when(
              data: (categories) {
                final activeCats =
                    categories.where((c) => c.isActive).toList();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: CategoryPillBar(
                    categories: activeCats,
                    selectedCategoryId: _selectedCategoryId,
                    onSelect: (id) => setState(() => _selectedCategoryId = id),
                  ),
                );
              },
              loading: () => const SizedBox(height: 42),
              error: (_, _) => const SizedBox.shrink(),
            ),

            // Menu List
            Expanded(
              child: menuAsync.when(
                loading: () => ListView.separated(
                  padding: AppSpacing.screenPadding,
                  itemCount: 5,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, _) => const ScanServeShimmer(height: 120),
                ),
                error: (err, _) => ScanServeErrorState(
                  message: err.toString(),
                  onRetry: () => ref.invalidate(menuItemsProvider),
                ),
                data: (items) {
                  final filtered = items.where((item) {
                    if (_selectedCategoryId != null &&
                        item.categoryId != _selectedCategoryId) {
                      return false;
                    }
                    if (_bestsellersOnly && !item.isBestseller) {
                      return false;
                    }
                    if (_searchQuery.trim().isNotEmpty) {
                      final q = _searchQuery.trim().toLowerCase();
                      return item.name.toLowerCase().contains(q) ||
                          item.description.toLowerCase().contains(q);
                    }
                    return true;
                  }).toList();

                  if (filtered.isEmpty) {
                    return const ScanServeEmptyState(
                      icon: Icons.no_meals_rounded,
                      title: 'No dishes found',
                      subtitle:
                          'Try clearing your search or switching categories.',
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      100,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return StaggeredFadeSlide(
                        index: index,
                        child: MenuItemCard(
                          item: item,
                          onTap: () => _openItemSheet(context, item),
                          onQuickAdd: () async {
                            await ref.read(cartProvider.notifier).addItem(
                                  menuItem: item,
                                  quantity: 1,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Added ${item.name}'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CartBottomBar(),
    );
  }

  void _openItemSheet(BuildContext context, MenuItemModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ItemDetailSheet(item: item),
    );
  }
}
